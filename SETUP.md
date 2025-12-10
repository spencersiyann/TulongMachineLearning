# Setup Guide

## Quick Start

1. **Initialize Flutter project** (if not already done):
   ```bash
   flutter create .
   ```

2. **Install dependencies**:
   ```bash
   flutter pub get
   ```

3. **Configure Android Permissions**

   Edit `android/app/src/main/AndroidManifest.xml` and add these permissions inside the `<manifest>` tag:

   ```xml
   <uses-permission android:name="android.permission.CAMERA"/>
   <uses-permission android:name="android.permission.READ_EXTERNAL_STORAGE"/>
   <uses-permission android:name="android.permission.WRITE_EXTERNAL_STORAGE"/>
   ```

   For Android 13+ (API 33+), also add:
   ```xml
   <uses-permission android:name="android.permission.READ_MEDIA_IMAGES"/>
   ```

4. **Set Hugging Face API Key**

   Open `lib/ai_service.dart` and replace:
   ```dart
   static const String hfApiKey = "PASTE_YOUR_HF_API_KEY_HERE";
   ```
   
   With your actual API key from https://huggingface.co/settings/tokens

5. **Run the app**:
   ```bash
   flutter run
   ```

## Testing Without API Key

If you don't have a Hugging Face API key yet, the app will automatically use a mock analysis function for testing. You'll see simulated LOW/MEDIUM/HIGH results.

## Troubleshooting

- **Camera not working**: Check that camera permission is granted in device settings
- **Gallery not working**: Check that storage permission is granted
- **API errors**: Verify your Hugging Face API key is correct and has inference access

