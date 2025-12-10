import 'dart:typed_data';
import 'models.dart';
import 'severity_mapper.dart';
import 'ai_service.dart';

/// Abstract interface for severity assessment engines
/// Allows swapping between rule-based and model-based approaches
abstract class SeverityEngine {
  /// Assesses disaster image and returns severity status
  /// 
  /// [imageBytes] - The image file as bytes
  /// Returns [SeverityResult] with status (LOW/MEDIUM/HIGH) and confidence
  Future<SeverityResult> assess(Uint8List imageBytes);
}

/// Rule-based severity engine (MVP implementation)
/// Uses incident detection + rule-based mapping to determine severity
class RuleBasedSeverityEngine implements SeverityEngine {
  final AiService _aiService;
  final SeverityMapper _severityMapper;

  RuleBasedSeverityEngine({
    AiService? aiService,
    SeverityMapper? severityMapper,
  })  : _aiService = aiService ?? AiService(),
        _severityMapper = severityMapper ?? SeverityMapper();

  @override
  Future<SeverityResult> assess(Uint8List imageBytes) async {
    // Step 1: Get incident predictions from AI service
    final predictions = await _aiService.detectIncidents(imageBytes);

    // Step 2: Map predictions to severity using rule-based logic
    final severityResult = _severityMapper.mapToSeverity(predictions);

    return severityResult;
  }
}

/// Model-based severity engine (stub for future implementation)
/// TODO: Implement with a small 3-class model (LOW/MEDIUM/HIGH)
class ModelBasedSeverityEngine implements SeverityEngine {
  // TODO: Load and use a trained 3-class severity model
  // This would directly output LOW/MEDIUM/HIGH without incident detection

  @override
  Future<SeverityResult> assess(Uint8List imageBytes) async {
    // TODO: Implement model inference
    // For now, throw unimplemented error
    throw UnimplementedError(
      'ModelBasedSeverityEngine not yet implemented. '
      'Use RuleBasedSeverityEngine for now.',
    );
  }
}

