# Model Conversion Guide: H5 → TFLite

## Quick Start

### Step 1: Install TensorFlow
```bash
pip install tensorflow
```

Or use the requirements file:
```bash
pip install -r requirements.txt
```

### Step 2: Run Conversion Script
```bash
python convert_h5_to_tflite.py
```

That's it! The script will:
- ✅ Check if TensorFlow is installed
- ✅ Verify disaster.h5 exists
- ✅ Load and validate the model
- ✅ Convert to TFLite format
- ✅ Save to assets/disaster.tflite
- ✅ Show model information

## What the Script Does

1. **Loads your H5 model** - Reads disaster.h5 from current directory
2. **Validates model** - Checks input/output shapes and classes
3. **Converts to TFLite** - Optimizes for mobile devices
4. **Saves to assets/** - Places disaster.tflite in the correct location

## Model Requirements

Your `disaster.h5` model should:
- ✅ Have 4 output classes: cyclone, earthquake, wildfire, flood
- ✅ Accept 224x224 RGB images as input
- ✅ Output probabilities for each class

## Troubleshooting

### "TensorFlow is not installed"
```bash
pip install tensorflow
```

### "disaster.h5 not found"
- Make sure `disaster.h5` is in the same directory as the script
- Check the file name (case-sensitive)

### "Failed to load model"
- Model might be corrupted
- Try re-saving the model in Python
- Check TensorFlow version compatibility

### "Failed to convert"
- Some operations might not be supported in TFLite
- Try without optimizations (remove `converter.optimizations` line)

## Manual Conversion (Alternative)

If the script doesn't work, you can convert manually:

```python
import tensorflow as tf

# Load model
model = tf.keras.models.load_model('disaster.h5')

# Convert
converter = tf.lite.TFLiteConverter.from_keras_model(model)
converter.optimizations = [tf.lite.Optimize.DEFAULT]
tflite_model = converter.convert()

# Save
with open('assets/disaster.tflite', 'wb') as f:
    f.write(tflite_model)

print("Conversion complete!")
```

## After Conversion

1. ✅ `assets/disaster.tflite` should exist
2. ✅ File size should be reasonable (typically 5-50MB)
3. ✅ Build your Flutter app: `flutter build apk --release`
4. ✅ The app will use the model for on-device inference

## Model Information

- **Input:** 224x224 RGB image (normalized to [0, 1])
- **Output:** 4 probabilities (cyclone, earthquake, wildfire, flood)
- **Format:** TensorFlow Lite (.tflite)
- **Optimization:** Size and speed optimized


