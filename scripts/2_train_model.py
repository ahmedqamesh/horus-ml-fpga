"""
This script performs quantization-aware training (QAT) for jet classification using the 
HGQ2 framework, optimizing the model's bit-width constraints for efficient FPGA deployment.
It preprocesses physics datasets, applies hardware-specific quantization scopes to layers, 
tracks resource efficiency via EBOPs, and saves the final model ready for HLS synthesis.
"""

import os
# Force Keras to use the Google TensorFlow library to train the neural network.
os.environ['KERAS_BACKEND'] = 'tensorflow'

import numpy as np
import keras
from sklearn.model_selection import train_test_split
from sklearn.preprocessing import LabelEncoder

# Import HGQ2 configurations, layers, and tracking utilities
from hgq.layers import QDense
from hgq.config import QuantizerConfigScope, LayerConfigScope
from hgq.utils.sugar import FreeEBOPs

print("Step 1: Loading raw data files...")
X = np.load('dataset/X_jets.npy', allow_pickle=True)
y = np.load('dataset/y_jets.npy', allow_pickle=True)

print("Step 2: Preprocessing labels...")
# Convert text labels ('g', 'q', w, z, t.) to integers (0 to 4)
label_encoder = LabelEncoder()
y_integers = label_encoder.fit_transform(y)
# One-hot encode them for Categorical Crossentropy loss
y_onehot = keras.utils.to_categorical(y_integers, num_classes=5)

# Split into 80% training and 20% testing
X_train, X_test, y_train, y_test = train_test_split(
    X, y_onehot, test_size=0.2, random_state=42
)

print(f"Data prepared! Training samples: {X_train.shape[0]}, Test samples: {X_test.shape[0]}")

print("Step 3: Constructing HGQ2 Quantized Model...")
# beta regularizes bit-widths. 
# Higher beta = fewer bits used (saves FPGA space), lower beta = higher accuracy.
beta_value = 5e-6 

# We open the HGQ2 scopes to define our hardware optimization goals
with (
    # Weights default to symmetric saturation, starting at 6 bits total, 2 integer bits
    QuantizerConfigScope(place='weight', overflow_mode='SAT_SYM', b0=6, i0=2),
    # Activations/Datalanes default to wrap around mode
    QuantizerConfigScope(place='datalane', overflow_mode='WRAP', i0=4, f0=4),
    # Enable Effective Bit Operations tracking with our penalty coefficient beta
    LayerConfigScope(enable_ebops=True, beta=beta_value)
    # - there is no LayerConfigScope for bias
):
    model = keras.Sequential([
        keras.layers.Input(shape=(16,)), # The 16 physical jet features
        QDense(64, activation='relu'),
        QDense(32, activation='relu'),
        QDense(32, activation='relu'),
        QDense(5) # 5 outputs. NO Softmax (handled via from_logits=True)
    ])

# Compile using standard crossentropy, bypassing hardware-expensive activations
model.compile(
    optimizer=keras.optimizers.Adam(learning_rate=0.01),
    loss=keras.losses.CategoricalCrossentropy(from_logits=True),
    metrics=['accuracy']
)

print("Step 4: Beginning Quantization-Aware Training...")
# FreeEBOPs is a special callback that displays your estimated FPGA logic footprint on the fly
callbacks = [FreeEBOPs()]

model.fit(
    X_train, 
    y_train, 
    epochs=10,         # Run 10 epochs for a fast test. Bump to 50+ for production accuracy.
    batch_size=1024,   # HGQ2 performs best with large batch sizes
    validation_split=0.1,
    callbacks=callbacks
)

# Evaluate performance on hidden test data
loss, acc = model.evaluate(X_test, y_test, verbose=0)
print(f"\n--- Final Test Evaluation ---")
print(f"Test Accuracy: {acc*100:.2f}%")

print("Step 5: Saving the trained HGQ2 Keras model...")
model.save("models/hgq_jet_model.keras")
print("Saved successfully as 'hgq_jet_model.keras'!")
