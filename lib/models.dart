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

/// Severity assessment result
class SeverityResult {
  final String severityStatus; // 'LOW', 'MEDIUM', or 'HIGH'
  final double severityConfidence; // 0.0 to 1.0
  final List<Prediction> incidentPredictions; // Original predictions for reference

  SeverityResult({
    required this.severityStatus,
    required this.severityConfidence,
    required this.incidentPredictions,
  });

  @override
  String toString() =>
      'SeverityResult(status: $severityStatus, confidence: $severityConfidence)';
}

