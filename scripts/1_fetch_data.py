import numpy as np
import pandas as pd
from sklearn.datasets import fetch_openml

print("Downloading the CERN LHC Jet Tagging dataset...")
data = fetch_openml('hls4ml_lhc_jets_hlf', parser='auto') 

X = data['data']    # The 16 physical features
y = data['target']  # The 5 class labels

print(f"Successfully loaded {X.shape[0]} samples!")

# --- NEW: Save the data locally to disk ---
print("Saving samples to local directory...")

# Convert to standard numpy arrays
X_numpy = X.to_numpy() if isinstance(X, pd.DataFrame) else np.array(X)
y_numpy = np.array(y)

# Save as binary numpy files (highly compressed and fast to load)
np.save('dataset/X_jets.npy', X_numpy)
np.save('dataset/y_jets.npy', y_numpy)

print("Done! Check your folder now using 'ls'.")
