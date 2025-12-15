# Fix: Invalid TFLite Model Error

## Problem
Error: "Failed to load TFLite model Invalid arguments Unable to create model from buffer"

## Cause
The `assets/disaster.tflite` file is either:
1. A placeholder text file (not a binary TFLite model)
2. Corrupted during conversion
3. Not properly converted from H5

## Solution

### Step 1: Check Current File
```bash
# Check if file exists and size
ls -lh assets/disaster.tflite
```

If file is < 1MB or contains text like "PLACEHOLDER", it's invalid.

### Step 2: Delete Invalid File
```bash
# Delete the placeholder/invalid file
rm assets/disaster.tflite
# Or on Windows:
del assets\disaster.tflite
```

### Step 3: Convert Model Properly
```bash
# Make sure you have TensorFlow installed
pip install tensorflow

# Run conversion script
python convert_h5_to_tflite.py
```

### Step 4: Verify Conversion
The converted file should:
- ✅ Be in `assets/disaster.tflite`
- ✅ Be a binary file (not text)
- ✅ Be at least 1-50 MB in size
- ✅ Start with TFLite magic bytes

### Step 5: Rebuild App
```bash
flutter clean
flutter pub get
flutter build apk --release
```

## Manual Conversion (If Script Fails)

```python
import tensorflow as tf
import os

# Load H5 model
print("Loading disaster.h5...")
model = tf.keras.models.load_model('disaster.h5')

# Convert to TFLite
print("Converting to TFLite...")
converter = tf.lite.TFLiteConverter.from_keras_model(model)
converter.optimizations = [tf.lite.Optimize.DEFAULT]
tflite_model = converter.convert()

# Save to assets folder
os.makedirs('assets', exist_ok=True)
output_path = 'assets/disaster.tflite'

print(f"Saving to {output_path}...")
with open(output_path, 'wb') as f:
    f.write(tflite_model)

file_size = os.path.getsize(output_path) / (1024 * 1024)
print(f"✅ Success! Model saved: {file_size:.2f} MB")
```

## Verification Checklist

- [ ] `disaster.h5` exists in project root
- [ ] Python and TensorFlow are installed
- [ ] Conversion script runs without errors
- [ ] `assets/disaster.tflite` is created
- [ ] File size is reasonable (1-50 MB)
- [ ] File is binary (not text)
- [ ] `pubspec.yaml` includes assets folder
- [ ] `flutter pub get` completed
- [ ] App rebuilt after adding model

## Common Issues

**Issue**: "File is too small"
- **Fix**: Model wasn't converted properly. Re-run conversion.

**Issue**: "Unable to create model from buffer"
- **Fix**: File is corrupted or text. Delete and re-convert.

**Issue**: "Model file not found"
- **Fix**: Check `pubspec.yaml` has `assets/` folder listed.


