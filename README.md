# About The Project
The repo includes several packages, specially made for educational purposes.
### Instructions:
# Machine Learning to FPGA Acceleration (hls4ml)

![Project Architecture Pipeline](https://github.com/ahmedqamesh/horus-ml-fpga/blob/main/.assets/images/overview.jpg)

> **What is this project about?**  
> High-energy physics experiments produce vast amounts of data every second. This project demonstrates how to take a **Machine Learning model** (trained to identify subatomic particle "jets"), compress it (**Quantization-Aware Training**), convert it to hardware description code via **hls4ml**, and run ultra-fast inference on a **Red Pitaya FPGA**.
>
> The second part goes one level deeper: it implements fully connected neural
> networks **neuron by neuron** in plain Verilog, including fixed-point
> arithmetic, per-neuron weight memories, layer sequencers, bit-exact
> verification, and a Vivado 2025.2 synthesis flow. Two examples are provided:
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
├── sources/                 # Hardware source files (RTL, block designs, IP cores)
│   ├── bd/ml_pitaya_quantization_bd.bd  # Part 1: quantization block design
│   ├── bd/ml_pitaya_quantization_bd.tcl # Part 1: BD recreation script
│   ├── bd/fcc_block_designs.tcl         # Part 2: PS-controlled MNIST block design
│   ├── bd/jet_block_designs.tcl         # Part 2: PS-controlled jet block design
│   ├── rtl/common/          # Part 2: AXI GPIO control/status glue
│   ├── rtl/fcnn/            # Part 2: MNIST neuron, sequencer, layers, memories
│   ├── rtl/jet_fcnn/        # Part 2: jet lane, pass controller, generated layers
│   ├── sim/fcnn/            # Part 2: MNIST testbench, vectors, export report
│   ├── sim/jet_fcnn/        # Part 2: jet testbench, vectors, export report
│   └── sim/common/          # Part 2: AXI GPIO glue testbench
└── vivado/
    ├── build_ml_pitaya_quantization.tcl # Part 1: quantization/bitstream project
    ├── build_ml_pitaya_fcc.tcl          # Part 2: MNIST PS project and synthesis
    └── build_ml_pitaya_jet_fcc.tcl      # Part 2: jet PS project and synthesis
```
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
# 2. Go to the vivado directory
cd vivado
# 3. Launch Vivado and build project from TCL script
vivado -mode batch -source build_ml_pitaya_quantization.tcl
```
The Part 1 block design runs the HLS IP and all AXI GPIO registers from a 100 MHz `FCLK_CLK0`. The bitstream is written to `vivado/ml_pitaya_quantization/ml_pitaya_quantization.runs/impl_1/pitaya_ml_bd_wrapper.bit`. The reference implementation closes at `+0.821 ns` WNS and `+0.015 ns` WHS; reports are in `sources/rtl/pitaya_ml_bd_impl_timing.rpt` and `sources/rtl/pitaya_ml_bd_impl_utilization.rpt`.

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
bash scripts/9_run_fcnn_sim.sh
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
bash scripts/12_run_jet_fcnn_sim.sh
# Expected: "All 20 samples passed."
```

The AXI GPIO control/status glue has its own testbench. It checks the register
bit order (`done` in bit 0, `busy` in bit 1), the latched done flag, and the
one-clock start/valid pulses:

```bash
iverilog -g2012 -o /tmp/axi_gpio_glue_tb.vvp \
  sources/rtl/common/axi_gpio_glue.v sources/sim/common/axi_gpio_glue_tb.v
vvp /tmp/axi_gpio_glue_tb.vvp
# Expected: "axi_gpio_glue_tb: PASS"
```

Reference results: float test accuracy `75.03 %`, Q7.9 test accuracy `75.06 %`,
20/20 bit-exact samples, and 361 clocks end-to-end (3.61 µs at 100 MHz).

### Vivado 2025.2 Projects

```bash
# From the repository root
vivado -mode batch -source vivado/build_ml_pitaya_fcc.tcl
vivado -mode batch -source vivado/build_ml_pitaya_jet_fcc.tcl
```

The first creates `vivado/ml_pitaya_fcc/ml_pitaya_fcc.xpr`, adds the MNIST RTL
and all 84 weight/bias memories, and synthesizes the PS-controlled
`fcnn_top_bd_wrapper`. The second creates
`vivado/ml_pitaya_jet_fcc/ml_pitaya_jet_fcc.xpr`, adds the jet lane RTL and 106
memories, and synthesizes `jet_top_bd_wrapper`. Reports are written to
`sources/rtl/fcnn/` and `sources/rtl/jet_fcnn/`.

Each project creates a PS-controlled block design by default:

- MNIST: `fcnn_top_bd`, with the Zynq PS, AXI SmartConnect, AXI GPIO registers,
  and expandable layer/neuron hierarchies
- Jet: `jet_top_bd`, with the Zynq PS, AXI SmartConnect, AXI GPIO registers,
  and expandable layer/neuron-lane hierarchies

The synthesized top exposes only the Zynq `DDR` and `FIXED_IO` pins. The FCNN
`start`/`x_valid`/`logits` signals stay inside the block design and are
reached from software through AXI-Lite. The block-design Tcl scripts live under
`sources/bd/`; the scripts that create and synthesize the projects remain under
`vivado/`.

Open the `.xpr` file in the Vivado GUI and expand **IP Integrator** to inspect
the Zynq, AXI, and neural-network hierarchies. Add `-tclargs --impl` to run
implementation and generate a bitstream with the default PS design. Add
`-tclargs --no-bd` to skip the block design and synthesize the plain-RTL top
for a standalone resource report, `-tclargs --rtl-top` to create the PS block
design but keep the plain-RTL top, or `-tclargs --no-synth` to create and
validate the project without launching synthesis.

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
`sources/rtl/common/axi_gpio_glue.v`.

Run the exported test vectors directly on the Red Pitaya processing system:

```bash
python3 scripts/13_run_fcnn_axi.py --model mnist --index 0
python3 scripts/13_run_fcnn_axi.py --model jet --index 0
```

Plain-RTL (`--no-bd`) reference synthesis for MNIST on `xc7z010clg400-1` with a 100 MHz constraint:

| Resource | Result |
|---|---|
| DSP48E1 | 42 / 80 |
| RAMB18 | 17 |
| LUT | 6,578 |
| FF | 5,790 |
| Timing | +1.946 ns WNS (synthesis estimate) |
| End-to-end latency | 1,610 clocks (16.1 µs at 100 MHz) |

The PS-controlled implementation closes timing at `+1.054 ns` WNS and
`+0.009 ns` WHS at 100 MHz.

Training reference: `95.39 %` float test accuracy and `95.41 %` with the Q7.9
fixed-point model. The testbench compares all ten logits bit-for-bit against
the Python golden model; all 20 exported samples pass.

Plain-RTL (`--no-bd`) reference synthesis for jet:

| Resource | Result |
|---|---|
| DSP48E1 | 53 / 80 |
| RAMB18 | 0 |
| LUT | 8,945 |
| FF | 13,047 |
| Timing | +1.946 ns WNS (synthesis estimate) |
| End-to-end latency | 361 clocks (3.61 µs at 100 MHz) |

The jet design registers the final accumulator sum before the activation
stage. That extra pipeline stage took the latency from 352 to 361 clocks and
moved timing from `-0.149 ns` to `+1.946 ns` at 100 MHz.