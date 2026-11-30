#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VIVADO="${VIVADO_PATH:-vivado}"
EX="${1:?usage: test/simulate.sh <axi-glue-2-1|axi-glue-2-2|quantization|2-1-mnist-fcnn|2-2-jet-fcnn> [--wave]}"
WAVE="${2:-}"
case "$EX" in
  axi-glue-2-1) EX_DIR="$ROOT/2-ml-rtl-exercise/2-1-mnist-fcnn"; TCL="$EX_DIR/test/run_axi_glue_sim.tcl" ;;
  axi-glue-2-2) EX_DIR="$ROOT/2-ml-rtl-exercise/2-2-jet-fcnn"; TCL="$EX_DIR/test/run_axi_glue_sim.tcl" ;;
  quantization) EX_DIR="$ROOT/1-hgq-quantization-exercise"; TCL="$EX_DIR/test/run_quantization_sim.tcl" ;;
  2-1-mnist-fcnn) EX_DIR="$ROOT/2-ml-rtl-exercise/2-1-mnist-fcnn"; TCL="$EX_DIR/test/run_fcnn_sim.tcl" ;;
  2-2-jet-fcnn) EX_DIR="$ROOT/2-ml-rtl-exercise/2-2-jet-fcnn"; TCL="$EX_DIR/test/run_jet_fcnn_sim.tcl" ;;
  *) echo "unknown exercise: $EX" >&2; exit 2 ;;
esac
mkdir -p "$EX_DIR/logs" "$EX_DIR/artifacts"
EXTRA=()
if [ "$WAVE" = "--wave" ]; then EXTRA=(-tclargs --wave "$EX_DIR/artifacts"); fi
"$VIVADO" -mode batch -notrace -log "$EX_DIR/logs/${EX}-simulate.log" -source "$TCL" "${EXTRA[@]}"
