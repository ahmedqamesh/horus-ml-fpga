"""
Train the fully connected network used by the RTL accelerator.

Default topology (chosen to fit a small Zynq-7010 / Artix-7 device):

    784 -> 16 -> 16 -> 10

The hidden layers use ReLU.  The output layer is linear (logits) so that the
hardware only has to produce ten signed scores; the class is the argmax.

The weights are trained in floating point.  Fixed-point quantisation is done
by 8_export_fcnn_rtl.py, which also reports the accuracy loss caused by the
Q7.9 representation used in hardware by default.

Command-line example:
    python3 scripts/7_train_mnist_fcnn.py --epochs 20

Parameters (defaults in parentheses):
    --epochs N       training epochs (20)
    --batch-size N   minibatch size (128)
    --hidden-1 N     first hidden width (16)
    --hidden-2 N     second hidden width (16)
    --seed N         random seed (42)

Input: scripts/dataset/mnist/mnist.npz
Output: scripts/models/fcnn_mnist.keras and fcnn_mnist_metrics.json
"""

import argparse
import json
import os
from pathlib import Path

os.environ.setdefault("KERAS_BACKEND", "tensorflow")

import keras
import numpy as np

SCRIPT_DIR = Path(__file__).resolve().parent
DATA_FILE = SCRIPT_DIR / "dataset" / "mnist" / "mnist.npz"
MODEL_DIR = SCRIPT_DIR / "models"
MODEL_FILE = MODEL_DIR / "fcnn_mnist.keras"
METRICS_FILE = MODEL_DIR / "fcnn_mnist_metrics.json"


def build_model(hidden_1: int, hidden_2: int) -> keras.Model:
    return keras.Sequential(
        [
            keras.layers.Input(shape=(28 * 28,), name="pixels"),
            keras.layers.Dense(hidden_1, activation="relu", name="hidden_1"),
            keras.layers.Dense(hidden_2, activation="relu", name="hidden_2"),
            keras.layers.Dense(10, name="logits"),
        ],
        name="fcnn_mnist",
    )


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--epochs", type=int, default=20)
    parser.add_argument("--batch-size", type=int, default=128)
    parser.add_argument("--hidden-1", type=int, default=16)
    parser.add_argument("--hidden-2", type=int, default=16)
    parser.add_argument("--seed", type=int, default=42)
    args = parser.parse_args()

    if not DATA_FILE.exists():
        raise SystemExit(
            f"{DATA_FILE} not found. Run: python scripts/6_fetch_mnist.py"
        )

    keras.utils.set_random_seed(args.seed)

    print(f"Loading {DATA_FILE}")
    data = np.load(DATA_FILE)
    x_train = data["x_train"].astype(np.float32).reshape(-1, 28 * 28) / 255.0
    x_test = data["x_test"].astype(np.float32).reshape(-1, 28 * 28) / 255.0
    y_train = data["y_train"].astype(np.int64)
    y_test = data["y_test"].astype(np.int64)

    model = build_model(args.hidden_1, args.hidden_2)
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
        "topology": [28 * 28, args.hidden_1, args.hidden_2, 10],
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
