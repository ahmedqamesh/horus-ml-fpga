"""
Train the plain Keras jet-tagging network used by the neuron-by-neuron RTL
example.

The topology matches the part-one HGQ2 model:

    16 -> 64 -> 32 -> 32 -> 5

but the network is trained in floating point here.  The export script applies
a uniform Q7.9 post-training quantisation, just like the MNIST RTL example.

The LHC jet features span several orders of magnitude.  Features 14 and 15
can exceed the Q7.9 range (+/-64), so this script computes a fixed per-feature
power-of-two right shift from the training set and trains on the scaled
features.  The shift is a single bit-select in hardware and the same shift is
reused by the export script and the testbench.

Command-line example:
    python3 scripts/10_train_jet_fcnn.py

Parameters (defaults in parentheses):
    --epochs N          training epochs (20)
    --batch-size N      minibatch size (1024)
    --hidden-1 N        first hidden width (64)
    --hidden-2 N        second hidden width (32)
    --hidden-3 N        third hidden width (32)
    --test-fraction F   held-out test fraction (0.2)
    --max-scaled X      safety scale used to choose input shifts (56.0)
    --seed N            random seed (42)

Input: scripts/dataset/X_jets.npy and scripts/dataset/y_jets.npy
Output: scripts/models/jet_fcnn.keras and jet_fcnn_export.json
"""

import argparse
import json
import os
from pathlib import Path

os.environ.setdefault("KERAS_BACKEND", "tensorflow")

import keras
import numpy as np

SCRIPT_DIR = Path(__file__).resolve().parent
X_FILE = SCRIPT_DIR / "dataset" / "X_jets.npy"
Y_FILE = SCRIPT_DIR / "dataset" / "y_jets.npy"
MODEL_DIR = SCRIPT_DIR / "models"
MODEL_FILE = MODEL_DIR / "jet_fcnn.keras"
METRICS_FILE = MODEL_DIR / "jet_fcnn_metrics.json"


def load_dataset():
    if not X_FILE.exists() or not Y_FILE.exists():
        raise SystemExit(
            f"{X_FILE} or {Y_FILE} not found. Run: python scripts/1_fetch_data.py"
        )
    x = np.load(X_FILE, allow_pickle=True).astype(np.float32)
    y_raw = np.load(Y_FILE, allow_pickle=True)
    classes = np.array(sorted(np.unique(y_raw)))
    y = np.searchsorted(classes, y_raw).astype(np.int64)
    return x, y, classes


def split_indices(count: int, test_fraction: float, seed: int):
    rng = np.random.default_rng(seed)
    order = rng.permutation(count)
    n_test = int(round(test_fraction * count))
    return order[n_test:], order[:n_test]


def input_shifts(x_train: np.ndarray, max_scaled: float) -> np.ndarray:
    max_abs = np.max(np.abs(x_train), axis=0)
    ratios = np.maximum(max_abs, 1e-12) / max_scaled
    return np.maximum(0, np.ceil(np.log2(ratios))).astype(int)


def build_model(hidden_1: int, hidden_2: int, hidden_3: int) -> keras.Model:
    return keras.Sequential(
        [
            keras.layers.Input(shape=(16,), name="features"),
            keras.layers.Dense(hidden_1, activation="relu", name="hidden_1"),
            keras.layers.Dense(hidden_2, activation="relu", name="hidden_2"),
            keras.layers.Dense(hidden_3, activation="relu", name="hidden_3"),
            keras.layers.Dense(5, name="logits"),
        ],
        name="jet_fcnn",
    )


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--epochs", type=int, default=20)
    parser.add_argument("--batch-size", type=int, default=1024)
    parser.add_argument("--hidden-1", type=int, default=64)
    parser.add_argument("--hidden-2", type=int, default=32)
    parser.add_argument("--hidden-3", type=int, default=32)
    parser.add_argument("--test-fraction", type=float, default=0.2)
    parser.add_argument("--max-scaled", type=float, default=56.0)
    parser.add_argument("--seed", type=int, default=42)
    args = parser.parse_args()

    keras.utils.set_random_seed(args.seed)

    x, y, classes = load_dataset()
    train_idx, test_idx = split_indices(len(x), args.test_fraction, args.seed)
    x_train, x_test = x[train_idx], x[test_idx]
    y_train, y_test = y[train_idx], y[test_idx]

    shifts = input_shifts(x_train, args.max_scaled)
    scale = 1.0 / (1 << shifts)
    x_train = x_train * scale
    x_test = x_test * scale

    print(f"Classes            : {classes.tolist()}")
    print(f"Training samples   : {len(x_train)}")
    print(f"Test samples       : {len(x_test)}")
    print(f"Input shifts       : {shifts.tolist()}")
    print(f"Scaled train maxima: {np.max(np.abs(x_train), axis=0).round(3).tolist()}")

    model = build_model(args.hidden_1, args.hidden_2, args.hidden_3)
    model.summary()

    model.compile(
        optimizer=keras.optimizers.Adam(learning_rate=1e-3),
        loss=keras.losses.SparseCategoricalCrossentropy(from_logits=True),
        metrics=[keras.metrics.SparseCategoricalAccuracy(name="accuracy")],
    )

    print("Training...")
    history = model.fit(
        x_train,
        y_train,
        batch_size=args.batch_size,
        epochs=args.epochs,
        validation_split=0.1,
        verbose=2,
    )

    loss, accuracy = model.evaluate(x_test, y_test, verbose=0)
    print(f"Float test accuracy: {accuracy:.4f} (loss {loss:.4f})")

    MODEL_DIR.mkdir(parents=True, exist_ok=True)
    model.save(MODEL_FILE)

    metrics = {
        "topology": [16, args.hidden_1, args.hidden_2, args.hidden_3, 5],
        "classes": [str(value) for value in classes],
        "input_shifts": [int(value) for value in shifts],
        "test_fraction": args.test_fraction,
        "split_seed": args.seed,
        "epochs": args.epochs,
        "batch_size": args.batch_size,
        "float_test_loss": float(loss),
        "float_test_accuracy": float(accuracy),
        "history": {key: [float(v) for v in values] for key, values in history.history.items()},
    }
    METRICS_FILE.write_text(json.dumps(metrics, indent=2))

    print(f"Saved model  : {MODEL_FILE}")
    print(f"Saved metrics: {METRICS_FILE}")


if __name__ == "__main__":
    main()
