{\rtf1\ansi\ansicpg1252\cocoartf2761
\cocoatextscaling0\cocoaplatform0{\fonttbl\f0\fswiss\fcharset0 Helvetica;}
{\colortbl;\red255\green255\blue255;}
{\*\expandedcolortbl;;}
\paperw11900\paperh16840\margl1440\margr1440\vieww11520\viewh8400\viewkind0
\pard\tx720\tx1440\tx2160\tx2880\tx3600\tx4320\tx5040\tx5760\tx6480\tx7200\tx7920\tx8640\pardirnatural\partightenfactor0

\f0\fs24 \cf0 # Robustness Asymmetry under Edge Failures\
\
MATLAB source code accompanying the manuscript:\
\
**"Robustness Asymmetry under Edge Failures: A Unified Framework Based on Structural Controllability and Power Domination"**\
\
## Requirements\
\
- MATLAB R2021b or later\
- No additional toolboxes are required.\
\
## Repository Structure\
\
```\
src/\
    Main simulation code\
    Plotting scripts\
    Supporting MATLAB functions\
\
PDS_Validation/\
    Validation scripts for the power domination implementation\
```\
\
## Running the Code\
\
### Step 1\
\
Run\
\
```matlab\
main_robust_PDS_ER\
```\
\
This performs the simulations and automatically generates:\
\
```\
data/Network_results.xlsx\
```\
\
### Step 2\
\
Run\
\
```matlab\
plot_results_from_excel\
```\
\
This reproduces the figures reported in the manuscript and automatically saves the generated figures in the `figures` directory.\
\
**Note:** Output files, including `data/Network_results.xlsx` and the generated figures (`figures/`), are created automatically during execution and are therefore not included in this repository.\
\
## Validation\
\
To validate the implementation of the power domination algorithm, run\
\
```matlab\
run_validation\
```\
\
inside the `PDS_Validation` folder.\
\
## Citation\
\
If you use this code, please cite the corresponding manuscript.}