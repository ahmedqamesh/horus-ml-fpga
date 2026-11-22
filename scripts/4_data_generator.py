from pathlib import Path

import numpy as np

# Set random seed for reproducibility
np.random.seed(42)

num_samples = 1000
num_features = 16
output_dir = Path(__file__).resolve().parent / "dataset"

print("Generating synthetic X_jets dataset...")

# Generate realistic random numbers matching physics scaling range [-3.0, 3.0]
X_jets = np.random.normal(loc=0.0, scale=1.0,
                          size=(num_samples, num_features)).astype(np.float32)

# LabelEncoder sorts the labels, so use the same order here.
jet_classes = np.array(['g', 'q', 't', 'w', 'z'])
y_jets = np.random.choice(jet_classes, size=(num_samples,))

# Save to the same directory used by 1_fetch_data.py and 2_train_model.py.
output_dir.mkdir(parents=True, exist_ok=True)
np.save(output_dir / 'X_jets.npy', X_jets)
np.save(output_dir / 'y_jets.npy', y_jets)

print("Saved successfully!")
print("X_jets shape:", X_jets.shape)
print("y_jets shape:", y_jets.shape)
print("Sample row 0:", X_jets[0])
