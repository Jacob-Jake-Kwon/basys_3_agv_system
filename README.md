# basys_3_agv_system
# 🏎️ 3-Channel IR Line Tracking & Ultrasonic Obstacle Avoidance AGV Controller

An industrial-grade, hardware-efficient **AGV (Automated Guided Vehicle) Control Unit** implemented entirely in synthesizable **Verilog HDL**. This digital architecture integrates real-time physical sensor data processing and hardware-level actuation control loops to drive a differential steering robotic chassis along a line path while proactively managing navigation hazards.

The system is optimized for FPGA deployment (such as the Xilinx Artix-7 on the Digilent Basys 3 development board) operating at a default **100MHz system clock**.

---

## 🚀 Key System Features

* **3-Channel IR Sensor Integration:** Samples synchronous inputs from a 3-axis line tracking array (`ir_left`, `ir_mid`, `ir_right`) into a unified 3-bit status bus. It applies hard-coded edge-recovery and path-correction algorithms for smooth tracking.
* **Ultrasonic Range-Finder Engine:** Implements a hardware driver for an **HC-SR04** sensor. It generates precise $10\mu s$ trigger windows, performs double-stage asynchronous input synchronization for the `echo` line to prevent metastability, and computes real-time distances in centimeters.
* **Proactive Emergency Brake (Safe-Stop):** Instantly overrides the motor control subsystems if a structural obstacle is calculated within **20 cm**, bringing the duty cycles to 0% and cutting off H-bridge conduction paths.
* **Dual-Channel PWM Steering Generator:** Utilizes an optimized internal clock divider and an 8-bit free-running counter to provide dynamic speed adjustment across dual H-Bridge enable lines (`ena`, `enb`).
* **Direct H-Bridge Interface Compatibility:** Directly maps directional logic vectors (`in1` through `in4`) to control standard industrial motor driver modules (e.g., **L298N** or **HW-095**).

---

## 📐 Architecture Block Diagram & Signal Mechanics

The architecture operates with a modular execution scheme divided across three structural hardware regions inside physical silicon:

1.  **Asynchronous Echo Synchronization:** Prevents clock domain boundary violations by piping the external echo pulse through a two-stage shift register.
2.  **PWM Frequency Divider:** Steps down the high-speed system clock to eliminate high-frequency acoustic motor whine and keep driver switching losses minimal.
3.  **Combinational Core & Steering Matrix:** Evaluates path errors and updates individual wheel duty cycles to execute adaptive course adjustments.

---

## 🎛️ Port Mapping (Module I/O Layout)

| Port Name | Direction | Bit Width | Functional Description |
| :--- | :---: | :---: | :--- |
| `clk` | Input | 1 | Master System Clock Input (Assumed 100 MHz) |
| `reset` | Input | 1 | Active-High Synchronous Hardware Reset Switch |
| `ir_left` | Input | 1 | Left Infrared Tracking Sensor Signal |
| `ir_mid` | Input | 1 | Center/Middle Infrared Tracking Sensor Signal |
| `ir_right` | Input | 1 | Right Infrared Tracking Sensor Signal |
| `echo` | Input | 1 | Asynchronous Echo Return Signal from HC-SR04 |
| `trigger` | Output | 1 | $10\mu s$ Periodic Sound Activation Pulse Output |
| `ena` | Output | 1 | Left Motor PWM Speed Profile Modulation Channel |
| `in1` / `in2` | Output | 2 | Left H-Bridge Control Vector Lines (Direction Control) |
| `enb` | Output | 1 | Right Motor PWM Speed Profile Modulation Channel |
| `in3` / `in4` | Output | 2 | Right H-Bridge Control Vector Lines (Direction Control) |

---

## 🧠 Control Logic & Differential Steering Truth Table

When a path obstacle is cleared ($>20\text{ cm}$), the steering matrix decodes the tracking bus status (`{ir_left, ir_mid, ir_right}`) according to the following differential logic profile:

| IR Bus Status | Spatial Alignment | Left Motor Duty | Right Motor Duty | Executed Action |
| :---: | :---: | :---: | :---: | :--- |
| `3'b010` | Completely Aligned | `90 / 255` | `90 / 255` | Balanced Linear Cruise |
| `3'b100` / `3'b110` | Swerved Right (Line Left) | `95 / 255` | `000 / 255` | Hard Counter-Steer Left |
| `3'b001` / `3'b011` | Swerved Left (Line Right) | `000 / 255` | `95 / 255` | Hard Counter-Steer Right |
| `3'b111` | Intersection / Crossroad | `90 / 255` | `90 / 255` | Cautious Forward Search |
| `3'b000` | Track Boundaries Lost | `000 / 255` | `000 / 255` | Full System Standby / Stop |

---

## 🛠️ Deployment & Synthesis Instructions

### 1. Project Creation
* Open your preferred FPGA tool suite (e.g., **Xilinx Vivado** or **Intel Quartus Prime**).
* Create a target design environment mapping to your hardware part number.
* Import `agv_top.v` as a design source.

### 2. Physical Pin Planning (Example Constraints for Basys 3)
Add the structural port definitions inside your physical constraint layout file (`.xdc`):

```xdc
# Master Clock (100MHz)
set_property -dict { PACKAGE_PIN W5   IOSTANDARD LVCMOS33 } [get_ports clk]
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports clk]

# System Reset (Center Button)
set_property -dict { PACKAGE_PIN U18  IOSTANDARD LVCMOS33 } [get_ports reset]

# Pmod Header JA - IR Sensor Module Array
set_property -dict { PACKAGE_PIN A14  IOSTANDARD LVCMOS33 } [get_ports ir_left]
set_property -dict { PACKAGE_PIN A16  IOSTANDARD LVCMOS33 } [get_ports ir_mid]
set_property -dict { PACKAGE_PIN B15  IOSTANDARD LVCMOS33 } [get_ports ir_right]

# Pmod Header JB - Ultrasonic Interface Pins
set_property -dict { PACKAGE_PIN A15  IOSTANDARD LVCMOS33 } [get_ports trigger]
set_property -dict { PACKAGE_PIN A17  IOSTANDARD LVCMOS33 } [get_ports echo]

# Pmod Header JC - Motor Driver Dual H-Bridge Control Lines
set_property -dict { PACKAGE_PIN K17  IOSTANDARD LVCMOS33 } [get_ports ena]
set_property -dict { PACKAGE_PIN M18  IOSTANDARD LVCMOS33 } [get_ports in1]
set_property -dict { PACKAGE_PIN N17  IOSTANDARD LVCMOS33 } [get_ports in2]
set_property -dict { PACKAGE_PIN P18  IOSTANDARD LVCMOS33 } [get_ports enb]
set_property -dict { PACKAGE_PIN L17  IOSTANDARD LVCMOS33 } [get_ports in3]
set_property -dict { PACKAGE_PIN M19  IOSTANDARD LVCMOS33 } [get_ports in4]
