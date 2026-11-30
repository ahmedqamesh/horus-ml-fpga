# About The Project
The repo includes several packages, specially made for educational purposes.
### Instructions:
# Machine Learning to FPGA Acceleration (hls4ml)
> **What is this project about?**  
> High-energy physics experiments produce vast amounts of data every second. This project demonstrates how to take a **Machine Learning model** (trained to identify subatomic particle "jets"), compress it (**Quantization-Aware Training**), convert it to hardware description code via **hls4ml**, and run ultra-fast inference on a **Red Pitaya FPGA**.
>
> The second part goes one level deeper: it implements fully connected neural
> networks **neuron by neuron** in plain Verilog, including fixed-point
> arithmetic, per-neuron weight memories, layer sequencers, bit-exact
> verification, and a synthesis flow. Two examples are provided:
> an MNIST digit classifier and a five-class jet-tagging model that reuses
> neuron lanes to fit the available DSPs.

---

## 📁 Repository Structure

```text
.
├── .assets/
│   └── images/              # Visuals and diagrams for documentation
├── doc/
│   └── toolchain-example-project.pdf # Detailed workflow documentation & theory
├── requirements.txt         # Python dependencies
├── README.md                # Project README guide
├── doc/steps.txt            # Quick command cheat-sheet
├── scripts/
│   ├── 1_fetch_data.py      # Downloads raw particle jet dataset from CERN open data
│   ├── 2_train_model.py     # Trains a quantized Neural Network (HGQ2) in Keras/TensorFlow
│   ├── 3_convert_model.py   # Translates Keras model into C++ FPGA code via hls4ml
│   ├── 4_data_generator.py  # Generates custom test samples (X_jets.npy, y_jets.npy)
│   ├── 5_Jet_scanner.py     # Hardware driver script (runs on Red Pitaya /dev/mem)
│   ├── 6_fetch_mnist.py     # Part 2: download and cache the MNIST dataset
│   ├── 7_train_mnist_fcnn.py# Part 2: train the 784-16-16-10 FCNN
│   ├── 8_export_fcnn_rtl.py # Part 2: quantize and generate RTL memories/tests
│   ├── 9_run_fcnn_sim.sh    # Part 2: MNIST Icarus Verilog testbench
│   ├── 10_train_jet_fcnn.py # Part 2: train the 16-64-32-32-5 jet model
│   ├── 11_export_jet_fcnn_rtl.py # Part 2: quantize and generate jet RTL
│   ├── 12_run_jet_fcnn_sim.sh    # Part 2: jet Icarus Verilog testbench
│   ├── 13_run_fcnn_axi.py   # Part 2: PS AXI driver for MNIST and jet FCNNs
│   ├── dataset/             # Storage folder for downloaded datasets
│   └── models/              # Saved Keras models, HLS firmware, training metrics
├── 1-hgq-quantization-exercise/
│   ├── components/      # Part 1: Vitis HLS component and generated IP
│   ├── sim/             # Part 1: HLS self-checking testbench
│   ├── sources/
│   │   ├── bd/ml_pitaya_quantization_bd.{bd,tcl}
│   │   ├── ip_repo/     # Part 1: Vivado IP definitions
│   │   └── pitaya_ml_bd_wrapper.v
│   ├── test/run_quantization_sim.tcl
│   └── vivado/build_ml_pitaya_quantization_project.tcl
├── 2-ml-rtl-exercise/
│   ├── 2-1-mnist-fcnn/
│   │   ├── sources/
│   │   │   ├── bd/fcc_block_designs.tcl
│   │   │   ├── axi_gpio_glue.v
│   │   │   └── ml design sources
│   │   ├── sim/        # MNIST and glue testbenches, vectors, export report
│   │   ├── test/run_fcnn_sim.tcl
│   │   ├── test/run_axi_glue_sim.tcl
│   │   └── vivado/build_ml_pitaya_fcc_project.tcl
│   └── 2-2-jet-fcnn/
│       ├── sources/
│       │   ├── bd/jet_block_designs.tcl
│       │   ├── axi_gpio_glue.v
│       │   └── jet design sources
│       ├── sim/         # jet and glue testbenches, vectors, export report
│       ├── test/run_jet_fcnn_sim.tcl
│       ├── test/run_axi_glue_sim.tcl
│       └── vivado/build_ml_pitaya_jet_fcc_project.tcl
└── test/
    ├── build.sh
    ├── build_project.tcl
    ├── bitstream.sh
    └── simulate.sh
```

Each exercise keeps generated outputs under its own `artifacts/`, `build/`,
`logs/`, and `vivado/` directories, so an exercise can be copied or committed
without collecting outputs from the other exercises.
# Quickstart Guide
## Environment Setup
Make sure you have Python 3.11, Jupyter Notebook, and a virtual environment set up:
```Bash
# Create the environment
python3 -m venv installations/python_envs/ml_fpga_env
# Activate the environment
source installations/python_envs/ml_fpga_env/bin/activate
# Install required Python packages
pip install -r requirements.txt
```
## Step-by-Step Execution Workflow
Follow the numbered scripts in sequence to move from raw data to hardware inference:
1. Step 1: Download the Data
Downloads and extracts the particle jet classification dataset into scripts/dataset/.
```Bash
python scripts/1_fetch_data.py
```
2. Step 2: Train the Quantized Model
Trains a 5-class particle classifier using Quantization-Aware Training (QAT). This compresses the model so it can fit on small FPGA chips.
```Bash
python scripts/2_train_model.py
Output: Saves `scripts/models/hgq_jet_model.keras`.
```
3. Step 3: Convert Model to FPGA C++ (hls4ml)
Converts the trained Keras model into high-level synthesis (HLS) C++ code and runs software C-simulation. The script uses the `Vitis` backend at 100 MHz; the retired `Vivado` backend needs `vivado_hls`, which Vivado 2025.2 no longer ships.
```Bash
python scripts/3_convert_model.py
Output: Generates the `scripts/models/hgq_jet_model_hls_pitaya/` project folder.
```
To rebuild the exported IP, open that folder in Vitis HLS (2022.2 or newer) or call
`hls_model.build(csim=True, synth=True, export=True)` with `vitis_hls` on `PATH`.

4. Step 4: Generate Hardware Test Samples
Generates a small synthetic dataset (X_jets.npy and y_jets.npy) in `scripts/dataset/` for quick hardware smoke tests.
```Bash
python scripts/4_data_generator.py
```
5. Step 5: Vivado FPGA Synthesis & Bitstream Generation
Once the HLS code is exported, build the complete hardware platform using AMD Vivado:
```Bash
#1. Source Vivado tools environment (adjust path as needed)
source /opt/Xilinx/Vivado/2025.2/settings64.sh
# 2. Stay in the repository root
# 3. Create the exercise project, then synthesize, implement, and write the bitstream
bash test/build.sh quantization
bash test/bitstream.sh quantization
```
The project creation TCL lives in the exercise's `vivado/` directory; the shared
build TCL is `test/build_project.tcl`. The Part 1 block design runs the HLS IP
and all AXI GPIO registers from a 100 MHz `FCLK_CLK0`.

6. Step 6: Configure your FPGA and Run Inference on the Red Pitaya
Copy the generated bitstream, X_jets.npy, and 5_Jet_scanner.py to your Red Pitaya board over SSH/SCP, then run:
```Bash
#To Access the Pitaya
ssh -o PubkeyAuthentication=no root@rp-XXXXXX.local
passwort: root             
python3 5_Jet_scanner.py --input dataset/X_jets.npy --index 42
What happens:
a. The script loads row 42 and converts the 16 features into signed 13-bit fixed-point fields (`ap_fixed<13,10>`, 3 fractional bits), then packs them into the 208-bit AXI GPIO input vector. The five outputs are decoded as signed 20-bit fields (`ap_fixed<20,10>`, 10 fractional bits).
b. Writes packed features directly into physical FPGA registers via /dev/mem.
c. Reads raw output logits from the hardware registers and prints the predicted particle classification in real time!
```

---

## Part 2: Fully Connected Neural Networks on FPGA (RTL)

The second part implements fully connected networks **neuron by neuron** in
plain Verilog instead of HLS. Both examples use a 16-bit Q7.9 datapath with
ReLU hidden layers, a linear output layer, per-neuron weight memories, a layer
sequencer, and a self-checking testbench.

### MNIST example

The MNIST network is `784 -> 16 -> 16 -> 10`.

```bash
# 1. Download MNIST and train the float model
python scripts/6_fetch_mnist.py
python scripts/7_train_mnist_fcnn.py --epochs 20

# 2. Quantize, generate the per-neuron .mem files and RTL wrappers
python scripts/8_export_fcnn_rtl.py --frac-bits 9

# 3. Run the bit-exact RTL testbench
bash test/simulate.sh 2-1-mnist-fcnn
# Expected: "All 20 samples passed."
```

### Jet-tagging example

The jet model classifies a 16-feature particle jet into five classes
(`g, q, t, w, z`). The float topology is `16 -> 64 -> 32 -> 32 -> 5`. A fully
parallel implementation would need 133 multipliers, which exceeds the 80 DSPs
on the Zynq-7010. The RTL therefore instantiates `16, 16, 16, 5` physical
neuron lanes and evaluates each layer in `4, 2, 2, 1` passes, for a total of 53
multipliers. The per-feature input shifts are `[0 x14, 4, 2]`.

```bash
# 1. Train the float jet model and print the per-feature shifts
python scripts/10_train_jet_fcnn.py

# 2. Quantize, generate the lane memories and RTL wrappers, and write vectors
python scripts/11_export_jet_fcnn_rtl.py --frac-bits 9

# 3. Run the bit-exact lane-reuse testbench
bash test/simulate.sh 2-2-jet-fcnn
# Expected: "All 20 samples passed."
```

The AXI GPIO control/status glue has its own testbench. It checks the register
bit order (`done` in bit 0, `busy` in bit 1), the latched done flag, and the
one-clock start/valid pulses:

```bash
bash test/simulate.sh axi-glue-2-1
bash test/simulate.sh axi-glue-2-2
# Expected: "SIMULATION_PASS axi-glue-2-1" and "SIMULATION_PASS axi-glue-2-2"
```

Reference results: float test accuracy `75.03 %`, Q7.9 test accuracy `75.06 %`,
20/20 bit-exact samples, and 361 clocks end-to-end (3.61 µs at 100 MHz).

### Building the Projects

```bash
# From the repository root
bash test/build.sh quantization # Create the quantization project
bash test/build.sh 2-1-mnist-fcnn # Create the MNIST project with RTL, weight/bias memories, and the PS-controlled design
bash test/build.sh 2-2-jet-fcnn # Create the jet project with lane-reuse RTL and 106 memories

bash test/bitstream.sh quantization # Synthesize, implement, and write the bitstream
bash test/bitstream.sh 2-1-mnist-fcnn
bash test/bitstream.sh 2-2-jet-fcnn
```

Project creation scripts are `vivado/build_ml_pitaya_*_project.tcl` inside each
exercise. Synthesis, implementation, and bitstream generation use the shared
`test/build_project.tcl` driver.
### PS AXI Register Map

Both block designs use the same base address `0x40000000` and a 64 KiB window
per register block. The control register packs the input stream and the
start/valid toggles:

| Address | Register | Description |
|---|---|---|
| `0x40000000` | Control/input | `[15:0]` input feature, `[16]` x-valid toggle, `[17]` start toggle |
| `0x40010000` | Status | `[0]` done (latched until the next start), `[1]` busy |
| `0x40020000` | Logits 0 | `[15:0]` output 0, `[31:16]` output 1 |
| `0x40030000` | Logits 1 | `[15:0]` output 2, `[31:16]` output 3 |
| `0x40040000` | Logits 2 | `[15:0]` output 4; `[31:16]` output 5 (MNIST only) |
| `0x40050000` | Logits 3 | MNIST outputs 6 and 7 |
| `0x40060000` | Logits 4 | MNIST outputs 8 and 9 |

The MNIST design uses five logit words (10 outputs); the jet design uses three
words (5 outputs), with the last jet word carrying one valid output in its low
half. Each write to the control register with the x-valid bit
toggled produces a one-clock `x_valid` pulse in hardware, and each start-bit
toggle produces a one-clock `start` pulse. The glue logic is in
`2-1-mnist-fcnn/sources/axi_gpio_glue.v` and
`2-2-jet-fcnn/sources/axi_gpio_glue.v`.

Run the exported test vectors directly on the Red Pitaya processing system:

```bash
python3 scripts/13_run_fcnn_axi.py --model mnist --index 0
python3 scripts/13_run_fcnn_axi.py --model jet --index 0
```
