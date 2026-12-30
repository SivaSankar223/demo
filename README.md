# demo
# Low Power Edge AI Processor

A lightweight, RTL-level **Edge AI Neural Network Processor** designed in Verilog/SystemVerilog for low-power inference applications. This project implements a complete hardware pipeline—from memory fetching and Multiply-Accumulate (MAC) operations to bias addition and ReLU activation—verified using open-source simulation tools.

---

## Key Features
- **Modular RTL Architecture:** Clean separation of control, memory, and arithmetic datapath units.
- **8-bit Quantized Datapath:** Designed for low-power, area-efficient edge inference.
- **Hardware Activation:** Integrated ReLU (Rectified Linear Unit) block to handle negative outputs in hardware.
- **Verified with Open-Source Tools:** Fully simulated and waveform-verified using Icarus Verilog (`iverilog`), `vvp`, and EDA Playground (EPWave).

---

## Architecture Overview
The processor executes a sequential neural network inference flow coordinated by a dedicated finite state machine (FSM).

| Module | File | Description |
| :--- | :--- | :--- |
| **Control Unit** | `control_unit.sv` | FSM managing execution states, memory read signals, and datapath control. |
| **Input Memory** | `input_memory.sv` | Stores 8-bit input feature values. |
| **Weight Memory** | `weight_memory.sv` | Stores 8-bit neural network weights. |
| **MAC Unit** | `mac_unit.sv` | Performs Multiply-Accumulate operations on inputs and weights. |
| **Bias Adder** | `bias_adder.sv` | Adds the bias value to the accumulated MAC result. |
| **ReLU Unit** | `relu.sv` | Applies the Rectified Linear Unit activation (`max(0, x)`). |

---

## Simulation & Verification

The testbench (`neural_network_processor_tb`) uses a structured `run_test` verification table to validate functionality across multiple edge cases:
- Positive values
- Negative values (verifying ReLU clamping to zero)
- Zero inputs
- Mixed-sign operations
- Maximum 8-bit boundary values

### Running Locally with Icarus Verilog
```bash
# Compile the design and testbench
iverilog -g2012 -o sim.out design.sv testbench.sv

# Run the simulation
vvp sim.out
