import numpy as np
import tensorflow as tf
from PIL import Image
import sys
import os

MODEL_PATH = 'food101.tflite'
LABELS_PATH = 'food101_labels.txt'

def load_labels(path):
    with open(path, 'r') as f:
        return [line.strip() for line in f.readlines()]

def main():
    if len(sys.argv) < 2:
        print("Usage: python test_tflite.py <image_path>")
        return

    image_path = sys.argv[1]
    if not os.path.exists(image_path):
        print(f"Image not found: {image_path}")
        return

    if not os.path.exists(MODEL_PATH):
        print(f"Model not found: {MODEL_PATH}")
        return

    # Load Interpreter
    interpreter = tf.lite.Interpreter(model_path=MODEL_PATH)
    interpreter.allocate_tensors()

    input_details = interpreter.get_input_details()
    output_details = interpreter.get_output_details()

    print(f"Input Shape: {input_details[0]['shape']}")
    print(f"Input Type: {input_details[0]['dtype']}")
    print(f"Output Shape: {output_details[0]['shape']}")
    
    input_shape = input_details[0]['shape']
    height = input_shape[1]
    width = input_shape[2]

    # Load and preprocess image
    img = Image.open(image_path).convert('RGB')
    img = img.resize((width, height))
    input_data = np.array(img, dtype=np.float32)

    # EfficientNetV2B0 preprocessing inside the model might differ?
    # Wait, in training we used include_preprocessing=True which expects [0, 255].
    # HOWEVER, TFLite export behavior depends on how the model was saved.
    # If the SavedModel includes the preprocessing layers, we pass [0, 255].
    # If not, we might need to normalize.
    # EfficientNetV2B0 'include_preprocessing=True' puts a Rescaling layer (1/255) inside.
    # So we should pass Raw pixels [0, 255].
    # But usually TFLite conversion strips some Keras layers or bakes them in.
    # We will assume [0, 255] is expected if the preprocessing layer was saved.
    # Let's keep it as [0, 255] float32.

    input_data = np.expand_dims(input_data, axis=0) # Add batch dimension

    interpreter.set_tensor(input_details[0]['index'], input_data)
    interpreter.invoke()

    output_data = interpreter.get_tensor(output_details[0]['index'])
    
    # Process results
    predictions = np.squeeze(output_data)
    top_k_indices = predictions.argsort()[-5:][::-1]
    
    labels = load_labels(LABELS_PATH)

    print("\nTop 5 Predictions:")
    for i in top_k_indices:
        print(f"{labels[i]}: {predictions[i]*100:.2f}%")

if __name__ == '__main__':
    main()
