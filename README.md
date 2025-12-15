# Disaster Image Assessor

Flutter Android app that uses on-device TensorFlow Lite model to classify disaster images into 4 types and assess severity.

## Model Classes

The app uses a TFLite model that classifies images into:
1. **Cyclone** - Severe weather, storms
2. **Earthquake** - Seismic activity
3. **Wildfire** - Fire, burning
4. **Flood** - Water, flooding

## Severity Levels

- **HIGH** - High confidence disaster detection (≥65%)
- **MEDIUM** - Moderate confidence (50-65%)
- **LOW** - Low confidence (30-50%)
- **NONE** - No disaster detected (normal photo)

## Setup

1. **Convert Model** (if not done):
   ```bash
   python convert_h5_to_tflite.py
   ```

2. **Build APK**:
   ```bash
   flutter build apk --release
   ```

## Features

- ✅ On-device inference (no internet required)
- ✅ Privacy (images never leave device)
- ✅ Fast local processing
- ✅ Works offline
- ✅ Smart validation (filters normal photos)

## Project Structure

```
lib/
  ├── tflite_service.dart      # TFLite model inference
  ├── severity_engine.dart     # Main assessment logic
  ├── severity_mapper_enhanced.dart  # Maps to severity levels
  ├── disaster_validator.dart   # Validates disaster vs normal photos
  ├── preview_screen.dart       # UI for results
  └── home_screen.dart          # Main UI

assets/
  └── disaster.tflite           # TFLite model (4 classes)
```

## How It Works

1. User captures/uploads image
2. TFLite model classifies: Cyclone, Earthquake, Wildfire, or Flood
3. Validator checks if it's a real disaster (not normal photo)
4. Severity mapper assigns: HIGH/MEDIUM/LOW based on confidence
5. Results displayed with icons and colors
