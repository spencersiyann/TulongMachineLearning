import 'models.dart';

/// Rule-based severity mapper
/// Maps incident predictions to severity levels (LOW/MEDIUM/HIGH)
class SeverityMapper {
  // Editable rule constants
  static const double highConfidenceThreshold = 0.55;
  static const double lowConfidenceThreshold = 0.55;
  static const double fireHighThreshold = 0.70;
  static const double smokeHighThreshold = 0.65;
  static const double floodHighThreshold = 0.70;

  /// Maps incident predictions to severity status
  /// 
  /// Rules:
  /// - If fire AND (heavy smoke OR visible flames) with high confidence → HIGH
  /// - If flood AND water-level indicates deep/high water → HIGH
  /// - If only minor debris/light damage cues → LOW
  /// - If top incident confidence is low (<0.55), downgrade to MEDIUM
  /// - Otherwise → MEDIUM
  SeverityResult mapToSeverity(List<Prediction> predictions) {
    if (predictions.isEmpty) {
      return SeverityResult(
        severityStatus: 'MEDIUM',
        severityConfidence: 0.3,
        incidentPredictions: predictions,
      );
    }

    // Sort by confidence (highest first)
    final sortedPredictions = List<Prediction>.from(predictions)
      ..sort((a, b) => b.score.compareTo(a.score));

    final topPrediction = sortedPredictions[0];
    final topConfidence = topPrediction.score;

    // Rule: If top incident confidence is low, downgrade to MEDIUM
    if (topConfidence < lowConfidenceThreshold) {
      return SeverityResult(
        severityStatus: 'MEDIUM',
        severityConfidence: topConfidence,
        incidentPredictions: sortedPredictions,
      );
    }

    // Extract incident types and scores
    final incidentMap = <String, double>{};
    for (final pred in sortedPredictions) {
      final label = pred.label.toLowerCase();
      incidentMap[label] = pred.score;
    }

    // Rule 1: Fire + (Heavy Smoke OR Visible Flames) → HIGH
    final hasFire = _hasIncident(incidentMap, ['fire', 'flame', 'burning']);
    final hasHeavySmoke = _hasIncident(incidentMap, ['smoke'], smokeHighThreshold);
    final hasVisibleFlames = _hasIncident(incidentMap, ['flame', 'burning'], fireHighThreshold);

    if (hasFire && (hasHeavySmoke || hasVisibleFlames)) {
      final fireScore = _getMaxScore(incidentMap, ['fire', 'flame', 'burning']);
      final smokeScore = _getMaxScore(incidentMap, ['smoke']);
      final combinedConfidence = ((fireScore + (smokeScore ?? 0)) / 2).clamp(0.0, 1.0);

      return SeverityResult(
        severityStatus: 'HIGH',
        severityConfidence: combinedConfidence,
        incidentPredictions: sortedPredictions,
      );
    }

    // Rule 2: Flood + Deep/High Water → HIGH
    final hasFlood = _hasIncident(incidentMap, ['flood', 'flooding', 'water']);
    final hasDeepWater = _hasIncident(
      incidentMap,
      ['flood', 'flooding', 'water', 'submerged', 'deep'],
      floodHighThreshold,
    );

    if (hasFlood && hasDeepWater) {
      final floodScore = _getMaxScore(incidentMap, ['flood', 'flooding', 'water']);
      return SeverityResult(
        severityStatus: 'HIGH',
        severityConfidence: floodScore ?? 0.7,
        incidentPredictions: sortedPredictions,
      );
    }

    // Rule 3: Only Minor Debris / Light Damage → LOW
    final hasMinorDebris = _hasIncident(incidentMap, ['debris', 'rubble', 'damage']);
    final hasOnlyMinorCues = sortedPredictions.length == 1 &&
        hasMinorDebris &&
        topConfidence < 0.65 &&
        !_hasIncident(incidentMap, ['fire', 'flood', 'smoke', 'explosion']);

    if (hasOnlyMinorCues) {
      return SeverityResult(
        severityStatus: 'LOW',
        severityConfidence: topConfidence,
        incidentPredictions: sortedPredictions,
      );
    }

    // Rule 4: Default to MEDIUM
    return SeverityResult(
      severityStatus: 'MEDIUM',
      severityConfidence: topConfidence,
      incidentPredictions: sortedPredictions,
    );
  }

  /// Checks if any of the given incident labels exist in the map
  bool _hasIncident(
    Map<String, double> incidentMap,
    List<String> labels, [
    double? minThreshold,
  ]) {
    for (final label in labels) {
      final score = incidentMap[label];
      if (score != null) {
        if (minThreshold == null || score >= minThreshold) {
          return true;
        }
      }
    }
    return false;
  }

  /// Gets the maximum score for given labels
  double? _getMaxScore(Map<String, double> incidentMap, List<String> labels) {
    double? maxScore;
    for (final label in labels) {
      final score = incidentMap[label];
      if (score != null && (maxScore == null || score > maxScore)) {
        maxScore = score;
      }
    }
    return maxScore;
  }
}

