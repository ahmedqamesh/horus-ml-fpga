#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
VIVADO="${VIVADO_PATH:-vivado}"
EX="${1:?usage: test/bitstream.sh <quantization|2-1-mnist-fcnn|2-2-jet-fcnn>}"
case "$EX" in
  quantization)
    EX_DIR="$ROOT/1-hgq-quantization-exercise"
    PROJECT="$EX_DIR/vivado/ml_pitaya_quantization/ml_pitaya_quantization.xpr"
    PREFIX="pitaya_ml_bd"
    ;;
  2-1-mnist-fcnn)
    EX_DIR="$ROOT/2-ml-rtl-exercise/2-1-mnist-fcnn"
    PROJECT="$EX_DIR/vivado/ml_pitaya_fcc/ml_pitaya_fcc.xpr"
    PREFIX="fcnn"
    ;;
  2-2-jet-fcnn)
    EX_DIR="$ROOT/2-ml-rtl-exercise/2-2-jet-fcnn"
    PROJECT="$EX_DIR/vivado/ml_pitaya_jet_fcc/ml_pitaya_jet_fcc.xpr"
    PREFIX="jet"
    ;;
  *) echo "unknown exercise: $EX" >&2; exit 2 ;;
esac
mkdir -p "$EX_DIR/logs" "$EX_DIR/artifacts"
if [[ ! -f "$PROJECT" ]]; then
  echo "project not found: $PROJECT" >&2
  echo "run bash test/build.sh $EX first" >&2
  exit 1
fi
"$VIVADO" -mode batch -notrace -log "$EX_DIR/logs/${EX}-bitstream.log" -source "$ROOT/test/build_project.tcl" -tclargs -project "$PROJECT" -jobs "${VIVADO_JOBS:-4}" -artifacts "$EX_DIR/artifacts" -prefix "$PREFIX"
find "$EX_DIR/vivado" -name '*.bit' 2>/dev/null | while read -r b; do cp -f "$b" "$EX_DIR/artifacts/"; done
test -n "$(find "$EX_DIR/artifacts" -name '*.bit' -print -quit)" || { echo "no bitstream for $EX" >&2; exit 1; }
