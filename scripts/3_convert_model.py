"""
This script converts an HGQ2-optimized Keras model into an FPGA-compatible C++ firmware project
targeting the Red Pitaya (Zynq 7010, part xc7z010clg400-1). It uses hls4ml to translate the
learned per-layer fixed-point formats into hardware-efficient code with a 100 MHz clock
constraint and parallel input/output ports, matching the AXI GPIO block design.
"""
 
from pathlib import Path

import hls4ml
import keras
import hgq.layers  # Automatically registers custom HGQ layers in the Keras v3 backend

SCRIPT_DIR = Path(__file__).resolve().parent
MODELS_DIR = SCRIPT_DIR / "models"
 
print("Step 1: Loading your optimized HGQ2 Keras model...")
# With hgq.layers imported above, Keras v3 automatically decodes the low-bit structures
model = keras.models.load_model(MODELS_DIR / 'hgq_jet_model.keras')
 
print("Step 2: Generating default hls4ml hardware configuration...")
# granularity='name' ensures hls4ml tracks every layer's unique optimized bit-width separately
config = hls4ml.utils.config_from_keras_model(model, granularity='name')

print("Step 3: Setting Red Pitaya (Zynq 7010) target parameters...")
hls_model = hls4ml.converters.convert_from_keras_model(
    model,
    hls_config=config,
    output_dir=str(MODELS_DIR / 'hgq_jet_model_hls_pitaya'),
    # Use the Vitis HLS backend. The classic "Vivado" backend requires the
    # retired vivado_hls executable, which is not shipped with Vivado 2025.2.
    backend='Vitis',
    part='xc7z010clg400-1',  # Red Pitaya's Zynq 7010 SoM
    clock_period=10,         # 100 MHz, matching PS FCLK_CLK0 in both parts
)
print("Step 4: Writing project files to disk...")
# Crucial step: creates the internal C++ structures and Vivado HLS project scripts
hls_model.write()

print("Step 5: Compiling for C-simulation / numerical validation...")
# Compiles the newly written C++ code into a Python-callable executable wrapper
hls_model.compile()
# STOP HERE. Do not call hls_model.build() in Python.
print("Project is ready! Open 'hgq_jet_model_hls_pitaya' in Vitis HLS.")

print("Step 6: Building and exporting the HLS IP (runs C-simulation and C-synthesis)...")
## csim=True executes the simulation using the wrapper built in Step 5
#hls_model.build(csim=True, synth=True, export=True)

