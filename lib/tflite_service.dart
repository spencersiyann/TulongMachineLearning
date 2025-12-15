import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;
import 'models.dart';

/// TensorFlow Lite Service for on-device disaster classification
/// Uses disaster.h5 model converted to TFLite
/// 
/// Model Architecture (from training notebook):
/// - Input: 64x64x3 RGB images
/// - Preprocessing: Rescale to 1./255 (normalize 0-1)
/// - Classes: Cyclone, Earthquake, Flood, Wildfire (4 classes)
/// - Output: Softmax probabilities for each class
/// 
/// Model Structure:
/// - Conv2D(32, 3x3) + MaxPool2D
/// - Conv2D(32, 3x3) + MaxPool2D
/// - Flatten
/// - Dense(128, relu)
/// - Dense(4, softmax)
class TfliteService {
  Interpreter? _interpreter;
  bool _isInitialized = false;
  
  // Model classes (from disaster.h5)
  // IMPORTANT: Order must match the model's output layer exactly!
  // Based on training notebook: ['Cyclone', 'Earthquake', 'Flood', 'Wildfire']
  static const List<String> modelClasses = [
    'cyclone',    // Index 0 - matches 'Cyclone' from training
    'earthquake', // Index 1 - matches 'Earthquake' from training
    'flood',      // Index 2 - matches 'Flood' from training
    'wildfire',   // Index 3 - matches 'Wildfire' from training
  ];
  
  // Model input/output specifications (will be determined from model)
  int? _inputWidth;
  int? _inputHeight;
  int? _inputChannels;
  static const int numClasses = 4; // cyclone, earthquake, wildfire, flood
  
  /// Initialize the TFLite model
  Future<void> initialize() async {
    if (_isInitialized) {
      return;
    }
    
    try {
      // Load the TFLite model from assets
      final modelPath = 'assets/disaster.tflite';
      
      // Verify asset exists and is valid before loading
      int assetSize = 0;
      try {
        final assetData = await rootBundle.load(modelPath);
        assetSize = assetData.lengthInBytes;
        
        // Check if file is too small (likely placeholder or corrupted)
        if (assetSize < 1000) {
          throw Exception(
            'Model file is too small ($assetSize bytes). '
            'This appears to be a placeholder, not a valid TFLite model.\n\n'
            'SOLUTION:\n'
            '1. Run: python convert_h5_to_tflite.py\n'
            '2. The converted file should be 1-50 MB in size\n'
            '3. Rebuild the app after conversion'
          );
        }
      } catch (e) {
        if (e.toString().contains('Unable to load asset')) {
          throw Exception(
            'Model file not found: $modelPath\n\n'
            'SOLUTION:\n'
            '1. Convert disaster.h5: python convert_h5_to_tflite.py\n'
            '2. Ensure disaster.tflite is in assets/ folder\n'
            '3. Run: flutter pub get\n'
            '4. Rebuild the app'
          );
        }
        rethrow;
      }
      
      // Create interpreter options
      final options = InterpreterOptions();
      
      // Load the model with better error handling
      try {
        _interpreter = await Interpreter.fromAsset(
          modelPath,
          options: options,
        );
      } catch (e) {
        final errorStr = e.toString();
        if (errorStr.contains('Unable to load asset') || 
            errorStr.contains('not found')) {
          throw Exception(
            'Model file not found in assets!\n\n'
            'Path: $modelPath\n'
            'File size: ${(assetSize / (1024 * 1024)).toStringAsFixed(2)} MB\n\n'
            'SOLUTION:\n'
            '1. Ensure disaster.tflite exists in assets/ folder\n'
            '2. Check pubspec.yaml has assets section:\n'
            '   flutter:\n'
            '     assets:\n'
            '       - assets/disaster.tflite\n'
            '3. Run: flutter clean && flutter pub get\n'
            '4. Rebuild the app\n\n'
            'Original error: $errorStr'
          );
        }
        rethrow;
      }
      
      // Get input and output tensors info with validation
      final inputTensors = _interpreter!.getInputTensors();
      final outputTensors = _interpreter!.getOutputTensors();
      
      if (inputTensors.isEmpty) {
        throw Exception('Model has no input tensors! Invalid model file.');
      }
      if (outputTensors.isEmpty) {
        throw Exception('Model has no output tensors! Invalid model file.');
      }
      
      final inputTensor = inputTensors[0];
      final outputTensor = outputTensors[0];
      
      // Get actual tensor shapes from model (dynamic, not hardcoded)
      final inputShape = inputTensor.shape;
      final outputShape = outputTensor.shape;
      
      print('Tensor Information:');
      print('  Input tensors: ${inputTensors.length}');
      print('  Output tensors: ${outputTensors.length}');
      print('  Input shape: $inputShape');
      print('  Output shape: $outputShape');
      print('  Input type: ${inputTensor.type}');
      print('  Output type: ${outputTensor.type}');
      
      // Extract input dimensions from model (supports any size)
      if (inputShape.length == 4) {
        // Shape format: [batch, height, width, channels]
        _inputHeight = inputShape[1];
        _inputWidth = inputShape[2];
        _inputChannels = inputShape[3];
      } else if (inputShape.length == 3) {
        // Shape format: [height, width, channels] (no batch)
        _inputHeight = inputShape[0];
        _inputWidth = inputShape[1];
        _inputChannels = inputShape[2];
      } else {
        throw Exception(
          'Unsupported input shape: $inputShape\n'
          'Expected 3D [H, W, C] or 4D [B, H, W, C] format'
        );
      }
      
      print('Model loaded successfully!');
      print('Input shape: $inputShape -> ${_inputWidth}x${_inputHeight}x${_inputChannels}');
      print('Output shape: $outputShape');
      print('Input type: ${inputTensor.type}');
      print('Output type: ${outputTensor.type}');
      
      // Validate expected input size (model was trained on 64x64)
      if (_inputWidth == 64 && _inputHeight == 64) {
        print('✅ Model input size matches training: 64x64');
      } else {
        print('⚠️  WARNING: Model input size is ${_inputWidth}x${_inputHeight}, expected 64x64');
      }
      
      // Validate expected channels (model expects RGB = 3 channels)
      if (_inputChannels == 3) {
        print('✅ Model expects RGB images (3 channels)');
      } else {
        print('⚠️  WARNING: Model expects $_inputChannels channels, expected 3 (RGB)');
      }
      
      // Validate we got valid dimensions
      if (_inputWidth == null || _inputHeight == null || _inputChannels == null) {
        throw Exception('Failed to extract input dimensions from model shape: $inputShape');
      }
      
      if (_inputChannels != 3 && _inputChannels != 1) {
        throw Exception('Unsupported number of channels: $_inputChannels (expected 1 or 3)');
      }
      
      // Warn if output shape doesn't match expected classes (but don't fail)
      if (outputShape.length == 2 && outputShape[1] != numClasses) {
        print('WARNING: Model output shape has ${outputShape[1]} classes, expected $numClasses');
      }
      
      _isInitialized = true;
    } catch (e) {
      final errorMsg = e.toString();
      if (errorMsg.contains('Invalid arguments') || 
          errorMsg.contains('Unable to create model from buffer')) {
        throw Exception(
          'Invalid TFLite model file!\n\n'
          'The disaster.tflite file is corrupted or not a valid TFLite binary.\n\n'
          'SOLUTION:\n'
          '1. Delete assets/disaster.tflite if it exists\n'
          '2. Convert disaster.h5 again: python convert_h5_to_tflite.py\n'
          '3. Verify the file is binary (not text) and 1-50 MB in size\n'
          '4. Run: flutter clean && flutter pub get\n'
          '5. Rebuild the app\n\n'
          'Original error: $errorMsg'
        );
      }
      rethrow;
    }
  }
  
  /// Detect disaster type from image bytes
  /// Returns list of predictions with confidence scores
  Future<List<Prediction>> detectDisaster(Uint8List imageBytes) async {
    if (!_isInitialized) {
      await initialize();
    }
    
    if (_interpreter == null) {
      throw Exception('Model not initialized. Call initialize() first.');
    }
    
    try {
      // Ensure model is initialized with correct dimensions
      if (_inputWidth == null || _inputHeight == null || _inputChannels == null) {
        throw Exception('Model dimensions not initialized. Call initialize() first.');
      }
      
      // Get input and output tensor info
      final inputTensor = _interpreter!.getInputTensors()[0];
      final outputTensor = _interpreter!.getOutputTensors()[0];
      final inputType = inputTensor.type;
      final outputType = outputTensor.type;
      final inputShape = inputTensor.shape;
      final outputShape = outputTensor.shape;
      
      // Preprocess image: dynamically resize to model's expected size
      final preprocessedImage = _preprocessImage(imageBytes);
      
      // Convert preprocessed image to flat typed array matching tensor requirements
      // Input shape: [1, H, W, C] -> flat array of size 1 * H * W * C
      final inputSize = 1 * _inputHeight! * _inputWidth! * _inputChannels!;
      final inputBuffer = Float32List(inputSize);
      
      // Flatten the nested list structure into a 1D array
      // IMPORTANT: TFLite expects data in row-major order: [batch, height, width, channels]
      int index = 0;
      for (var batch in preprocessedImage) {
        for (var row in batch) {
          for (var pixel in row) {
            if (_inputChannels == 3) {
              // RGB: [R, G, B] - order matches training
              inputBuffer[index++] = pixel[0].clamp(0.0, 1.0); // R
              inputBuffer[index++] = pixel[1].clamp(0.0, 1.0); // G
              inputBuffer[index++] = pixel[2].clamp(0.0, 1.0); // B
            } else if (_inputChannels == 1) {
              // Grayscale: single channel
              inputBuffer[index++] = pixel[0].clamp(0.0, 1.0);
            }
          }
        }
      }
      
      // Validate input buffer size
      if (index != inputSize) {
        throw Exception(
          'Input buffer size mismatch!\n'
          'Expected: $inputSize elements\n'
          'Got: $index elements\n'
          'Input shape: $inputShape'
        );
      }
      
      // Prepare output buffer - shape: [1, numClasses]
      final outputSize = outputShape[0] * outputShape[1];
      final outputBuffer = Float32List(outputSize);
      
      // Run inference using typed buffers
      // Create nested structure matching tensor shape [1, H, W, C]
      final reshapedInput = List.generate(
        1, // batch dimension
        (_) => List.generate(
          _inputHeight!,
          (h) => List.generate(
            _inputWidth!,
            (w) => List.generate(
              _inputChannels!,
              (c) {
                // Calculate flat index: h*W*C + w*C + c
                final flatIdx = h * _inputWidth! * _inputChannels! + 
                               w * _inputChannels! + c;
                return inputBuffer[flatIdx];
              },
            ),
          ),
        ),
      );
      
      // Prepare output as nested list matching output shape [1, numClasses]
      final reshapedOutput = List.generate(
        outputShape[0],
        (_) => List<dynamic>.filled(outputShape[1], 0.0),
      );
      
      // Run inference with reshaped data
      try {
        _interpreter!.run(reshapedInput, reshapedOutput);
        
        // Extract predictions from reshaped output to flat buffer
        for (int i = 0; i < outputShape[1] && i < outputBuffer.length; i++) {
          final value = reshapedOutput[0][i];
          outputBuffer[i] = (value is num) ? value.toDouble() : 0.0;
        }
      } catch (e) {
        throw Exception(
          'Model inference failed!\n'
          'Input shape: $inputShape (${inputBuffer.length} elements)\n'
          'Output shape: $outputShape (${outputBuffer.length} elements)\n'
          'Input type: $inputType\n'
          'Output type: $outputType\n'
          'Input dimensions: ${_inputWidth}x${_inputHeight}x${_inputChannels}\n'
          'Input buffer sample (first 12): ${inputBuffer.take(12).toList()}\n'
          'Error details: $e'
        );
      }
      
      // Extract predictions from output buffer
      // Output shape is [1, numClasses], so we need to handle batch dimension
      List<double> predictions;
      if (outputShape[0] == 1) {
        // Single batch: take all elements
        predictions = outputBuffer.toList();
      } else {
        // Multiple batches: take first batch
        predictions = outputBuffer.sublist(0, outputShape[1]).toList();
      }
      
      // Validate predictions
      if (predictions.isEmpty) {
        throw Exception('Model returned empty predictions');
      }
      
      if (predictions.length != numClasses) {
        print('WARNING: Expected $numClasses predictions, got ${predictions.length}');
      }
      
      print('Model inference successful! Predictions: $predictions');
      
      // Convert to Prediction objects
      final result = <Prediction>[];
      final numPredictions = predictions.length < modelClasses.length 
          ? predictions.length 
          : modelClasses.length;
      
      for (int i = 0; i < numPredictions; i++) {
        final confidence = predictions[i];
        // Include all predictions (model outputs probabilities for all classes)
        result.add(Prediction(
          label: modelClasses[i],
          score: confidence.clamp(0.0, 1.0),
        ));
      }
      
      // Sort by confidence (highest first)
      result.sort((a, b) => b.score.compareTo(a.score));
      
      // Return all 4 predictions (model outputs all classes)
      return result;
    } catch (e) {
      throw Exception('Failed to run inference: $e');
    }
  }
  
  /// Preprocess image for model input
  /// Matches the training preprocessing exactly:
  /// - Resize to model's expected size (64x64 from training)
  /// - Normalize to [0, 1] range (rescaling by 1./255)
  /// - RGB format (3 channels)
  List<List<List<List<double>>>> _preprocessImage(Uint8List imageBytes) {
    try {
      // Ensure dimensions are set
      if (_inputWidth == null || _inputHeight == null || _inputChannels == null) {
        throw Exception('Model input dimensions not set. Initialize model first.');
      }
      
      // Decode image
      final image = img.decodeImage(imageBytes);
      if (image == null) {
        throw Exception('Failed to decode image');
      }
      
      // Use image as-is - decodeImage handles format conversion automatically
      // The image package will provide RGB values via getPixel() regardless of source format
      img.Image processedImage = image;
      
      // Dynamically resize to model's expected input size (not hardcoded)
      final resized = img.copyResize(
        processedImage,
        width: _inputWidth!,
        height: _inputHeight!,
        interpolation: img.Interpolation.linear,
      );
      
      // Convert to normalized float array [1, H, W, C]
      // Shape matches model's expected input exactly
      final input = List.generate(
        1, // batch size
        (_) => List.generate(
          _inputHeight!, // height (from model)
          (y) => List.generate(
            _inputWidth!, // width (from model)
            (x) {
              final pixel = resized.getPixel(x, y);
              
              if (_inputChannels == 3) {
                // RGB: normalize each channel to [0, 1]
                // getPixel() provides RGB values regardless of source format
                return [
                  pixel.r / 255.0, // Red channel
                  pixel.g / 255.0, // Green channel
                  pixel.b / 255.0, // Blue channel
                ];
              } else if (_inputChannels == 1) {
                // Grayscale: use single channel (average RGB or just red)
                final gray = (pixel.r + pixel.g + pixel.b) / 3.0;
                return [gray / 255.0];
              } else {
                throw Exception('Unsupported number of channels: $_inputChannels');
              }
            },
          ),
        ),
      );
      
      return input;
    } catch (e) {
      throw Exception('Failed to preprocess image: $e');
    }
  }
  
  /// Dispose resources
  void dispose() {
    _interpreter?.close();
    _interpreter = null;
    _isInitialized = false;
    _inputWidth = null;
    _inputHeight = null;
    _inputChannels = null;
  }
}

