# About The Project
The repo includes several packages, specially made for educational purposes.
### Instructions:

## Pre-requisites

Make sure you have **Python 3.12**, **Jupyter Notebook**, and a virtual environment set up.  

```bash
# Build the enviroment
python -m venv installations/python_envs/ml_fpga_env

# Activate the environment
source ../../installations/python_envs/ml_fpga_env/bin/activate

## Pre-requisits
pip install -r requirements.txt
```
.
├── doc
│   └── toolchain-example-project.pdf
├── README.md
├── requirements.txt
├── scripts
│   ├── 1_fetch_data.py
│   ├── 2_train_model.py
│   ├── 3_convert_model.py
│   ├── compile_commands.json
│   ├── dataset
│   ├── hgq_jet_model.keras
│   └── pitaya_hls_hgq_jet_model
├── sources
│   ├── bd
│   ├── components
│   ├── ip_repo
│   ├── rtl
│   └── sim
├── steps.txt
└── vivado
    ├── horus-ml-pitaya
    └── horus-ml-pitaya.tcl 

```

## Running The Scripts

```
# Go to the vivado directory
cd vivado
# open vivado
source 2025.2/Vivado/settings64.sh
vivado
# Build the project
source horus-ml-pitaya.tcl 
```
