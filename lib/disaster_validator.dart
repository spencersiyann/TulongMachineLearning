import 'models.dart';

/// Validates if detected predictions are actually disasters or just normal photos
/// Prevents false positives from random/normal photos
/// SMART: Checks disaster keywords FIRST before rejecting
class DisasterValidator {
  // Minimum confidence threshold for disaster detection
  // Model outputs: cyclone, earthquake, wildfire, flood
  // Lowered threshold to improve detection sensitivity while maintaining accuracy
  static const double minDisasterConfidence = 0.35;
  
  // Normal/benign objects that should NOT trigger disaster detection
  static const List<String> normalObjects = [
    // Common objects
    'person', 'people', 'human', 'face', 'portrait', 'selfie',
    'animal', 'dog', 'cat', 'bird', 'pet',
    'food', 'meal', 'dish', 'restaurant', 'cooking',
    'vehicle', 'car', 'bus', 'truck', 'motorcycle', 'bicycle',
    'building', 'house', 'home', 'office', 'shop', 'store',
    'nature', 'tree', 'flower', 'plant', 'grass', 'sky', 'cloud',
    'beach', 'ocean', 'sea', 'mountain', 'hill', 'valley',
    'street', 'road', 'sidewalk', 'park', 'garden',
    'indoor', 'room', 'bedroom', 'kitchen', 'bathroom',
    'furniture', 'chair', 'table', 'bed', 'sofa',
    'electronics', 'phone', 'computer', 'television', 'laptop',
    'sports', 'game', 'play', 'toy', 'ball',
    'clothing', 'shirt', 'dress', 'shoe', 'hat',
    'text', 'sign', 'letter', 'word', 'book',
    'art', 'painting', 'drawing', 'sculpture',
    'music', 'instrument', 'guitar', 'piano',
  ];
  
  // Normal scenes that should NOT trigger disaster detection
  static const List<String> normalScenes = [
    'normal', 'regular', 'ordinary', 'typical', 'usual',
    'peaceful', 'calm', 'quiet', 'serene', 'tranquil',
    'beautiful', 'pretty', 'nice', 'pleasant', 'lovely',
    'sunny', 'clear', 'bright', 'daylight', 'sunshine',
    'happy', 'joyful', 'cheerful', 'smiling', 'laughing',
    'celebration', 'party', 'festival', 'event', 'gathering',
    'vacation', 'travel', 'tourism', 'sightseeing', 'tourist',
    'family', 'friends', 'group', 'together', 'social',
    'work', 'office', 'business', 'meeting', 'professional',
    'education', 'school', 'classroom', 'learning', 'study',
    'shopping', 'market', 'mall', 'store', 'retail',
    'entertainment', 'movie', 'show', 'performance', 'concert',
  ];
  
  // Disaster indicators - TFLite model classes only
  // Model outputs exactly: cyclone, earthquake, wildfire, flood
  static const List<String> disasterIndicators = [
    'cyclone',
    'earthquake', 
    'wildfire',
    'flood',
  ];
  
  /// Validates if predictions indicate a real disaster
  /// Model outputs: cyclone, earthquake, wildfire, flood
  /// Returns true if it's a valid disaster, false if it's likely a normal photo
  bool isValidDisaster(List<Prediction> predictions) {
    if (predictions.isEmpty) {
      return false;
    }
    
    // Sort by confidence
    final sortedPredictions = List<Prediction>.from(predictions)
      ..sort((a, b) => b.score.compareTo(a.score));
    
    final topPrediction = sortedPredictions[0];
    final topConfidence = topPrediction.score;
    final topLabel = topPrediction.label.toLowerCase();
    
    // Rule 1: Check if top label is one of the 4 disaster types
    bool isDisasterType = _hasDisasterIndicator(topLabel);
    
    // Rule 2: If it's a disaster type and confidence is sufficient, it's valid
    if (isDisasterType && topConfidence >= minDisasterConfidence) {
      return true;
    }
    
    // Rule 3: If confidence is too low, reject
    if (topConfidence < minDisasterConfidence) {
      return false;
    }
    
    // Rule 4: If top prediction is a normal object/scene, reject
    if (_isNormalObject(topLabel)) {
      return false;
    }
    
    // Rule 5: If we have a disaster type with reasonable confidence, accept
    if (isDisasterType) {
      return true;
    }
    
    // Default: reject if not clearly a disaster
    return false;
  }
  
  /// Checks if a label is a normal/benign object
  bool _isNormalObject(String label) {
    for (final normal in normalObjects) {
      if (label.contains(normal)) {
        return true;
      }
    }
    
    for (final scene in normalScenes) {
      if (label.contains(scene)) {
        return true;
      }
    }
    
    return false;
  }
  
  /// Checks if a label has disaster indicators
  bool _hasDisasterIndicator(String label) {
    for (final indicator in disasterIndicators) {
      if (label.contains(indicator)) {
        return true;
      }
    }
    return false;
  }
  
  /// Gets confidence level for disaster detection
  /// Returns confidence score (0.0 to 1.0) indicating how confident we are it's a disaster
  double getDisasterConfidence(List<Prediction> predictions) {
    if (predictions.isEmpty) {
      return 0.0;
    }
    
    final sortedPredictions = List<Prediction>.from(predictions)
      ..sort((a, b) => b.score.compareTo(a.score));
    
    final topPrediction = sortedPredictions[0];
    final topConfidence = topPrediction.score;
    final topLabel = topPrediction.label.toLowerCase();
    
    // Base confidence from top prediction
    double confidence = topConfidence;
    
    // Boost if has disaster indicators
    if (_hasDisasterIndicator(topLabel)) {
      confidence = (confidence * 1.1).clamp(0.0, 1.0);
    }
    
    // Reduce if it's a normal object
    if (_isNormalObject(topLabel)) {
      confidence = (confidence * 0.5).clamp(0.0, 1.0);
    }
    
    // Boost if multiple disaster predictions
    int disasterCount = 0;
    for (final pred in sortedPredictions.take(5)) {
      final label = pred.label.toLowerCase();
      if (!_isNormalObject(label) && pred.score >= 0.55) {
        disasterCount++;
      }
    }
    
    if (disasterCount >= 2) {
      confidence = (confidence * 1.05).clamp(0.0, 1.0);
    }
    
    return confidence;
  }
}

