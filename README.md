# Disaster Image Assessor

A Flutter Android app that assesses disaster images into severity levels (LOW/MEDIUM/HIGH) using AI incident detection and rule-based severity mapping.

## Features

- 📸 Capture images from camera
- 🖼️ Upload images from gallery
- 🤖 AI-powered incident detection (fire, flood, smoke, damage, etc.)
- 🎯 Rule-based severity mapping to LOW/MEDIUM/HIGH
- 📊 Confidence score display
- 🎨 Clean, simple UI

## Architecture

The app uses a modular architecture with clear separation of concerns:

1. **AiService** - Calls inference endpoint to detect incidents (fire, flood, smoke, etc.)
2. **SeverityMapper** - Rule-based mapping from incident predictions to severity levels
3. **SeverityEngine** - Abstract interface allowing future model-based approach
4. **RuleBasedSeverityEngine** - Current MVP implementation

### Flow

```
Image → AiService (detect incidents) → SeverityMapper (map to severity) → Result
```

## Setup Instructions

### 1. Prerequisites

- Flutter SDK (3.0.0 or higher)
- Android Studio / VS Code with Flutter extensions
- Android device or emulator

### 2. Install Dependencies

```bash
flutter pub get
```

### 3. Configure API Key and Endpoint

1. Open `lib/ai_service.dart`
2. Replace the placeholders:

```dart
static const String apiKey = "YOUR_ACTUAL_API_KEY";
static const String endpointUrl = "https://YOUR-INFERENCE-ENDPOINT";
```

### 4. Run the App

```bash
flutter run
```

## Project Structure

```
lib/
├── main.dart                 # App entry point
├── home_screen.dart          # Main screen with capture/upload buttons
├── preview_screen.dart        # Image preview and analysis results
├── ai_service.dart           # Inference endpoint integration
├── severity_mapper.dart      # Rule-based severity mapping
├── severity_engine.dart      # Abstract engine interface
└── models.dart               # Prediction and SeverityResult models
```

## How It Works

1. User captures or uploads an image
2. Image is sent to inference endpoint via `AiService`
3. Endpoint returns incident predictions (e.g., `[{"label": "fire", "score": 0.80}, ...]`)
4. `SeverityMapper` applies rule-based logic to map incidents to severity:
   - Fire + heavy smoke/flames → HIGH
   - Flood + deep water → HIGH
   - Minor debris only → LOW
   - Low confidence → MEDIUM
   - Otherwise → MEDIUM
5. Result displayed with status badge and confidence

## Severity Mapping Rules

The `SeverityMapper` implements these rules (editable in `severity_mapper.dart`):

- **HIGH**: Fire + (heavy smoke OR visible flames) with high confidence
- **HIGH**: Flood + deep/high water indicators
- **LOW**: Only minor debris/light damage cues
- **MEDIUM**: Default, or if top incident confidence < 0.55

## API Endpoint Format

The inference endpoint should return JSON in this format:

```json
[
  {"label": "fire", "score": 0.80},
  {"label": "smoke", "score": 0.65},
  {"label": "flood", "score": 0.10}
]
```

## Mock Mode

If API key/endpoint is not configured, the app uses mock predictions for testing.

## Future Extensibility

The `SeverityEngine` interface allows swapping to a model-based approach:

- `RuleBasedSeverityEngine` (current MVP)
- `ModelBasedSeverityEngine` (stub for future 3-class model)

## Dependencies

- `image_picker`: Camera and gallery access
- `http`: API requests
- `flutter_spinkit`: Loading animations

## License

This project is for educational purposes.
