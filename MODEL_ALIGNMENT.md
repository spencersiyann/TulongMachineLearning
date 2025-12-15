# Model Alignment with Training Code

## Model Architecture (from Training Notebook)

### Input Specifications
- **Size**: 64x64 pixels (NOT 224x224!)
- **Channels**: 3 (RGB)
- **Format**: Normalized to [0, 1] range (rescaling by 1./255)
- **Color Mode**: RGB

### Model Structure
```
Input: (64, 64, 3)
  ↓
Conv2D(32, 3x3) + ReLU
  ↓
MaxPool2D(2x2)
  ↓
Conv2D(32, 3x3) + ReLU
  ↓
MaxPool2D(2x2)
  ↓
Flatten
  ↓
Dense(128) + ReLU
  ↓
Dense(4) + Softmax
  ↓
Output: [Cyclone, Earthquake, Flood, Wildfire]
```

### Class Order (CRITICAL!)
The model outputs probabilities in this exact order:
1. **Index 0**: Cyclone
2. **Index 1**: Earthquake
3. **Index 2**: Flood
4. **Index 3**: Wildfire

**Important**: The Flutter code maps these to lowercase:
- Cyclone → 'cyclone'
- Earthquake → 'earthquake'
- Flood → 'flood'
- Wildfire → 'wildfire'

## Preprocessing Alignment

### Training Preprocessing
```python
# From notebook:
train_datagen = ImageDataGenerator(rescale = 1./255, ...)
# Images resized to (64, 64)
# Normalized to [0, 1] by dividing by 255
```

### Flutter Preprocessing (Now Matches)
```dart
// Resize to model's expected size (64x64)
final resized = img.copyResize(
  processedImage,
  width: _inputWidth!,  // Should be 64
  height: _inputHeight!, // Should be 64
);

// Normalize to [0, 1] (matches rescale = 1./255)
return [
  pixel.r / 255.0,  // Red channel
  pixel.g / 255.0,  // Green channel
  pixel.b / 255.0,  // Blue channel
];
```

## Changes Made

### 1. Updated Class Order
- Ensured class order matches model output: [cyclone, earthquake, flood, wildfire]
- Added comments explaining the mapping

### 2. Added Model Documentation
- Documented model architecture from training notebook
- Added input size validation (64x64)
- Added channel validation (RGB = 3)

### 3. Enhanced Conversion Script
- Validates input shape (should be 64x64x3)
- Shows class order information
- Better error messages

## Verification Checklist

After conversion, verify:
- [ ] Model input shape is [1, 64, 64, 3] or [64, 64, 3]
- [ ] Model output shape is [1, 4] or [4]
- [ ] Class order matches: Cyclone, Earthquake, Flood, Wildfire
- [ ] Preprocessing normalizes to [0, 1] range
- [ ] Images are resized to 64x64 before inference

## Testing

To verify alignment:
1. Convert model: `python convert_h5_to_tflite.py`
2. Check conversion output for shape validation
3. Test with known images from training set
4. Verify predictions match expected classes

## Common Issues

### Issue: Wrong Input Size
**Symptom**: Model expects 64x64 but code resizes to different size
**Solution**: Code now dynamically gets size from model, but should be 64x64

### Issue: Class Order Mismatch
**Symptom**: Predictions show wrong class names
**Solution**: Ensure class order in Flutter matches model output order

### Issue: Normalization Mismatch
**Symptom**: Predictions are always wrong or confidence is very low
**Solution**: Ensure preprocessing divides by 255.0 (not 255)

## Next Steps

1. **Re-convert model** with updated script:
   ```bash
   python convert_h5_to_tflite.py
   ```

2. **Verify model info** in conversion output:
   - Should show 64x64x3 input
   - Should show 4 output classes
   - Should validate shape

3. **Rebuild app**:
   ```bash
   flutter clean
   flutter pub get
   flutter build apk --release
   ```

4. **Test with training images** to verify predictions match


