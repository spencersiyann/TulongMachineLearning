# Incidents1M Dataset Integration

## Overview

The app now uses the **Incidents1M dataset approach** for disaster detection, based on the research paper:
[Incidents1M: a large-scale dataset of images with natural disasters, damage, and incidents](https://arxiv.org/abs/2201.04236)

## What Changed

### Before:
- Only detected severity (LOW/MEDIUM/HIGH)
- Generic damage detection

### Now:
1. **Detects Disaster Type First** (based on Incidents1M's 43 categories)
   - Fire, Wildfire
   - Flood, Flooding, Tsunami
   - Earthquake
   - Tornado, Hurricane, Cyclone
   - Landslide, Mudslide, Avalanche
   - Storm, Thunderstorm
   - Volcano, Eruption
   - Structural Collapse
   - And more...

2. **Then Determines Severity** (aware of disaster type)
   - Fire + heavy smoke → HIGH
   - Flood + deep water → HIGH
   - Earthquake + structural damage → HIGH
   - Minor debris only → LOW
   - Type-aware severity assessment

## How It Works

```
Image Upload
    ↓
AI Service (detects incidents)
    ↓
Disaster Type Detector (identifies type from 43 categories)
    ↓
Severity Mapper (assesses severity based on type)
    ↓
Result: Disaster Type + Severity Status
```

## Incidents1M Categories Supported

The app can detect these disaster types (from Incidents1M's 43 categories):

### Fire-Related
- Fire
- Wildfire

### Water-Related
- Flood
- Flooding
- Tsunami

### Geological
- Earthquake
- Landslide
- Mudslide
- Avalanche
- Volcano
- Eruption

### Weather
- Tornado
- Hurricane
- Cyclone
- Storm
- Thunderstorm
- Blizzard

### Structural
- Collapse
- Explosion
- Accident
- Crash

## UI Updates

The app now displays:
1. **Disaster Type Badge** (with icon)
   - Shows detected disaster type
   - Example: "Fire", "Flood", "Earthquake"

2. **Severity Status Badge**
   - Shows LOW/MEDIUM/HIGH
   - Color-coded (Green/Orange/Red)

3. **Confidence Score**
   - Shows confidence in assessment

## Example Results

### Fire Image:
```
Disaster Type: 🔥 Fire
Severity: HIGH (85% confidence)
```

### Flood Image:
```
Disaster Type: 💧 Flood
Severity: HIGH (78% confidence)
```

### Minor Damage:
```
Disaster Type: ⚠️ General Damage
Severity: LOW (58% confidence)
```

## Files Updated

1. **`lib/models.dart`**
   - Added `DisasterTypeResult` model
   - Updated `SeverityResult` to include disaster type

2. **`lib/disaster_type_detector.dart`** ⭐ NEW
   - Detects disaster type from predictions
   - Maps to Incidents1M categories
   - Provides display names

3. **`lib/severity_mapper.dart`**
   - Now accepts disaster type
   - Type-aware severity assessment
   - Different rules for different disaster types

4. **`lib/severity_engine.dart`**
   - Step 1: Detect disaster type
   - Step 2: Assess severity

5. **`lib/preview_screen.dart`**
   - Shows disaster type badge
   - Shows severity badge
   - Icons for different disaster types

## Benefits

✅ **More Informative**: Users know what type of disaster
✅ **Better Accuracy**: Type-aware severity assessment
✅ **Based on Research**: Uses Incidents1M dataset patterns
✅ **Extensible**: Easy to add more disaster types

## Future Enhancements

- Use actual Incidents1M-trained model (if available on Hugging Face)
- Add place detection (49 place categories from Incidents1M)
- Multi-label detection (detect multiple disaster types)
- Fine-tune model on Incidents1M dataset

## Reference

**Paper**: [Incidents1M: a large-scale dataset of images with natural disasters, damage, and incidents](https://arxiv.org/abs/2201.04236)

**Dataset Stats**:
- 977,088 images
- 43 incident categories
- 49 place categories



