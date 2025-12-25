import tensorflow as tf
import os

SAVED_MODEL_DIR = 'food101_savedmodel'
TFLITE_FILE = 'food101.tflite'
TFLITE_INT8_FILE = 'food101_int8.tflite'

def convert_to_tflite():
    if not os.path.exists(SAVED_MODEL_DIR):
        print(f"Error: {SAVED_MODEL_DIR} does not exist. Run training script first.")
        return

    print(f"Loading SavedModel from {SAVED_MODEL_DIR}...")
    converter = tf.lite.TFLiteConverter.from_saved_model(SAVED_MODEL_DIR)
    
    # Optimization: Default (Float32 / weights quantization)
    # We use optimize for size/latency balance
    converter.optimizations = [tf.lite.Optimize.DEFAULT]
    
    print("Converting to TFLite (Float32 with optimized weights)...")
    tflite_model = converter.convert()

    with open(TFLITE_FILE, 'wb') as f:
        f.write(tflite_model)
    
    size_mb = os.path.getsize(TFLITE_FILE) / (1024 * 1024)
    print(f"Success! Model saved to {TFLITE_FILE}")
    print(f"Model Size: {size_mb:.2f} MB")

    # Optional: Full Integer Quantization (requires representative dataset)
    # Skipping fully int8 for now as it requires a representative dataset generator
    # which strictly needs access to the training images again. 
    # The default optimization above quantizes weights to int8 but keeps ops in float (hybrid),
    # which reduces size significantly (4x) while keeping accuracy.

if __name__ == '__main__':
    convert_to_tflite()
