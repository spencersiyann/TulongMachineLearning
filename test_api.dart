import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;

void main() async {
  print('🔍 Testing Hugging Face API Endpoints...\n');
  
  // Get API key from environment variable
  const apiKey = String.fromEnvironment('HUGGING_FACE_API_KEY', defaultValue: 'YOUR_API_KEY_HERE');
  
  final models = [
    {
      'name': 'Google ViT',
      'url': 'https://api-inference.huggingface.co/models/google/vit-base-patch16-224',
    },
    {
      'name': 'Microsoft Swin',
      'url': 'https://api-inference.huggingface.co/models/microsoft/swin-base-patch4-window7-224',
    },
    {
      'name': 'Facebook ConvNeXt',
      'url': 'https://api-inference.huggingface.co/models/facebook/convnext-base-224',
    },
  ];
  
  // Create a small test image (1x1 pixel PNG)
  final testImageBytes = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg=='
  );
  
  for (final model in models) {
    print('Testing ${model['name']}...');
    try {
      final request = http.MultipartRequest('POST', Uri.parse(model['url']!));
      request.headers['Authorization'] = 'Bearer $apiKey';
      request.files.add(
        http.MultipartFile.fromBytes(
          'data',
          testImageBytes,
          filename: 'test.jpg',
        ),
      );
      
      final streamedResponse = await request.send().timeout(
        const Duration(seconds: 10),
      );
      final response = await http.Response.fromStream(streamedResponse);
      
      print('  Status Code: ${response.statusCode}');
      
      if (response.statusCode == 200) {
        print('  ✅ SUCCESS - Model is working!');
        try {
          final data = json.decode(response.body);
          if (data is List && data.isNotEmpty) {
            print('  📊 Got ${data.length} predictions');
            if (data.length > 0) {
              print('  Top prediction: ${data[0]}');
            }
          }
        } catch (e) {
          print('  ⚠️  Response: ${response.body.substring(0, 100)}...');
        }
      } else if (response.statusCode == 503) {
        print('  ⏳ Model is loading (503) - Try again in 10-20 seconds');
      } else if (response.statusCode == 401 || response.statusCode == 403) {
        print('  ❌ Authentication failed - Check your API key');
      } else if (response.statusCode == 410) {
        print('  ❌ Model unavailable (410) - This model is gone');
      } else {
        print('  ❌ Failed: ${response.statusCode}');
        print('  Response: ${response.body.substring(0, 200)}');
      }
    } catch (e) {
      print('  ❌ Error: $e');
    }
    print('');
  }
  
  print('\n📋 Summary:');
  print('If all models return 410 or fail, the API is not working.');
  print('If you see 503, wait 10-20 seconds and try again.');
  print('If you see 200, the API is working! ✅');
}



