#!/usr/bin/env bash
# Compile and run the jet-tagging RTL testbench with Icarus Verilog.
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
REPO_ROOT="$(cd "$SCRIPT_DIR/.." && pwd)"
RTL_DIR="$REPO_ROOT/sources/rtl/jet_fcnn"
SIM_DIR="$REPO_ROOT/sources/sim/jet_fcnn"

cd "$SIM_DIR"

iverilog -g2012 \
    -I. \
    -I"$RTL_DIR" \
    -o jet_fcnn_tb.vvp \
    "$RTL_DIR/jet_neuron_lane.v" \
    "$RTL_DIR/jet_layer_ctrl.v" \
    "$RTL_DIR/generated/jet_layers.v" \
    "$RTL_DIR/jet_sequencer.v" \
    "$RTL_DIR/jet_top.v" \
    jet_fcnn_tb.v

vvp jet_fcnn_tb.vvp
