#!/usr/bin/env python3
"""Run the part-2 FCNN over the PS AXI GPIO register map.

With --input, raw dataset rows are quantized with the export report metadata.
Without --input, the exported simulation vectors are replayed.

Command-line examples:
    python3 scripts/13_run_fcnn_axi.py --model mnist --index 0
    python3 scripts/13_run_fcnn_axi.py --model jet --index 0
    python3 scripts/13_run_fcnn_axi.py --model jet \
        --input scripts/dataset/X_jets.npy \
        --labels scripts/dataset/y_jets.npy --index 42
    python3 scripts/13_run_fcnn_axi.py --model mnist \
        --input scripts/dataset/mnist/mnist.npz --index 42

Parameters:
    --model NAME     mnist or jet, default mnist
    --index N        sample row, default 0
    --input PATH     .npy or .npz dataset; exported vectors if omitted
    --labels PATH    label array; y_jets.npy is auto-detected for jet
    --input-key KEY  .npz feature key, auto-detected if omitted
    --input-scale S  override input scaling
    --timeout T      ap_done timeout in seconds, default 1.0
    --dry-run        prepare/print features without touching hardware

Quantization metadata comes from
2-ml-rtl-exercise/2-1-mnist-fcnn/sim/export_report.json or
2-ml-rtl-exercise/2-2-jet-fcnn/sim/export_report.json:
data_width and frac_bits define Q7.9 by default; jet also uses input_shifts,
and MNIST applies /255 scaling unless --input-scale is provided.
"""

import argparse
import json
import mmap
import os
import struct
import time
from pathlib import Path

import numpy as np

BASE_CTRL = 0x40000000
BASE_STATUS = 0x40010000
BASE_LOGITS = 0x40020000
MAP_BASE = 0x40000000
MAP_SIZE = 0x00080000

CTRL_START = 17
CTRL_VALID = 16
CTRL_DATA_MASK = 0xFFFF

STATUS_DONE = 1 << 0
STATUS_BUSY = 1 << 1


def signed16(value):
    value &= 0xFFFF
    return value - 0x10000 if value & 0x8000 else value


def read_hex_mem(path):
    values = []
    for line in Path(path).read_text().splitlines():
        line = line.strip()
        if line:
            values.append(int(line, 16))
    return values


class AxiFcnn:
    def __init__(self):
        self.fd = os.open("/dev/mem", os.O_RDWR | os.O_SYNC)
        self.mem = mmap.mmap(
            self.fd,
            MAP_SIZE,
            mmap.MAP_SHARED,
            mmap.PROT_READ | mmap.PROT_WRITE,
            offset=MAP_BASE,
        )
        self.start_bit = 0
        self.valid_bit = 0
        ctrl = self.read32(BASE_CTRL)
        self.start_bit = (ctrl >> CTRL_START) & 1
        self.valid_bit = (ctrl >> CTRL_VALID) & 1

    def close(self):
        self.mem.close()
        os.close(self.fd)

    def write32(self, address, value):
        struct.pack_into("<I", self.mem, address - MAP_BASE, value & 0xFFFFFFFF)

    def read32(self, address):
        return struct.unpack_from("<I", self.mem, address - MAP_BASE)[0]

    def write_ctrl(self, data=0, valid=None, start=None):
        if valid is not None:
            self.valid_bit = valid
        if start is not None:
            self.start_bit = start
        value = (
            (self.start_bit << CTRL_START)
            | (self.valid_bit << CTRL_VALID)
            | (data & CTRL_DATA_MASK)
        )
        self.write32(BASE_CTRL, value)

    def status(self):
        return self.read32(BASE_STATUS)

    def wait_done(self, timeout_s=1.0):
        deadline = time.monotonic() + timeout_s
        while time.monotonic() < deadline:
            if self.status() & STATUS_DONE:
                return True
        return False

    def read_logits(self, count):
        words = (count + 1) // 2
        values = []
        for i in range(words):
            word = self.read32(BASE_LOGITS + i * 0x10000)
            values.append(signed16(word))
            if len(values) < count:
                values.append(signed16(word >> 16))
        return values

    def infer(self, features, num_outputs, timeout_s=1.0):
        self.start_bit ^= 1
        self.write_ctrl(0, valid=self.valid_bit, start=self.start_bit)

        for feature in features:
            self.valid_bit ^= 1
            self.write_ctrl(feature, valid=self.valid_bit)

        if not self.wait_done(timeout_s):
            raise TimeoutError("FCNN did not assert done before timeout")
        return self.read_logits(num_outputs)


def read_report(model):
    repo_root = Path(__file__).resolve().parent.parent
    sim_dir = repo_root / "2-ml-rtl-exercise" / (
        "2-1-mnist-fcnn" if model == "mnist" else "2-2-jet-fcnn"
    ) / "sim"
    report = json.loads((sim_dir / "export_report.json").read_text())
    return report, sim_dir


def quantize(values, frac_bits, width):
    scale = 1 << frac_bits
    q = np.rint(np.asarray(values, dtype=np.float64) * scale)
    lo = -(1 << (width - 1))
    hi = (1 << (width - 1)) - 1
    return np.clip(q, lo, hi).astype(np.int64)


def classes_for(model, report):
    classes = [str(value) for value in report.get("classes", [])]
    if classes:
        return classes
    return [str(value) for value in range(report["topology"][-1])]


def display_class(value, classes):
    if value is None:
        return "n/a"
    value = int(value)
    if 0 <= value < len(classes):
        return classes[value]
    return str(value)


def encode_label(value, classes):
    if isinstance(value, (str, np.str_)):
        encoded = int(np.searchsorted(np.asarray(classes), str(value)))
        if encoded >= len(classes) or classes[encoded] != str(value):
            raise ValueError(f"unknown class label: {value}")
        return encoded
    return int(value)


def load_vectors(model, index, report=None, sim_dir=None):
    if report is None or sim_dir is None:
        report, sim_dir = read_report(model)
    inputs = read_hex_mem(sim_dir / "test_inputs.mem")
    expected = read_hex_mem(sim_dir / "test_expected.mem")
    labels = read_hex_mem(sim_dir / "test_labels.mem")
    topology = report["topology"]
    num_inputs = topology[0]
    num_outputs = topology[-1]
    offset_in = index * num_inputs
    offset_out = index * num_outputs
    if offset_in + num_inputs > len(inputs):
        raise ValueError(f"sample {index} is outside the exported vectors")
    return (
        [signed16(v) for v in inputs[offset_in : offset_in + num_inputs]],
        [signed16(v) for v in expected[offset_out : offset_out + num_outputs]],
        labels[index],
        report,
    )


def load_dataset_features(
    model, input_path, labels_path, index, report, input_key, input_scale
):
    scale = input_scale
    if scale is None:
        scale = 1.0 / 255.0 if model == "mnist" else 1.0

    if input_path.suffix.lower() == ".npz":
        with np.load(input_path) as data:
            key = input_key or ("x_test" if "x_test" in data.files else data.files[0])
            raw = np.array(data[key][index], dtype=np.float64)
            labels = (
                np.array(data["y_test"])
                if labels_path is None and "y_test" in data.files
                else None
            )
    else:
        raw = np.asarray(np.load(input_path, allow_pickle=True)[index], dtype=np.float64)
        labels = np.load(labels_path, allow_pickle=True) if labels_path else None

    values = raw.reshape(-1) * scale
    if model == "jet":
        shifts = np.asarray(report.get("input_shifts", []), dtype=np.int64)
        if shifts.size != values.size:
            raise ValueError(
                f"expected {values.size} input shifts, found {shifts.size}"
            )
        values = values / (1 << shifts)

    features = quantize(
        values, report["frac_bits"], report["data_width"]
    ).astype(int).tolist()
    num_inputs = report["topology"][0]
    if len(features) != num_inputs:
        raise ValueError(f"expected {num_inputs} features, found {len(features)}")

    label = None
    if labels is not None:
        label = encode_label(labels[index], classes_for(model, report))
    return features, None, label


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--model", choices=("mnist", "jet"), default="mnist")
    parser.add_argument("--index", type=int, default=0)
    parser.add_argument("--input", type=Path)
    parser.add_argument("--labels", type=Path)
    parser.add_argument("--input-key")
    parser.add_argument("--input-scale", type=float)
    parser.add_argument("--timeout", type=float, default=1.0)
    parser.add_argument("--dry-run", action="store_true")
    args = parser.parse_args()

    report, sim_dir = read_report(args.model)
    classes = classes_for(args.model, report)

    if args.input is not None:
        labels_path = args.labels
        if labels_path is None and args.model == "jet":
            candidate = args.input.with_name("y_jets.npy")
            if candidate.exists():
                labels_path = candidate
        features, expected, label = load_dataset_features(
            args.model,
            args.input,
            labels_path,
            args.index,
            report,
            args.input_key,
            args.input_scale,
        )
    else:
        features, expected, label, report = load_vectors(
            args.model, args.index, report, sim_dir
        )

    if args.dry_run:
        print(f"model        : {args.model}")
        print(f"input        : {args.input or 'exported vectors'}")
        print(f"sample       : {args.index}")
        print(f"label        : {display_class(label, classes)}")
        print(f"outputs      : {report['topology'][-1]}")
        print(f"features     : {features}")
        return

    axi = AxiFcnn()
    try:
        start = time.perf_counter()
        raw = axi.infer(features, report["topology"][-1], timeout_s=args.timeout)
        elapsed_us = (time.perf_counter() - start) * 1e6
    finally:
        axi.close()

    logits = [v / float(1 << report["frac_bits"]) for v in raw]
    best = int(np.argmax(logits))

    print(f"model        : {args.model}")
    print(f"input        : {args.input or 'exported vectors'}")
    print(f"sample       : {args.index}")
    print(f"label        : {display_class(label, classes)}")
    print(f"prediction   : {display_class(best, classes)}")
    print(f"raw logits   : {raw}")
    print(f"float logits : {[round(v, 5) for v in logits]}")
    if expected is not None:
        matches = raw == expected
        print(f"expected     : {expected}")
        print(f"bit exact    : {matches}")
        if not matches:
            raise SystemExit(1)
    print(f"elapsed      : {elapsed_us:.2f} us")


if __name__ == "__main__":
    main()
