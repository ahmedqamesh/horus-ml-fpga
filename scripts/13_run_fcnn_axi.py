#!/usr/bin/env python3
"""Run the part-2 FCNN over the PS AXI GPIO register map."""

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


def load_vectors(model, index):
    repo_root = Path(__file__).resolve().parent.parent
    sim_dir = repo_root / "sources" / "sim" / ("fcnn" if model == "mnist" else "jet_fcnn")
    inputs = read_hex_mem(sim_dir / "test_inputs.mem")
    expected = read_hex_mem(sim_dir / "test_expected.mem")
    labels = read_hex_mem(sim_dir / "test_labels.mem")
    report = json.loads((sim_dir / "export_report.json").read_text())
    topology = report["topology"]
    num_inputs = topology[0]
    num_outputs = topology[-1]
    offset_in = index * num_inputs
    offset_out = index * num_outputs
    return (
        [signed16(v) for v in inputs[offset_in : offset_in + num_inputs]],
        [signed16(v) for v in expected[offset_out : offset_out + num_outputs]],
        labels[index],
        report,
    )


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("--model", choices=("mnist", "jet"), default="mnist")
    parser.add_argument("--index", type=int, default=0)
    parser.add_argument("--timeout", type=float, default=1.0)
    args = parser.parse_args()

    features, expected, label, report = load_vectors(args.model, args.index)
    frac_bits = report["frac_bits"]

    axi = AxiFcnn()
    try:
        start = time.perf_counter()
        raw = axi.infer(features, report["topology"][-1], timeout_s=args.timeout)
        elapsed_us = (time.perf_counter() - start) * 1e6
    finally:
        axi.close()

    logits = [v / float(1 << frac_bits) for v in raw]
    best = int(np.argmax(logits))
    matches = raw == expected

    print(f"model        : {args.model}")
    print(f"sample       : {args.index}")
    print(f"label        : {label}")
    print(f"prediction   : {best}")
    print(f"raw logits   : {raw}")
    print(f"float logits : {[round(v, 5) for v in logits]}")
    print(f"expected     : {expected}")
    print(f"bit exact    : {matches}")
    print(f"elapsed      : {elapsed_us:.2f} us")

    if not matches:
        raise SystemExit(1)


if __name__ == "__main__":
    main()
