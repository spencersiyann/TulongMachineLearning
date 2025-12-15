/// Diagnostic tool to test model loading and inference
/// Run this to check if the model is working correctly
/// 
/// Usage: Add this to a test file or call from your app

import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:tflite_flutter/tflite_flutter.dart';
import 'package:image/image.dart' as img;

Future<void> diagnoseModel() async {
  print('=' * 60);
  print('MODEL DIAGNOSTIC TOOL');
  print('=' * 60);
  print();
  
  try {
    // Step 1: Check if model file exists
    print('Step 1: Checking model file...');
    const modelPath = 'assets/disaster.tflite';
    
    try {
      final assetData = await rootBundle.load(modelPath);
      final assetSize = assetData.lengthInBytes;
      print('✅ Model file found');
      print('   Path: $modelPath');
      print('   Size: ${(assetSize / (1024 * 1024)).toStringAsFixed(2)} MB');
      print('   Size in bytes: $assetSize');
      
      if (assetSize < 1000) {
        print('❌ ERROR: Model file is too small!');
        print('   This is likely a placeholder file, not a real model.');
        return;
      }
      print();
    } catch (e) {
      print('❌ ERROR: Cannot load model file');
      print('   Error: $e');
      print();
      print('SOLUTION:');
      print('  1. Run: python convert_h5_to_tflite.py');
      print('  2. Ensure disaster.tflite is in assets/ folder');
      print('  3. Check pubspec.yaml has assets section');
      return;
    }
    
    // Step 2: Load the model
    print('Step 2: Loading TFLite model...');
    Interpreter? interpreter;
    try {
      interpreter = await Interpreter.fromAsset(modelPath);
      print('✅ Model loaded successfully!');
      print();
    } catch (e) {
      print('❌ ERROR: Failed to load model');
      print('   Error: $e');
      print();
      print('POSSIBLE CAUSES:');
      print('  1. Model file is corrupted');
      print('  2. Model format is invalid');
      print('  3. TensorFlow Lite version incompatibility');
      print();
      print('SOLUTION:');
      print('  1. Delete assets/disaster.tflite');
      print('  2. Re-run: python convert_h5_to_tflite.py');
      print('  3. Ensure disaster.h5 is valid');
      return;
    }
    
    // Step 3: Check model structure
    print('Step 3: Analyzing model structure...');
    try {
      final inputTensors = interpreter.getInputTensors();
      final outputTensors = interpreter.getOutputTensors();
      
      if (inputTensors.isEmpty) {
        print('❌ ERROR: Model has no input tensors!');
        return;
      }
      if (outputTensors.isEmpty) {
        print('❌ ERROR: Model has no output tensors!');
        return;
      }
      
      final inputTensor = inputTensors[0];
      final outputTensor = outputTensors[0];
      
      print('✅ Model structure valid');
      print('   Input tensors: ${inputTensors.length}');
      print('   Output tensors: ${outputTensors.length}');
      print();
      print('Input Tensor Details:');
      print('   Shape: ${inputTensor.shape}');
      print('   Type: ${inputTensor.type}');
      print('   Name: ${inputTensor.name}');
      print();
      print('Output Tensor Details:');
      print('   Shape: ${outputTensor.shape}');
      print('   Type: ${outputTensor.type}');
      print('   Name: ${outputTensor.name}');
      print();
      
      // Extract dimensions
      final inputShape = inputTensor.shape;
      int? inputHeight, inputWidth, inputChannels;
      
      if (inputShape.length == 4) {
        inputHeight = inputShape[1];
        inputWidth = inputShape[2];
        inputChannels = inputShape[3];
      } else if (inputShape.length == 3) {
        inputHeight = inputShape[0];
        inputWidth = inputShape[1];
        inputChannels = inputShape[2];
      }
      
      print('Extracted Dimensions:');
      print('   Height: $inputHeight');
      print('   Width: $inputWidth');
      print('   Channels: $inputChannels');
      print();
      
    } catch (e) {
      print('❌ ERROR: Failed to analyze model structure');
      print('   Error: $e');
      return;
    }
    
    // Step 4: Test inference with dummy data
    print('Step 4: Testing inference with dummy data...');
    try {
      final inputTensor = interpreter.getInputTensors()[0];
      final outputTensor = interpreter.getOutputTensors()[0];
      final inputShape = inputTensor.shape;
      final outputShape = outputTensor.shape;
      
      // Calculate input size
      int inputSize = 1;
      for (var dim in inputShape) {
        if (dim > 0) inputSize *= dim;
      }
      
      // Create dummy input (all zeros, normalized)
      final inputBuffer = Float32List(inputSize);
      // Fill with normalized values (0.0 to 1.0)
      for (int i = 0; i < inputSize; i++) {
        inputBuffer[i] = 0.5; // Middle value
      }
      
      // Prepare output buffer
      int outputSize = 1;
      for (var dim in outputShape) {
        if (dim > 0) outputSize *= dim;
      }
      final outputBuffer = Float32List(outputSize);
      
      print('   Input buffer size: $inputSize');
      print('   Output buffer size: $outputSize');
      print('   Running inference...');
      
      // Run inference
      interpreter.run([inputBuffer], [outputBuffer]);
      
      print('✅ Inference successful!');
      print('   Output values: ${outputBuffer.take(4).toList()}');
      print();
      
      // Check if output is valid
      bool hasValidOutput = false;
      for (var value in outputBuffer) {
        if (value.isFinite && !value.isNaN) {
          hasValidOutput = true;
          break;
        }
      }
      
      if (!hasValidOutput) {
        print('⚠️  WARNING: Output contains invalid values (NaN or Infinity)');
      } else {
        print('✅ Output values are valid');
      }
      print();
      
    } catch (e) {
      print('❌ ERROR: Inference test failed');
      print('   Error: $e');
      print();
      print('POSSIBLE CAUSES:');
      print('  1. Input/output shape mismatch');
      print('  2. Data type mismatch');
      print('  3. Model expects different input format');
      return;
    }
    
    // Cleanup
    interpreter.close();
    
    print('=' * 60);
    print('✅ DIAGNOSTIC COMPLETE - MODEL IS WORKING!');
    print('=' * 60);
    
  } catch (e) {
    print('=' * 60);
    print('❌ DIAGNOSTIC FAILED');
    print('=' * 60);
    print('Error: $e');
    print();
    import 'dart:developer' as developer;
    developer.log('Full error details', error: e, stackTrace: StackTrace.current);
  }
}


