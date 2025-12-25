import os
import datetime
import tensorflow as tf
import tensorflow_datasets as tfds
from tensorflow.keras import layers, models, optimizers, callbacks

# --- CONFIGURATION FOR GTX 1650 SUPER (4GB VRAM) ---
BATCH_SIZE = 8   # Low batch size for 4GB VRAM. Try 16 if it runs stable!
IMG_SIZE = (224, 224)
EPOCHS_HEAD = 5
EPOCHS_FINE_TUNE = 15
LEARNING_RATE_HEAD = 1e-3
LEARNING_RATE_FINE_TUNE = 1e-5
LABEL_SMOOTHING = 0.1
DROPOUT_RATE = 0.3
MODEL_SAVE_PATH = 'food101_savedmodel'
LABELS_PATH = 'food101_labels.txt'

def print_startup_info():
    print("="*50)
    print("  FOOD-101 HIGH ACCURACY TRAINER")
    print("  Optimized for GTX 1650 Super (4GB VRAM)")
    print("="*50)
    
    gpus = tf.config.list_physical_devices('GPU')
    if gpus:
        try:
            for gpu in gpus:
                tf.config.experimental.set_memory_growth(gpu, True)
            print(f"✅ GPU Detected: {len(gpus)} found")
            print(f"   Device: {gpus[0]}")
            print("   VRAM Hint: 4GB is tight for Modern CNNs.")
            print(f"   -> Using Batch Size: {BATCH_SIZE}")
            print("   -> Tip: If you get OOM (Out of Memory), close other apps.")
            print("   -> Tip: If it runs easily, change BATCH_SIZE to 16 in the script for speed.")
        except RuntimeError as e:
            print(e)
    else:
        print("⚠️  NO GPU DETECTED! Training will be extremely slow (24h+).")
        
    print("\n⏰ Estimated Training Time (GTX 1650 Super):")
    print("   Stage 1 (Head): ~15-20 mins")
    print("   Stage 2 (Fine): ~45-60 mins")
    print("   Total: ~1 to 1.5 Hours")
    print("="*50)

def preprocess_data(image, label):
    image = tf.image.resize(image, IMG_SIZE)
    return image, label

def augment_data(image, label):
    image = tf.image.resize(image, IMG_SIZE)
    image = tf.image.random_flip_left_right(image)
    image = tf.image.random_brightness(image, max_delta=0.1)
    image = tf.image.random_contrast(image, lower=0.9, upper=1.1)
    # image = tf.image.random_rotation(image, factor=0.05) # Optional: adds cost
    return image, label

def main():
    print_startup_info()

    print("\n[1/5] Loading Food-101 Dataset (this may take a while first time)...")
    try:
        (ds_train, ds_test), ds_info = tfds.load(
            'food101',
            split=['train', 'validation'],
            as_supervised=True,
            with_info=True,
            shuffle_files=True
        )
    except Exception as e:
        print(f"\n❌ Error loading TFDS: {e}")
        print("Run 'pip install tensorflow-datasets' and check internet connection.")
        return

    num_classes = ds_info.features['label'].num_classes
    class_names = ds_info.features['label'].names
    print(f"✅ Dataset Loaded: {num_classes} classes")

    # Save labels
    print(f"[2/5] Saving labels to {LABELS_PATH}...")
    with open(LABELS_PATH, 'w') as f:
        for name in class_names:
            f.write(name + '\n')

    # Data Pipelines
    print("[3/5] Building Data Pipelines...")
    train_ds = ds_train.map(augment_data, num_parallel_calls=tf.data.AUTOTUNE)
    train_ds = train_ds.shuffle(1000).batch(BATCH_SIZE).prefetch(tf.data.AUTOTUNE)

    val_ds = ds_test.map(preprocess_data, num_parallel_calls=tf.data.AUTOTUNE)
    val_ds = val_ds.batch(BATCH_SIZE).prefetch(tf.data.AUTOTUNE)

    # Model Building
    print(f"[4/5] Building EfficientNetV2B0 Model (Dropout={DROPOUT_RATE})...")
    # EfficientNetV2B0 expects [0, 255] if include_preprocessing=True
    base_model = tf.keras.applications.EfficientNetV2B0(
        include_top=False,
        weights='imagenet',
        input_shape=(224, 224, 3),
        include_preprocessing=True
    )

    base_model.trainable = False # Start frozen

    inputs = tf.keras.Input(shape=(224, 224, 3))
    x = base_model(inputs, training=False)
    x = layers.GlobalAveragePooling2D()(x)
    x = layers.Dropout(DROPOUT_RATE)(x)
    outputs = layers.Dense(num_classes)(x) 
    # output is logits, simpler for label smoothing in loss function usually, 
    # OR we use softmax + Loss(from_logits=False).
    # Requested Label Smoothing: easiest via Loss function + Softmax layer.
    outputs = layers.Activation('softmax')(outputs)

    model = tf.keras.Model(inputs, outputs)

    # Callbacks
    checkpoint_cb = callbacks.ModelCheckpoint(
        MODEL_SAVE_PATH, save_best_only=True, monitor='val_accuracy', mode='max', verbose=1
    )
    early_stopping_cb = callbacks.EarlyStopping(
        patience=4, restore_best_weights=True, monitor='val_accuracy', verbose=1
    )
    reduce_lr_cb = callbacks.ReduceLROnPlateau(
        factor=0.3, patience=2, monitor='val_loss', verbose=1
    )

    # --- STAGE 1: Train Head ---
    print("\n" + "="*30)
    print(f"🚀 STAGE 1: Training Head ({EPOCHS_HEAD} Epochs)")
    print("="*30)
    
    model.compile(
        optimizer=optimizers.Adam(learning_rate=LEARNING_RATE_HEAD),
        loss=tf.keras.losses.SparseCategoricalCrossentropy(label_smoothing=LABEL_SMOOTHING),
        metrics=['accuracy']
    )

    history_stage1 = model.fit(
        train_ds,
        validation_data=val_ds,
        epochs=EPOCHS_HEAD,
        callbacks=[checkpoint_cb]
    )

    # --- STAGE 2: Fine Tuning ---
    print("\n" + "="*30)
    print(f"🚀 STAGE 2: Fine Tuning Top 30 Layers ({EPOCHS_FINE_TUNE} Epochs)")
    print("="*30)

    base_model.trainable = True
    # Freeze all except last 30 layers
    for layer in base_model.layers[:-30]:
        layer.trainable = False

    print(f"   Base Model Layers: {len(base_model.layers)}")
    print(f"   Trainable Layers: {len(model.trainable_variables)}")

    model.compile(
        optimizer=optimizers.Adam(learning_rate=LEARNING_RATE_FINE_TUNE),
        loss=tf.keras.losses.SparseCategoricalCrossentropy(label_smoothing=LABEL_SMOOTHING),
        metrics=['accuracy']
    )

    history_stage2 = model.fit(
        train_ds,
        validation_data=val_ds,
        epochs=EPOCHS_FINE_TUNE,
        callbacks=[checkpoint_cb, early_stopping_cb, reduce_lr_cb]
    )

    print("\n" + "="*50)
    print(f"✅ Training Complete. Best model saved to: {MODEL_SAVE_PATH}")
    print("="*50)

if __name__ == '__main__':
    main()
