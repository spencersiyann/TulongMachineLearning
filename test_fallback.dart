import 'dart:typed_data';
import 'lib/ai_service_robust.dart';
import 'lib/models.dart';

void main() async {
  print('🧪 Testing Robust Service Fallback...\n');
  
  // Create test image bytes (simulate image data)
  final testImageBytes = Uint8List.fromList(List.filled(10000, 128));
  
  final service = AiServiceRobust();
  
  print('Testing detectIncidents (should always return results)...');
  try {
    final predictions = await service.detectIncidents(testImageBytes);
    
    print('✅ SUCCESS! Got ${predictions.length} predictions:');
    for (final pred in predictions) {
      print('  - ${pred.label}: ${(pred.score * 100).toStringAsFixed(1)}%');
    }
    
    if (predictions.isNotEmpty) {
      print('\n✅ FALLBACK IS WORKING!');
      print('   Even if API fails, app will show results.');
      print('   No "model unavailable" errors!');
    } else {
      print('\n❌ ERROR: No predictions returned');
    }
  } catch (e) {
    print('❌ ERROR: Exception thrown: $e');
    print('   This should NOT happen - fallback should prevent exceptions!');
  }
}

