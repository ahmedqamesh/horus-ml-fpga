"""
Download the MNIST handwritten-digit dataset and store it locally.

The dataset is cached by Keras in ~/.keras/datasets.  This script copies it
into the repository so the rest of the flow does not depend on the network.
"""

from pathlib import Path

import numpy as np
from keras.datasets import mnist

SCRIPT_DIR = Path(__file__).resolve().parent
OUT_DIR = SCRIPT_DIR / "dataset" / "mnist"
OUT_FILE = OUT_DIR / "mnist.npz"


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)

    print("Loading MNIST (downloading on first use)...")
    (x_train, y_train), (x_test, y_test) = mnist.load_data()

    np.savez_compressed(
        OUT_FILE,
        x_train=x_train,
        y_train=y_train,
        x_test=x_test,
        y_test=y_test,
    )

    print(f"Saved {OUT_FILE}")
    print(f"  train: {x_train.shape}, labels {y_train.shape}")
    print(f"  test : {x_test.shape}, labels {y_test.shape}")


if __name__ == "__main__":
    main()
