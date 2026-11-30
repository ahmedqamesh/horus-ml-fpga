#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VIVADO="${VIVADO_PATH:-vivado}"
EX="${1:?usage: test/build.sh <quantization|2-1-mnist-fcnn|2-2-jet-fcnn>}"
case "$EX" in
  quantization)    EX_DIR="$ROOT/1-hgq-quantization-exercise"; SCRIPT="$EX_DIR/vivado/build_ml_pitaya_quantization_project.tcl" ;;
  2-1-mnist-fcnn) EX_DIR="$ROOT/2-ml-rtl-exercise/2-1-mnist-fcnn"; SCRIPT="$EX_DIR/vivado/build_ml_pitaya_fcc_project.tcl" ;;
  2-2-jet-fcnn)   EX_DIR="$ROOT/2-ml-rtl-exercise/2-2-jet-fcnn"; SCRIPT="$EX_DIR/vivado/build_ml_pitaya_jet_fcc_project.tcl" ;;
  *) echo "unknown exercise: $EX" >&2; exit 2 ;;
esac
mkdir -p "$EX_DIR/logs" "$EX_DIR/artifacts"
"$VIVADO" -mode batch -notrace -log "$EX_DIR/logs/${EX}-project.log" -source "$SCRIPT"
