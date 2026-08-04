#!/usr/bin/env python3
"""
My Custom FPGA Jet Tagging Inference Script
Hardware: Red Pitaya + hls4ml HGQ2 Model
"""

import os
import mmap
import struct
import time
import argparse
import numpy as np

# ==============================================================================
# 1. HARDWARE MEMORY CONFIGURATION
# ==============================================================================
# Base physical addresses mapped from Vivado's .hwh / Address Editor
ADDR_GPIO_IN0  = 0x40000000  # Input features 0..3
ADDR_GPIO_CTRL = 0x40010000  # Control signals (ap_start, ap_done)
ADDR_GPIO_IN1  = 0x40020000  # Input features 4..7
ADDR_GPIO_IN2  = 0x40030000  # Input features 8..11
ADDR_GPIO_IN3  = 0x40040000  # Input features 12..15
ADDR_GPIO_OUT0 = 0x40050000  # Predictions (Gluon 'g', Light Quark 'q')
ADDR_GPIO_OUT1 = 0x40060000  # Predictions (W Boson 'w', Z Boson 'z')
ADDR_GPIO_OUT3 = 0x40070000  # Prediction  (Top Quark 't')

# Target Classes (in exact order of LabelEncoder training)
CLASSES = ['Gluon (g)', 'Light Quark (q)', 'W Boson (w)', 'Z Boson (z)', 'Top Quark (t)']

# Fixed-Point Settings (Default hls4ml format: ap_fixed<16,6>)
TOTAL_BITS = 16
INT_BITS   = 6
FRAC_BITS  = TOTAL_BITS - INT_BITS  # 10 fractional bits


# ==============================================================================
# 2. LOW-LEVEL REGISTER I/O
# ==============================================================================
def write_register(base_addr, offset, value):
    """Writes a 32-bit integer directly to an AXI GPIO physical register."""
    f = os.open("/dev/mem", os.O_RDWR | os.O_SYNC)
    mem = mmap.mmap(f, 0x1000, mmap.MAP_SHARED, mmap.PROT_READ | mmap.PROT_WRITE, offset=base_addr)
    mem[offset:offset+4] = struct.pack('I', value & 0xFFFFFFFF)
    mem.close()
    os.close(f)

def read_register(base_addr, offset):
    """Reads a 32-bit integer directly from an AXI GPIO physical register."""
    f = os.open("/dev/mem", os.O_RDWR | os.O_SYNC)
    mem = mmap.mmap(f, 0x1000, mmap.MAP_SHARED, mmap.PROT_READ | mmap.PROT_WRITE, offset=base_addr)
    val = struct.unpack('I', mem[offset:offset+4])[0]
    mem.close()
    os.close(f)
    return val


# ==============================================================================
# 3. QUANTIZATION & PACKING HELPERS
# ==============================================================================
def float_to_fixed16(val):
    """Converts standard Python float into 16-bit fixed-point representation."""
    raw_int = int(round(val * (1 << FRAC_BITS)))
    return raw_int & 0xFFFF

def pack_two_features(feat_a, feat_b):
    """Packs two 16-bit fixed-point floats into a single 32-bit GPIO word."""
    raw_a = float_to_fixed16(feat_a)
    raw_b = float_to_fixed16(feat_b)
    return (raw_b << 16) | raw_a

def fixed16_to_float(raw_16bit):
    """Converts raw 16-bit fixed-point integer back into a Python float."""
    raw_16bit = raw_16bit & 0xFFFF
    # Handle two's complement negative values
    if raw_16bit & (1 << (TOTAL_BITS - 1)):
        raw_16bit -= (1 << TOTAL_BITS)
    return float(raw_16bit) / float(1 << FRAC_BITS)

def compute_softmax(logits):
    """Calculates softmax probability distribution over raw logits."""
    exp_vals = np.exp(logits - np.max(logits))  # Subtract max for numerical stability
    return exp_vals / np.sum(exp_vals)


# ==============================================================================
# 4. HARDWARE DRIVER ENGINE
# ==============================================================================
def predict_jet(features_16):
    """Executes full hardware inference pipeline on 16 physical features."""
    
    # A. Write inputs into GPIO blocks
    write_register(ADDR_GPIO_IN0, 0x0, pack_two_features(features_16[0],  features_16[1]))
    write_register(ADDR_GPIO_IN0, 0x8, pack_two_features(features_16[2],  features_16[3]))
    write_register(ADDR_GPIO_IN1, 0x0, pack_two_features(features_16[4],  features_16[5]))
    write_register(ADDR_GPIO_IN1, 0x8, pack_two_features(features_16[6],  features_16[7]))
    write_register(ADDR_GPIO_IN2, 0x0, pack_two_features(features_16[8],  features_16[9]))
    write_register(ADDR_GPIO_IN2, 0x8, pack_two_features(features_16[10], features_16[11]))
    write_register(ADDR_GPIO_IN3, 0x0, pack_two_features(features_16[12], features_16[13]))
    write_register(ADDR_GPIO_IN3, 0x8, pack_two_features(features_16[14], features_16[15]))

    # B. Trigger FPGA execution (Bit 0 = ap_start, Bit 1 = input_vld)
    t_start = time.perf_counter()
    write_register(ADDR_GPIO_CTRL, 0x0, 0x3)  # Pulse START high
    write_register(ADDR_GPIO_CTRL, 0x0, 0x0)  # Reset START low

    # C. Poll status register (Channel 2 of axi_gpio_ctrl -> offset 0x8)
    done = False
    for _ in range(100):
        status = read_register(ADDR_GPIO_CTRL, 0x8)
        if status > 0:
            done = True
            break
        time.sleep(0.0005)

    latency_us = (time.perf_counter() - t_start) * 1e6

    # D. Read output logits from hardware
    raw_out0_ch1 = read_register(ADDR_GPIO_OUT0, 0x0)
    raw_out0_ch2 = read_register(ADDR_GPIO_OUT0, 0x8)
    raw_out3_ch1 = read_register(ADDR_GPIO_OUT3, 0x0)

    logits = [
        fixed16_to_float(raw_out0_ch1 & 0xFFFF),         # Gluon
        fixed16_to_float((raw_out0_ch1 >> 16) & 0xFFFF),  # Light Quark
        fixed16_to_float(raw_out0_ch2 & 0xFFFF),         # W Boson
        fixed16_to_float((raw_out0_ch2 >> 16) & 0xFFFF),  # Z Boson
        fixed16_to_float(raw_out3_ch1 & 0xFFFF)          # Top Quark
    ]

    probs = compute_softmax(logits)
    best_class = np.argmax(probs)

    # E. Display output
    print("\n---------------- INFERENCE RESULTS ----------------")
    print("Execution Status : {}".format("SUCCESS" if done else "TIMEOUT"))
    print("FPGA Latency     : {:.2f} µs".format(latency_us))
    print("--------------------------------------------------")
    for i in range(5):
        print("  {:<18} | Logit: {:>8.4f} | Prob: {:>6.2f}%".format(
            CLASSES[i], logits[i], probs[i] * 100
        ))
    print("--------------------------------------------------")
    print(" PREDICTED JET: {}\n".format(CLASSES[best_class]))


# ==============================================================================
# 5. ENTRY POINT & ARGUMENT PARSER
# ==============================================================================
if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="My Custom FPGA Jet Tagging Inference Engine")
    parser.add_argument("-i", "--input", type=str, required=True, help="Path to .npy dataset file")
    parser.add_argument("--index", type=int, default=0, help="Row index of sample to test")
    
    args = parser.parse_args()

    # Load test sample
    dataset = np.load(args.input, allow_pickle=True)
    sample_features = dataset[args.index].tolist()

    predict_jet(sample_features)