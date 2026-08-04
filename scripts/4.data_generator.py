import numpy as np

# Set random seed for reproducibility
np.random.seed(42)

num_samples = 1000
num_features = 16

print("Generating synthetic X_jets dataset...")

# Generate realistic random numbers matching physics scaling range [-3.0, 3.0]
X_jets = np.random.normal(loc=0.0, scale=1.0, size=(num_samples, num_features)).astype(np.float32)

# Generate corresponding particle labels ('g', 'q', 'w', 'z', 't')
jet_classes = np.array(['g', 'q', 'w', 'z', 't'])
y_jets = np.random.choice(jet_classes, size=(num_samples,))

# Save to disk as .npy files
np.save('X_jets.npy', X_jets)
np.save('y_jets.npy', y_jets)

print("Saved successfully!")
print("X_jets shape:", X_jets.shape)
print("y_jets shape:", y_jets.shape)
print("Sample row 0:", X_jets[0])