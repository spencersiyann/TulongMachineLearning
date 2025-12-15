import 'models.dart';

/// Severity Mapper for TFLite Model
/// Model classes: Cyclone, Earthquake, Wildfire, Flood
/// Maps model predictions to severity levels (LOW/MEDIUM/HIGH)
class SeverityMapperEnhanced {
  // Confidence thresholds for severity mapping
  // Enhanced thresholds for better classification accuracy
  static const double highSeverityThreshold = 0.60;  // Lowered from 0.65 for better detection
  static const double mediumSeverityThreshold = 0.45; // Lowered from 0.50
  static const double lowSeverityThreshold = 0.25;   // Lowered from 0.30

  /// Maps predictions to severity using adial/response dataset patterns
  /// 
  /// Based on dataset analysis:
  /// - HIGH: Critical problems requiring immediate response (fire, severe flood, structural collapse)
  /// - MEDIUM: Moderate problems with time-dependent solutions
  /// - LOW: Minor problems with localized impact
  SeverityResult mapToSeverity(
    List<Prediction> predictions, {
    String? disasterType,
    double? typeConfidence,
  }) {
    if (predictions.isEmpty) {
      return SeverityResult(
        severityStatus: 'MEDIUM',
        severityConfidence: 0.3,
        disasterType: disasterType ?? 'unknown',
        typeConfidence: typeConfidence ?? 0.0,
        incidentPredictions: predictions,
      );
    }

    // Sort by confidence
    final sortedPredictions = List<Prediction>.from(predictions)
      ..sort((a, b) => b.score.compareTo(a.score));

    final topPrediction = sortedPredictions[0];
    final topConfidence = topPrediction.score;

    // Low confidence → MEDIUM (uncertain predictions default to moderate)
    if (topConfidence < mediumSeverityThreshold) {
      return SeverityResult(
        severityStatus: 'MEDIUM',
        severityConfidence: topConfidence,
        disasterType: disasterType ?? 'damage',
        typeConfidence: typeConfidence ?? topConfidence,
        incidentPredictions: sortedPredictions,
      );
    }

    final detectedType = (disasterType?.toLowerCase() ?? topPrediction.label.toLowerCase());

    // ============================================
    // HIGH Severity Rules (Critical Problems)
    // Based on adial/response: problems requiring immediate action
    // ============================================

    // HIGH Severity Rules - All 4 disaster types can be HIGH if confidence is sufficient
    // Cyclone, Earthquake, Wildfire, Flood are all potentially severe disasters
    if (detectedType == 'cyclone' || 
        detectedType == 'earthquake' || 
        detectedType == 'wildfire' || 
        detectedType == 'flood') {
      // Check if confidence is high enough for HIGH severity
      if (topConfidence >= highSeverityThreshold) {
        return SeverityResult(
          severityStatus: 'HIGH',
          severityConfidence: topConfidence,
          disasterType: detectedType,
          typeConfidence: typeConfidence ?? topConfidence,
          incidentPredictions: sortedPredictions,
        );
      }
      // If confidence is medium-high, still mark as HIGH for critical disasters
      else if (topConfidence >= 0.55 && topConfidence < highSeverityThreshold) {
        // Boost confidence for critical disaster types
        final boostedConfidence = (topConfidence * 1.1).clamp(0.0, 1.0);
        if (boostedConfidence >= highSeverityThreshold) {
          return SeverityResult(
            severityStatus: 'HIGH',
            severityConfidence: boostedConfidence,
            disasterType: detectedType,
            typeConfidence: typeConfidence ?? topConfidence,
            incidentPredictions: sortedPredictions,
          );
        }
      }
    }

    // ============================================
    // LOW Severity Rules (Minor Problems)
    // From dataset: minor problems with localized impact
    // ============================================

    // LOW Severity Rules - Low confidence predictions
    if (topConfidence >= lowSeverityThreshold && topConfidence < mediumSeverityThreshold) {
      return SeverityResult(
        severityStatus: 'LOW',
        severityConfidence: topConfidence,
        disasterType: detectedType,
        typeConfidence: typeConfidence ?? topConfidence,
        incidentPredictions: sortedPredictions,
      );
    }

    // ============================================
    // MEDIUM Severity (Default)
    // From dataset: moderate problems with time-dependent solutions
    // ============================================

    // Default to MEDIUM for moderate problems
    // Most problems in dataset have time-dependent solutions (immediate, after week, after month)
    return SeverityResult(
      severityStatus: 'MEDIUM',
      severityConfidence: topConfidence,
      disasterType: detectedType,
      typeConfidence: typeConfidence ?? topConfidence,
      incidentPredictions: sortedPredictions,
    );
  }

}


