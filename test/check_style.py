#!/usr/bin/env python3
from __future__ import annotations

import ast
import json
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SKIP_DIRS = {".git", "build", "artifacts", "logs", "vivado", "__pycache__", ".Xil"}
SKIP_SUFFIXES = {".jou", ".log", ".pb"}
BUILD_SCRIPTS = {
    "test/build_project.tcl",
    "1-hgq-quantization-exercise/vivado/build_ml_pitaya_quantization_project.tcl",
    "2-ml-rtl-exercise/2-1-mnist-fcnn/vivado/build_ml_pitaya_fcc_project.tcl",
    "2-ml-rtl-exercise/2-1-mnist-fcnn/sources/bd/fcc_block_designs.tcl",
    "2-ml-rtl-exercise/2-2-jet-fcnn/vivado/build_ml_pitaya_jet_fcc_project.tcl",
    "2-ml-rtl-exercise/2-2-jet-fcnn/sources/bd/jet_block_designs.tcl",
}

TCL_CHECK = """
set fp [open [lindex $argv 0] r]
set content [read $fp]
close $fp
if {![info complete $content]} {
    exit 1
}
exit 0
"""


def tracked_files() -> list[Path]:
    result = []
    for path in ROOT.rglob("*"):
        if not path.is_file():
            continue
        relative = path.relative_to(ROOT)
        rp = relative.as_posix()
        if any(part in SKIP_DIRS for part in relative.parts) and rp not in BUILD_SCRIPTS:
            continue
        if path.suffix.lower() in SKIP_SUFFIXES:
            continue
        if "components/pitaya_hls_component/pitaya_hls_component/hls/" in rp:
            continue
        if "components/pitaya_hls_component/.cache/" in rp or "components/pitaya_hls_component/.Xil/" in rp:
            continue
        if "ip_repo/" in rp or rp.startswith("1-hgq-quantization-exercise/sources/ip_repo/"):
            continue
        if rp.startswith("scripts/models/hgq_jet_model_hls_pitaya/"):
            continue
        result.append(path)
    return sorted(result)


def read_text(path: Path) -> str | None:
    try:
        return path.read_text(encoding="utf-8")
    except UnicodeDecodeError:
        return None


def check_tcl(path: Path) -> list[str]:
    executable = shutil.which("tclsh")
    if executable is None:
        return [f"{path.relative_to(ROOT)}: tclsh not found"]
    with tempfile.NamedTemporaryFile("w", suffix=".tcl", delete=False) as handle:
        handle.write(TCL_CHECK)
        checker = Path(handle.name)
    try:
        result = subprocess.run([executable, str(checker), str(path)], capture_output=True, text=True)
    finally:
        checker.unlink(missing_ok=True)
    if result.returncode != 0:
        return [f"{path.relative_to(ROOT)}: incomplete Tcl script"]
    return []


def check_shell(path: Path) -> list[str]:
    executable = shutil.which("bash")
    if executable is None:
        return [f"{path.relative_to(ROOT)}: bash not found"]
    result = subprocess.run([executable, "-n", str(path)], capture_output=True, text=True)
    if result.returncode != 0:
        return [f"{path.relative_to(ROOT)}: invalid shell syntax"]
    return []


def check_python(path: Path) -> list[str]:
    text = read_text(path)
    if text is None:
        return [f"{path.relative_to(ROOT)}: not valid UTF-8"]
    try:
        ast.parse(text, filename=str(path))
    except SyntaxError as exc:
        return [f"{path.relative_to(ROOT)}: {exc.msg} at line {exc.lineno}"]
    return []


def check_json(path: Path) -> list[str]:
    text = read_text(path)
    if text is None:
        return [f"{path.relative_to(ROOT)}: not valid UTF-8"]
    try:
        json.loads(text)
    except json.JSONDecodeError as exc:
        return [f"{path.relative_to(ROOT)}: {exc.msg} at line {exc.lineno}"]
    return []


def main() -> int:
    problems: list[str] = []
    counts: dict[str, int] = {}

    for path in tracked_files():
        suffix = path.suffix.lower()
        if suffix == ".tcl":
            problems.extend(check_tcl(path))
        elif suffix == ".sh":
            problems.extend(check_shell(path))
        elif suffix == ".py":
            problems.extend(check_python(path))
        elif suffix in {".json", ".ipynb"}:
            problems.extend(check_json(path))

        group = path.relative_to(ROOT).parts[0]
        counts[group] = counts.get(group, 0) + 1

    for group, count in sorted(counts.items()):
        print(f"{group}: {count} files checked", file=sys.stderr)
    for problem in problems:
        print(problem, file=sys.stderr)

    found = bool(problems)
    print(found)
    return 1 if found else 0


if __name__ == "__main__":
    raise SystemExit(main())
