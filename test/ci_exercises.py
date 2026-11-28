#!/usr/bin/env python3
from __future__ import annotations

import os
import shutil
import subprocess
import sys
from dataclasses import dataclass
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BUILD_ROOT = ROOT / "build"
LOG_ROOT = ROOT / "logs"
ARTIFACT_ROOT = ROOT / "artifacts"
VIVADO = os.environ.get("VIVADO_PATH", "vivado")
HDL_SUFFIXES = {".v", ".sv"}


@dataclass(frozen=True)
class Exercise:
    script: str = ""
    bitstream_tclargs: tuple[str, ...] = ()
    bitstream_dirs: tuple[str, ...] = ()
    sim_top: str = ""
    sim_sources: tuple[str, ...] = ()
    sim_testbench: str = ""
    sim_mem_dir: str = ""
    sim_rtl_mem_dir: str = ""


CATALOG = {
    "axi-glue": Exercise(
        sim_top="axi_gpio_glue_tb",
        sim_sources=("sources/rtl/common",),
        sim_testbench="sources/sim/common/axi_gpio_glue_tb.v",
    ),
    "quantization": Exercise(
        script="vivado/build_ml_pitaya_quantization.tcl",
        bitstream_dirs=("vivado/ml_pitaya_quantization",),
        sim_top="myproject_tb",
        sim_sources=("sources/components/pitaya_hls_component/pitaya_hls_component/myproject/hdl/verilog",),
        sim_testbench="sources/sim/quantization/myproject_tb.v",
    ),
    "mnist-fcnn": Exercise(
        script="vivado/build_ml_pitaya_fcc.tcl",
        bitstream_tclargs=("--impl",),
        bitstream_dirs=("vivado/ml_pitaya_fcc",),
        sim_top="fcnn_tb",
        sim_sources=("sources/rtl/fcnn", "sources/rtl/common"),
        sim_testbench="sources/sim/fcnn/fcnn_tb.v",
        sim_mem_dir="sources/sim/fcnn",
        sim_rtl_mem_dir="sources/rtl/fcnn/mem",
    ),
    "jet-fcnn": Exercise(
        script="vivado/build_ml_pitaya_jet_fcc.tcl",
        bitstream_tclargs=("--impl",),
        bitstream_dirs=("vivado/ml_pitaya_jet_fcc",),
        sim_top="jet_fcnn_tb",
        sim_sources=("sources/rtl/jet_fcnn", "sources/rtl/common"),
        sim_testbench="sources/sim/jet_fcnn/jet_fcnn_tb.v",
        sim_mem_dir="sources/sim/jet_fcnn",
        sim_rtl_mem_dir="sources/rtl/jet_fcnn/mem",
    ),
}


def expand(entries: tuple[str, ...]) -> list[str]:
    result: list[str] = []
    for entry in entries:
        path = ROOT / entry
        if path.is_dir():
            result.extend(str(item) for item in sorted(path.rglob("*")) if item.is_file() and item.suffix.lower() in HDL_SUFFIXES)
        elif path.is_file() and path.suffix.lower() in HDL_SUFFIXES:
            result.append(str(path))
        else:
            raise SystemExit(f"missing simulation source: {path}")
    if not result:
        raise SystemExit(f"no simulation sources found for: {entries}")
    return result


def tq(value: object) -> str:
    text = str(value)
    return "{" + text.replace("\\", "\\\\").replace("{", "\\{").replace("}", "\\}") + "}"


def tl(values: object) -> str:
    return " ".join(tq(value) for value in values)


def run_command(command: list[str], log: Path) -> None:
    log.parent.mkdir(parents=True, exist_ok=True)
    result = subprocess.run(command, cwd=ROOT, check=False, stdout=subprocess.PIPE, stderr=subprocess.STDOUT, text=True)
    log.write_text(result.stdout, encoding="utf-8")
    if result.returncode != 0:
        for line in result.stdout.splitlines()[-120:]:
            print(line, file=sys.stderr)
        raise SystemExit(f"command failed with status {result.returncode}: {' '.join(command)}")


def run_vivado(script: Path, log: Path, tclargs: tuple[str, ...] = ()) -> None:
    command = [VIVADO, "-mode", "batch", "-notrace", "-log", str(log), "-source", str(script)]
    if tclargs:
        command.extend(["-tclargs", *tclargs])
    run_command(command, log)


def collect_bitstreams(name: str, exercise: Exercise) -> None:
    target = ARTIFACT_ROOT / name
    target.mkdir(parents=True, exist_ok=True)
    locations = [BUILD_ROOT / name]
    locations.extend(ROOT / entry for entry in exercise.bitstream_dirs)
    found = False
    for location in locations:
        for bitstream in sorted(location.rglob("*.bit")):
            destination = target / bitstream.name
            if destination.exists():
                destination.unlink()
            shutil.copy2(bitstream, destination)
            found = True
    if not found:
        raise SystemExit(f"no bitstream produced for {name}")
    print(f"CI_BITSTREAM_PASS {name}")


def simulation_tcl(name: str, exercise: Exercise, build_dir: Path, wave: bool = False) -> str:
    sources = expand(exercise.sim_sources)
    testbench = str(ROOT / exercise.sim_testbench)
    xsim_dir = build_dir / f"{name}_sim.sim" / "sim_1" / "behav" / "xsim"
    wave_dir = ARTIFACT_ROOT / name
    lines = [
        f"file mkdir {tq(build_dir)}",
        f"create_project -force {name}_sim {tq(build_dir)} -part xc7z010clg400-1",
        "set_property target_language Verilog [current_project]",
        f"add_files -fileset sources_1 [list {tl(sources)}]",
        f"add_files -fileset sim_1 -norecurse {tq(testbench)}",
        f"set_property top {tq(exercise.sim_top)} [get_filesets sim_1]",
        "update_compile_order -fileset sources_1",
        "update_compile_order -fileset sim_1",
        f"file mkdir {tq(xsim_dir)}",
    ]
    if exercise.sim_mem_dir:
        mem_dir = ROOT / exercise.sim_mem_dir
        lines.extend(
            [
                f"foreach ci_mem [glob -nocomplain {tq(mem_dir / '*.mem')}] {{",
                f"    file copy -force $ci_mem [file join {tq(xsim_dir)} [file tail $ci_mem]]",
                "}",
            ]
        )
    if exercise.sim_rtl_mem_dir:
        rtl_mem_dir = ROOT / exercise.sim_rtl_mem_dir
        lines.extend(
            [
                f"file mkdir {tq(xsim_dir / 'mem')}",
                f"foreach ci_mem [glob -nocomplain {tq(rtl_mem_dir / '*.mem')}] {{",
                f"    file copy -force $ci_mem [file join {tq(xsim_dir / 'mem')} [file tail $ci_mem]]",
                "}",
            ]
        )
    lines.append("launch_simulation -simset sim_1 -mode behavioral")
    if wave:
        lines.extend(
            [
                f"file mkdir {tq(wave_dir)}",
                f"add_wave /{exercise.sim_top}/*",
                f"add_wave /{exercise.sim_top}/dut/*",
            ]
        )
    lines.append("run 5 ms")
    if wave:
        lines.extend(
            [
                f"save_wave_config {tq(wave_dir / f'{exercise.sim_top}.wcfg')}",
                "close_sim",
                f"file copy -force [file join {tq(xsim_dir)} {tq(f'{exercise.sim_top}_behav.wdb')}] {tq(wave_dir / f'{exercise.sim_top}_behav.wdb')}",
                f'puts "CI_WAVEFORM_PASS {name}"',
            ]
        )
    else:
        lines.append("close_sim")
    lines.extend(
        [
            f"set ci_log [file join {tq(xsim_dir)} simulate.log]",
            'set ci_text ""',
            'if {[file exists $ci_log]} {',
            "    set ci_fp [open $ci_log r]",
            "    set ci_text [read $ci_fp]",
            "    close $ci_fp",
            "}",
            'if {[string first "FAIL" $ci_text] >= 0 || [string first "FINAL" $ci_text] < 0} {',
            '    puts stderr "Simulation self-check failed"',
            "    exit 1",
            "}",
            f'puts "CI_SIMULATION_PASS {name}"',
            "exit",
            "",
        ]
    )
    return "\n".join(lines)


def main() -> int:
    if len(sys.argv) != 3 or sys.argv[1] not in {"build", "bitstream", "simulate", "wave"}:
        raise SystemExit("usage: ci_exercises.py {build|bitstream|simulate|wave} EXERCISE")

    command = sys.argv[1]
    name = sys.argv[2]
    if name not in CATALOG:
        raise SystemExit(f"unknown exercise: {name} (available: {', '.join(CATALOG)})")

    exercise = CATALOG[name]
    BUILD_ROOT.mkdir(parents=True, exist_ok=True)
    LOG_ROOT.mkdir(parents=True, exist_ok=True)

    if command == "build":
        if not exercise.script:
            print(f"build not defined for {name}", file=sys.stderr)
            return 0
        run_vivado(ROOT / exercise.script, LOG_ROOT / f"{name}-build.log")
        print(f"CI_BUILD_PASS {name}")
    elif command == "bitstream":
        if not exercise.script:
            print(f"bitstream not defined for {name}", file=sys.stderr)
            return 0
        run_vivado(ROOT / exercise.script, LOG_ROOT / f"{name}-bitstream.log", exercise.bitstream_tclargs)
        collect_bitstreams(name, exercise)
    else:
        if not exercise.sim_top:
            print(f"simulation not defined for {name}", file=sys.stderr)
            return 0
        wave = command == "wave"
        build_dir = BUILD_ROOT / f"{name}-sim"
        script = build_dir / ("wave.tcl" if wave else "simulate.tcl")
        script.parent.mkdir(parents=True, exist_ok=True)
        script.write_text(simulation_tcl(name, exercise, build_dir, wave), encoding="utf-8")
        run_vivado(script, LOG_ROOT / (f"{name}-wave.log" if wave else f"{name}-simulate.log"))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
