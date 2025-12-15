# Assets Folder

## Required: disaster.tflite

**IMPORTANT:** You need to convert `disaster.h5` to `disaster.tflite` before building the app.

### Conversion Steps:

1. **Install TensorFlow:**
   ```bash
   pip install tensorflow
   ```

2. **Run conversion script:**
   ```bash
   python convert_h5_to_tflite.py
   ```

3. **Or manually convert:**
   ```python
   import tensorflow as tf
   
   model = tf.keras.models.load_model('disaster.h5')
   converter = tf.lite.TFLiteConverter.from_keras_model(model)
   converter.optimizations = [tf.lite.Optimize.DEFAULT]
   tflite_model = converter.convert()
   
   with open('assets/disaster.tflite', 'wb') as f:
       f.write(tflite_model)
   ```

4. **Place the converted `disaster.tflite` file in this `assets/` folder**

5. **Then build the APK:**
   ```bash
   flutter build apk --release
   ```

### Model Information:
- **Classes:** cyclone, earthquake, wildfire, flood
- **Input:** 224x224 RGB image
- **Output:** 4 probabilities (one per class)


