#!/usr/bin/env bash
# Compile and run the self-checking RTL testbench with Icarus Verilog.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
RTL_DIR="$REPO_ROOT/2-ml-rtl-exercise/2-1-mnist-fcnn/sources"
SIM_DIR="$REPO_ROOT/2-ml-rtl-exercise/2-1-mnist-fcnn/sources-sim"

cd "$SIM_DIR"

iverilog -g2012 \
    -I. \
    -I"$RTL_DIR" \
    -o fcnn_tb.vvp \
    "$RTL_DIR/fcnn_neuron.v" \
    "$RTL_DIR/generated/fcnn_layers.v" \
    "$RTL_DIR/fcnn_sequencer.v" \
    "$RTL_DIR/fcnn_top.v" \
    fcnn_tb.v

vvp fcnn_tb.vvp
