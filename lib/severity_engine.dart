import 'dart:typed_data';
import 'models.dart';
import 'severity_mapper_enhanced.dart';
import 'tflite_service.dart';
import 'disaster_validator.dart';

/// Abstract interface for severity assessment engines
/// Allows swapping between rule-based and model-based approaches
abstract class SeverityEngine {
  /// Assesses disaster image and returns severity status
  /// 
  /// [imageBytes] - The image file as bytes
  /// Returns [SeverityResult] with status (LOW/MEDIUM/HIGH) and confidence
  Future<SeverityResult> assess(Uint8List imageBytes);
}

/// TFLite-based severity engine
/// Uses on-device disaster.h5 model (cyclone, earthquake, wildfire, flood)
/// Step 1: Detect disaster type using TFLite model
/// Step 2: Determine severity using adial/response dataset patterns
class RuleBasedSeverityEngine implements SeverityEngine {
  final TfliteService _tfliteService;
  final SeverityMapperEnhanced _severityMapper;
  final DisasterValidator _disasterValidator;

  RuleBasedSeverityEngine({
    TfliteService? tfliteService,
    SeverityMapperEnhanced? enhancedMapper,
    DisasterValidator? disasterValidator,
  })  : _tfliteService = tfliteService ?? TfliteService(),
        _severityMapper = enhancedMapper ?? SeverityMapperEnhanced(),
        _disasterValidator = disasterValidator ?? DisasterValidator();
  
  /// Initialize the model (call this before first use)
  Future<void> initialize() async {
    await _tfliteService.initialize();
  }

  @override
  Future<SeverityResult> assess(Uint8List imageBytes) async {
    // Ensure model is initialized before use
    try {
      await _tfliteService.initialize();
    } catch (e) {
      throw Exception('Failed to initialize model: $e');
    }
    
    // Step 1: Get predictions from TFLite model (on-device)
    List<Prediction> predictions;
    try {
      predictions = await _tfliteService.detectDisaster(imageBytes);
    } catch (e) {
      throw Exception('Failed to run model inference: $e');
    }

    // Step 2: Validate if this is actually a disaster (not a normal photo)
    final isValidDisaster = _disasterValidator.isValidDisaster(predictions);
    
    // If not a valid disaster, return NONE status
    if (!isValidDisaster) {
      return SeverityResult(
        severityStatus: 'NONE',
        severityConfidence: 0.0,
        disasterType: 'none',
        typeConfidence: 0.0,
        incidentPredictions: predictions,
        isDisaster: false,
      );
    }
    
    // Step 3: Get disaster type from model predictions
    // Model outputs: cyclone, earthquake, wildfire, flood
    final topPrediction = predictions.isNotEmpty ? predictions[0] : null;
    final disasterType = topPrediction?.label ?? 'unknown';
    final typeConfidence = topPrediction?.score ?? 0.0;

    // Step 4: Map predictions to severity (aware of disaster type)
    final severityResult = _severityMapper.mapToSeverity(
      predictions,
      disasterType: disasterType,
      typeConfidence: typeConfidence,
    );
    
    // Ensure isDisaster is set correctly
    return SeverityResult(
      severityStatus: severityResult.severityStatus,
      severityConfidence: severityResult.severityConfidence,
      disasterType: disasterType,
      typeConfidence: typeConfidence,
      incidentPredictions: predictions,
      isDisaster: true,
    );
  }
}


