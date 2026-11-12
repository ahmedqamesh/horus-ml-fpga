# About The Project
The repo includes several packages, specially made for educational purposes.
### Instructions:
# Machine Learning to FPGA Acceleration (hls4ml)

![Project Architecture Pipeline](https://github.com/ahmedqamesh/horus-ml-fpga/blob/main/.assets/images/overview.jpg)

> **What is this project about?**  
> High-energy physics experiments produce vast amounts of data every second. This project demonstrates how to take a **Machine Learning model** (trained to identify subatomic particle "jets"), compress it (**Quantization-Aware Training**), convert it to hardware description code via **hls4ml**, and run ultra-fast inference on a **Red Pitaya FPGA**.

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
├── steps.txt                # Quick command cheat-sheet
├── scripts/
│   ├── 1_fetch_data.py      # Downloads raw particle jet dataset from CERN open data
│   ├── 2_train_model.py     # Trains a quantized Neural Network (HGQ2) in Keras/TensorFlow
│   ├── 3_convert_model.py   # Translates Keras model into C++ FPGA code via hls4ml
│   ├── 4.data_generator.py  # Generates custom test samples (X_jets.npy, y_jets.npy)
│   ├── 5.Jet_scanner_pitaya.py # Hardware driver script (runs on Red Pitaya /dev/mem)
│   ├── dataset/             # Storage folder for downloaded datasets
│   ├── hgq_jet_model.keras  # Saved trained quantized Keras model
│   └── pitaya_hls_hgq_jet_model/ # Generated HLS C++ firmware directory
├── sources/                 # Hardware source files (RTL, block designs, IP cores)
└── vivado/
    ├── horus-ml-pitaya/     # Vivado project folder
    └── horus-ml-pitaya_build.tcl  # TCL build script to recreate Vivado block design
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
vivado -mode batch -source horus-ml-pitaya_build.tcl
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
