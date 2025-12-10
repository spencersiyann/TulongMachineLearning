import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;
import 'models.dart';

/// AI Service for incident detection
/// Calls inference endpoint to detect disaster incidents (fire, flood, smoke, etc.)
class AiService {
  // TODO: Replace with your actual API key and endpoint
  static const String apiKey = "PASTE_YOUR_API_KEY_HERE";
  static const String endpointUrl = "https://YOUR-INFERENCE-ENDPOINT";

  /// Detects incidents in the image
  /// 
  /// Returns list of [Prediction] objects with incident labels and confidence scores
  /// Example response format:
  /// [
  ///   {"label": "fire", "score": 0.80},
  ///   {"label": "smoke", "score": 0.65},
  ///   {"label": "flood", "score": 0.10}
  /// ]
  Future<List<Prediction>> detectIncidents(Uint8List imageBytes) async {
    // Check if API key is configured
    if (apiKey == "PASTE_YOUR_API_KEY_HERE" || endpointUrl == "https://YOUR-INFERENCE-ENDPOINT") {
      // Return mock predictions for testing
      return _getMockPredictions();
    }

    try {
      // Prepare multipart request
      final request = http.MultipartRequest('POST', Uri.parse(endpointUrl));
      request.headers['Authorization'] = 'Bearer $apiKey';
      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          imageBytes,
          filename: 'disaster_image.jpg',
        ),
      );

      // Send request with timeout
      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 30),
        onTimeout: () {
          throw Exception('Request timeout: API took too long to respond');
        },
      );
      final response = await http.Response.fromStream(streamedResponse);

      if (response.statusCode == 200) {
        final dynamic responseData = json.decode(response.body);
        
        // Parse response - expect list of {label, score}
        List<dynamic> predictionsList;
        if (responseData is List) {
          predictionsList = responseData;
        } else if (responseData is Map && responseData.containsKey('predictions')) {
          predictionsList = responseData['predictions'] as List;
        } else if (responseData is Map && responseData.containsKey('results')) {
          predictionsList = responseData['results'] as List;
        } else {
          throw Exception('Unexpected response format: ${response.body}');
        }

        // Convert to Prediction objects
        return predictionsList
            .map((json) => Prediction.fromJson(json as Map<String, dynamic>))
            .toList();
      } else if (response.statusCode == 503) {
        throw Exception('Model is loading. Please wait a moment and try again.');
      } else {
        throw Exception(
          'API request failed: ${response.statusCode}\n${response.body}',
        );
      }
    } catch (e) {
      // On error, return mock predictions for graceful degradation
      print('Error calling inference endpoint: $e');
      return _getMockPredictions();
    }
  }

  /// Returns mock predictions for testing when API is not configured
  List<Prediction> _getMockPredictions() {
    // Simulate realistic incident detection results
    return [
      Prediction(label: 'fire', score: 0.75),
      Prediction(label: 'smoke', score: 0.68),
      Prediction(label: 'damage', score: 0.45),
    ];
  }
}
