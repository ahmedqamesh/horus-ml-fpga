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
│   ├── 4.data_generator.py  # Generates custom test samples (X_jets.npy, y_jets.npy)
│   ├── 5_Jet_scanner.py     # Hardware driver script (runs on Red Pitaya /dev/mem)
│   ├── 6_fetch_mnist.py     # Part 2: download and cache the MNIST dataset
│   ├── 7_train_mnist_fcnn.py# Part 2: train the 784-16-16-10 FCNN
│   ├── 8_export_fcnn_rtl.py # Part 2: quantize and generate RTL memories/tests
│   ├── 9_run_fcnn_sim.sh    # Part 2: MNIST Icarus Verilog testbench
│   ├── 10_train_jet_fcnn.py # Part 2: train the 16-64-32-32-5 jet model
│   ├── 11_export_jet_fcnn_rtl.py # Part 2: quantize and generate jet RTL
│   ├── 12_run_jet_fcnn_sim.sh    # Part 2: jet Icarus Verilog testbench
│   ├── dataset/             # Storage folder for downloaded datasets
│   ├── models/              # Saved Keras models and training metrics
│   └── pitaya_hls_hgq_jet_model/ # Generated HLS C++ firmware directory
├── sources/                 # Hardware source files (RTL, block designs, IP cores)
│   ├── bd/ml_pitaya_quantization_bd.bd  # Part 1: quantization block design
│   ├── bd/ml_pitaya_quantization_bd.tcl # Part 1: BD recreation script
│   ├── bd/fcc_block_designs.tcl         # Part 2: MNIST teaching block designs
│   ├── bd/jet_block_designs.tcl         # Part 2: jet teaching block designs
│   ├── rtl/fcnn/            # Part 2: MNIST neuron, sequencer, layers, memories
│   ├── rtl/jet_fcnn/        # Part 2: jet lane, pass controller, generated layers
│   ├── sim/fcnn/            # Part 2: MNIST testbench, vectors, export report
│   └── sim/jet_fcnn/        # Part 2: jet testbench, vectors, export report
└── vivado/
    ├── build_ml_pitaya_quantization.tcl # Part 1: quantization/bitstream project
    ├── build_ml_pitaya_fcc.tcl          # Part 2: MNIST project and synthesis
    └── build_ml_pitaya_jet_fcc.tcl      # Part 2: jet project and synthesis
```
# Quickstart Guide
## Environment Setup
Make sure you have Python 3.12, Jupyter Notebook, and a virtual environment set up:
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
Output: Saves hgq_jet_model.keras
```
3. Step 3: Convert Model to FPGA C++ (hls4ml)
Converts the trained Keras model into high-level synthesis (HLS) C++ code and runs software C-simulation.
```Bash
python scripts/3_convert_model.py
Output: Generates the pitaya_hls_hgq_jet_model/ project folder.
```
4. Step 4: Generate Hardware Test Samples
Extracts clean test samples from the dataset and packages them into standard NumPy arrays (X_jets.npy and y_jets.npy) to feed into the hardware.
```Bash
python scripts/4_data_generator.py
```
5. Step 5: Vivado FPGA Synthesis & Bitstream Generation
Once the HLS code is exported, build the complete hardware platform using AMD Vivado:
```Bash
#1. Source Vivado tools environment (adjust path as needed)
source /Xilinx/Vivado/2025.2/settings64.sh
# 2. Go to the vivado directory
cd vivado
# 3. Launch Vivado and build project from TCL script
vivado -mode batch -source build_ml_pitaya_quantization.tcl
```

5. Configure your FPGA with the bitstream file
6. Step 6: Run Inference on Red Pitaya Board
Copy the generated bitstream, X_jets.npy, and 5_Jet_scanner.py to your Red Pitaya board over SSH/SCP, then run:
```Bash
#To Access the Pitaya
ssh -o PubkeyAuthentication=no root@rp-XXXXXX.local
passwort: root             
python3 5_Jet_scanner.py --input dataset/X_jets.npy --index 42
What happens:
a. The script loads row 42 from the dataset then converts feature floats into 16-bit fixed-point format (`ap_fixed<16,6>`).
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

Reference results: float test accuracy `75.03 %`, Q7.9 test accuracy `75.06 %`,
20/20 bit-exact samples, and 361 clocks end-to-end (3.61 µs at 100 MHz).

### Vivado 2025.2 Projects

```bash
# From the repository root
vivado -mode batch -source vivado/build_ml_pitaya_fcc.tcl
vivado -mode batch -source vivado/build_ml_pitaya_jet_fcc.tcl
```

The first creates `vivado/ml_pitaya_fcc/ml_pitaya_fcc.xpr`, adds the MNIST RTL
and all 84 weight/bias memories, and runs synthesis. The second creates
`vivado/ml_pitaya_jet_fcc/ml_pitaya_jet_fcc.xpr`, adds the jet lane RTL and 106
memories, and runs synthesis. Reports are written to `sources/rtl/fcnn/` and
`sources/rtl/jet_fcnn/`. Add `-tclargs --impl` only after adding board pin
constraints or an AXI wrapper.

Each project creates a teaching block design by default:

- MNIST: `fcnn_top_bd`, containing expandable layers and neuron instances
- Jet: `jet_top_bd`, containing expandable layer and neuron-lane hierarchies

The block-design Tcl scripts live under `sources/bd/`; the scripts that create
and synthesize the projects remain under `vivado/`.

Open the `.xpr` file in the Vivado GUI and expand **IP Integrator** to inspect
the MNIST or Jet network hierarchies. Add
`-tclargs --no-bd` to skip the block designs for a faster synthesis-only run,
`-tclargs --bd-top` to synthesize the generated block-design wrapper instead
of the plain-RTL top, or `-tclargs --no-synth` to create and validate the
project without launching synthesis.

Reference MNIST synthesis on `xc7z010clg400-1` with a 100 MHz constraint:

| Resource | Result |
|---|---|
| DSP48E1 | 42 / 80 |
| RAMB18 | 17 |
| LUT | 6,846 |
| FF | 4,068 |
| Timing | +0.275 ns WNS (synthesis estimate) |
| End-to-end latency | 1,607 clocks (16.1 µs at 100 MHz) |

Training reference: `95.39 %` float test accuracy and `95.41 %` with the Q7.9
fixed-point model. The testbench compares all ten logits bit-for-bit against
the Python golden model; all 20 exported samples pass.

Reference jet synthesis:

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

The full derivation, fixed-point analysis, design thumb rules, RTL walkthrough,
lane-reuse case study, and exercises are in
`doc/fpga_ml_advanced_course/chapters/fcnn_fpga.tex`.

### Building the Course PDF

```bash
cd doc/fpga_ml_advanced_course
latexmk -pdf main.tex
makeglossaries main
latexmk -pdf main.tex
```

The generated PDF is `doc/fpga_ml_advanced_course/main.pdf`. It includes the
fixed-point derivation, the MNIST walkthrough, the jet lane-reuse case study,
and the exercises.
