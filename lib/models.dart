/// Prediction model for incident detection results
class Prediction {
  final String label;
  final double score;

  Prediction({
    required this.label,
    required this.score,
  });

  factory Prediction.fromJson(Map<String, dynamic> json) {
    return Prediction(
      label: json['label'] as String? ?? '',
      score: (json['score'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'label': label,
      'score': score,
    };
  }

  @override
  String toString() => 'Prediction(label: $label, score: $score)';
}

/// Disaster type detection result (based on Incidents1M categories)
class DisasterTypeResult {
  final String disasterType; // e.g., 'fire', 'flood', 'earthquake', 'tornado'
  final double typeConfidence; // 0.0 to 1.0
  final List<Prediction> typePredictions; // All detected disaster types

  DisasterTypeResult({
    required this.disasterType,
    required this.typeConfidence,
    required this.typePredictions,
  });

  @override
  String toString() =>
      'DisasterTypeResult(type: $disasterType, confidence: $typeConfidence)';
}

/// Severity assessment result (aware of disaster type)
class SeverityResult {
  final String severityStatus; // 'NONE', 'LOW', 'MEDIUM', or 'HIGH'
  final double severityConfidence; // 0.0 to 1.0
  final String disasterType; // Detected disaster type ('none' if no disaster)
  final double typeConfidence; // Confidence in disaster type
  final List<Prediction> incidentPredictions; // Original predictions for reference
  final bool isDisaster; // True if this is a valid disaster, false if normal photo

  SeverityResult({
    required this.severityStatus,
    required this.severityConfidence,
    required this.disasterType,
    required this.typeConfidence,
    required this.incidentPredictions,
    this.isDisaster = true, // Default to true for backward compatibility
  });

  @override
  String toString() =>
      'SeverityResult(type: $disasterType, status: $severityStatus, confidence: $severityConfidence, isDisaster: $isDisaster)';
}

