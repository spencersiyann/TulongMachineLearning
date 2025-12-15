"""
Simple Python script to convert disaster.h5 (Keras/TensorFlow) to disaster.tflite
This converts your trained model for use in Flutter Android app
"""

import os
import sys

def convert_h5_to_tflite():
    """
    Convert disaster.h5 model to TensorFlow Lite format
    """
    print("=" * 60)
    print("Disaster Model Converter: H5 → TFLite")
    print("=" * 60)
    print()
    
    # Check if TensorFlow is installed
    try:
        import tensorflow as tf
        print(f"✅ TensorFlow version: {tf.__version__}")
    except ImportError:
        print("❌ ERROR: TensorFlow is not installed!")
        print()
        print("Please install TensorFlow:")
        print("  pip install tensorflow")
        print()
        sys.exit(1)
    
    # Input and output paths
    h5_path = "disaster.h5"
    assets_dir = "assets"
    tflite_path = os.path.join(assets_dir, "disaster.tflite")
    
    # Check if H5 file exists
    if not os.path.exists(h5_path):
        print(f"❌ ERROR: {h5_path} not found!")
        print()
        print(f"Please make sure {h5_path} is in the current directory:")
        print(f"  Current directory: {os.getcwd()}")
        print()
        sys.exit(1)
    
    print(f"✅ Found model file: {h5_path}")
    print(f"   File size: {os.path.getsize(h5_path) / (1024 * 1024):.2f} MB")
    print()
    
    # Create assets directory if it doesn't exist
    if not os.path.exists(assets_dir):
        os.makedirs(assets_dir)
        print(f"✅ Created directory: {assets_dir}/")
    else:
        print(f"✅ Assets directory exists: {assets_dir}/")
    print()
    
    # Load the Keras model
    print("📦 Loading Keras model...")
    try:
        model = tf.keras.models.load_model(h5_path)
        print("✅ Model loaded successfully!")
        print()
        
        # Display model information
        print("Model Information:")
        print(f"  Input shape: {model.input_shape}")
        print(f"  Output shape: {model.output_shape}")
        print(f"  Number of layers: {len(model.layers)}")
        print()
        
        # Check output classes and order
        if len(model.output_shape) > 1:
            num_classes = model.output_shape[1]
            print(f"  Number of classes: {num_classes}")
            if num_classes == 4:
                print("  ✅ Expected 4 classes")
                print("  Class order (from training): Cyclone, Earthquake, Flood, Wildfire")
                print("  Flutter mapping: cyclone, earthquake, flood, wildfire")
            else:
                print(f"  ⚠️  Warning: Expected 4 classes, but model has {num_classes}")
        
        # Validate input shape (should be 64x64x3 from training)
        input_shape = model.input_shape
        if len(input_shape) == 4:  # (batch, height, width, channels)
            height, width, channels = input_shape[1], input_shape[2], input_shape[3]
            print()
            print("Input Shape Validation:")
            print(f"  Height: {height}")
            print(f"  Width: {width}")
            print(f"  Channels: {channels}")
            if height == 64 and width == 64 and channels == 3:
                print("  ✅ Matches training: 64x64x3 RGB")
            else:
                print(f"  ⚠️  Expected 64x64x3, got {height}x{width}x{channels}")
        print()
        
    except Exception as e:
        print(f"❌ ERROR: Failed to load model: {e}")
        print()
        print("Possible issues:")
        print("  - Model file is corrupted")
        print("  - Model was saved with incompatible TensorFlow version")
        print("  - Missing dependencies")
        sys.exit(1)
    
    # Convert to TensorFlow Lite
    print("🔄 Converting to TensorFlow Lite...")
    try:
        converter = tf.lite.TFLiteConverter.from_keras_model(model)
        
        # Optimize for size and speed (but ensure compatibility)
        converter.optimizations = [tf.lite.Optimize.DEFAULT]
        
        # Set target spec for better compatibility
        converter.target_spec.supported_ops = [
            tf.lite.OpsSet.TFLITE_BUILTINS,  # Enable TensorFlow Lite ops
            tf.lite.OpsSet.SELECT_TF_OPS,    # Enable TensorFlow ops if needed
        ]
        
        # Allow custom ops if needed
        converter._experimental_lower_tensor_list_ops = False
        
        # Convert
        tflite_model = converter.convert()
        print("✅ Conversion successful!")
        print()
        
        # Validate the converted model
        print("🔍 Validating converted model...")
        interpreter = tf.lite.Interpreter(model_content=tflite_model)
        interpreter.allocate_tensors()
        
        input_details = interpreter.get_input_details()
        output_details = interpreter.get_output_details()
        
        print("✅ Model validation passed!")
        print(f"   Input details: {input_details[0]}")
        print(f"   Output details: {output_details[0]}")
        print()
        
    except Exception as e:
        print(f"❌ ERROR: Failed to convert model: {e}")
        print()
        print("Possible issues:")
        print("  - Model uses unsupported operations")
        print("  - TensorFlow Lite version incompatibility")
        sys.exit(1)
    
    # Save the TFLite model
    print(f"💾 Saving TFLite model to: {tflite_path}")
    try:
        with open(tflite_path, 'wb') as f:
            f.write(tflite_model)
        
        file_size = os.path.getsize(tflite_path) / (1024 * 1024)
        print(f"✅ Model saved successfully!")
        print(f"   File size: {file_size:.2f} MB")
        print()
        
    except Exception as e:
        print(f"❌ ERROR: Failed to save model: {e}")
        sys.exit(1)
    
    # Success message
    print("=" * 60)
    print("✅ CONVERSION COMPLETE!")
    print("=" * 60)
    print()
    print(f"TFLite model saved to: {tflite_path}")
    print()
    print("Next steps:")
    print("  1. The model is ready to use in your Flutter app")
    print("  2. Build the APK: flutter build apk --release")
    print("  3. The app will use this model for on-device inference")
    print()
    print("Model classes:")
    print("  - cyclone")
    print("  - earthquake")
    print("  - wildfire")
    print("  - flood")
    print()

if __name__ == "__main__":
    try:
        convert_h5_to_tflite()
    except KeyboardInterrupt:
        print()
        print("❌ Conversion cancelled by user")
        sys.exit(1)
    except Exception as e:
        print()
        print(f"❌ Unexpected error: {e}")
        import traceback
        traceback.print_exc()
        sys.exit(1)
