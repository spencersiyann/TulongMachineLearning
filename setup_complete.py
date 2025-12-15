"""
Complete Setup Script for Disaster Model Integration
This script handles everything: conversion, validation, and setup
"""

import os
import sys
import subprocess

def check_tensorflow():
    """Check if TensorFlow is installed"""
    try:
        import tensorflow as tf
        print(f"✅ TensorFlow {tf.__version__} is installed")
        return True
    except ImportError:
        print("❌ TensorFlow is not installed")
        return False

def install_tensorflow():
    """Install TensorFlow"""
    print("\n📦 Installing TensorFlow...")
    try:
        subprocess.check_call([sys.executable, "-m", "pip", "install", "tensorflow"])
        print("✅ TensorFlow installed successfully!")
        return True
    except subprocess.CalledProcessError:
        print("❌ Failed to install TensorFlow")
        return False

def convert_model():
    """Convert H5 to TFLite"""
    print("\n" + "="*60)
    print("CONVERTING MODEL: disaster.h5 → disaster.tflite")
    print("="*60 + "\n")
    
    h5_path = "disaster.h5"
    assets_dir = "assets"
    tflite_path = os.path.join(assets_dir, "disaster.tflite")
    
    # Check H5 file
    if not os.path.exists(h5_path):
        print(f"❌ ERROR: {h5_path} not found!")
        print(f"   Current directory: {os.getcwd()}")
        return False
    
    print(f"✅ Found: {h5_path} ({os.path.getsize(h5_path) / (1024*1024):.2f} MB)")
    
    # Create assets directory
    os.makedirs(assets_dir, exist_ok=True)
    
    # Load and convert
    try:
        import tensorflow as tf
        
        print("\n📦 Loading model...")
        model = tf.keras.models.load_model(h5_path)
        print(f"✅ Model loaded!")
        print(f"   Input: {model.input_shape}")
        print(f"   Output: {model.output_shape}")
        
        print("\n🔄 Converting to TFLite...")
        converter = tf.lite.TFLiteConverter.from_keras_model(model)
        converter.optimizations = [tf.lite.Optimize.DEFAULT]
        tflite_model = converter.convert()
        
        print("\n💾 Saving model...")
        with open(tflite_path, 'wb') as f:
            f.write(tflite_model)
        
        size_mb = os.path.getsize(tflite_path) / (1024 * 1024)
        print(f"✅ Conversion complete!")
        print(f"   Saved to: {tflite_path}")
        print(f"   Size: {size_mb:.2f} MB")
        
        return True
        
    except Exception as e:
        print(f"❌ Conversion failed: {e}")
        import traceback
        traceback.print_exc()
        return False

def verify_setup():
    """Verify everything is set up correctly"""
    print("\n" + "="*60)
    print("VERIFYING SETUP")
    print("="*60 + "\n")
    
    checks = []
    
    # Check TFLite model
    tflite_path = "assets/disaster.tflite"
    if os.path.exists(tflite_path):
        size = os.path.getsize(tflite_path)
        if size > 1000:  # At least 1KB (not placeholder)
            print(f"✅ TFLite model exists: {tflite_path} ({size/(1024*1024):.2f} MB)")
            checks.append(True)
        else:
            print(f"⚠️  TFLite model is too small (might be placeholder)")
            checks.append(False)
    else:
        print(f"❌ TFLite model not found: {tflite_path}")
        checks.append(False)
    
    # Check pubspec.yaml
    if os.path.exists("pubspec.yaml"):
        with open("pubspec.yaml", "r") as f:
            content = f.read()
            if "assets/" in content or "disaster.tflite" in content:
                print("✅ pubspec.yaml configured for assets")
                checks.append(True)
            else:
                print("⚠️  pubspec.yaml might need asset configuration")
                checks.append(False)
    
    # Check TFLite service
    if os.path.exists("lib/tflite_service.dart"):
        print("✅ TFLite service exists")
        checks.append(True)
    else:
        print("❌ TFLite service not found")
        checks.append(False)
    
    print()
    if all(checks):
        print("✅ All checks passed! Setup is complete.")
        return True
    else:
        print("⚠️  Some checks failed. Please review above.")
        return False

def main():
    """Main setup function"""
    print("="*60)
    print("DISASTER MODEL SETUP - COMPLETE AUTOMATION")
    print("="*60)
    print()
    
    # Step 1: Check/Install TensorFlow
    if not check_tensorflow():
        print("\nTensorFlow is required for model conversion.")
        response = input("Install TensorFlow now? (y/n): ").lower()
        if response == 'y':
            if not install_tensorflow():
                print("\n❌ Setup failed: Could not install TensorFlow")
                return
        else:
            print("\n⚠️  Please install TensorFlow manually:")
            print("   pip install tensorflow")
            return
    
    # Step 2: Convert model
    if not convert_model():
        print("\n❌ Setup failed: Model conversion unsuccessful")
        return
    
    # Step 3: Verify
    if verify_setup():
        print("\n" + "="*60)
        print("✅ SETUP COMPLETE!")
        print("="*60)
        print("\nNext steps:")
        print("  1. Build APK: flutter build apk --release")
        print("  2. Install on device and test")
        print("  3. Model is ready for on-device inference!")
        print()
    else:
        print("\n⚠️  Setup completed with warnings. Please review above.")

if __name__ == "__main__":
    try:
        main()
    except KeyboardInterrupt:
        print("\n\n❌ Setup cancelled by user")
        sys.exit(1)
    except Exception as e:
        print(f"\n\n❌ Unexpected error: {e}")
        import traceback
        traceback.print_exc()
        sys.exit(1)


