# AXI-Lite Interrupt Controller (RTL → Assertions → Synthesis)

## 📌 Project Overview
This project implements an **AXI-Lite–based programmable interrupt controller**, covering a complete ASIC front-end flow with a strong emphasis on **correctness and verification**.

Unlike a basic peripheral, this project demonstrates:
- AXI-Lite protocol handling
- Multi-source interrupt management
- Assertion-based verification (SystemVerilog Assertions)
- Post-RTL synthesis with reports

This project is designed to complement an APB-based peripheral project and showcase **protocol breadth and verification depth**.

---

## 🎯 Problem Statement
Modern SoCs rely on interrupt controllers to efficiently signal events from peripherals to processors. These controllers must:
- Correctly latch and mask interrupts
- Never lose or generate spurious interrupts
- Be software-programmable via standard buses (AXI-Lite)

This project demonstrates how to design and verify such a block **professionally**, using both simulation and assertions.

---

## 🧱 Architecture Overview

```
AXI-Lite Bus
     |
+---------------------+
| axi_lite_slave_if   |
+---------------------+
            |
            v
+---------------------+
| interrupt_ctrl      |
|                     |
| - INT_STATUS        |
| - INT_ENABLE        |
| - INT_CLEAR         |
| - INT_FORCE         |
+---------------------+
            |
            v
         irq_out
```

---

## 🧾 Register Map

| Offset | Register | Access | Description |
|------|---------|--------|-------------|
| 0x00 | INT_STATUS | R | Pending interrupts |
| 0x04 | INT_ENABLE | R/W | Interrupt enable mask |
| 0x08 | INT_CLEAR  | W | Clear pending interrupts |
| 0x0C | INT_FORCE  | W | Software force interrupt |

Interrupt width: **4 sources (`irq_in[3:0]`)**

Interrupt output logic:
```
irq_out = |(INT_STATUS & INT_ENABLE)
```

---

## ⚙️ Tools & Technologies

| Stage | Tool |
|-----|------|
| RTL Design | SystemVerilog |
| Simulation | Icarus Verilog |
| Waveforms | GTKWave |
| Assertions | SystemVerilog Assertions (SVA) |
| Synthesis | Yosys |
| OS | Ubuntu (WSL2) |

All tools used are **open-source** and industry-relevant.

---

## 📁 Repository Structure

```
axi-interrupt-controller/
├── rtl/
│   ├── axi_lite_slave_if.sv
│   ├── interrupt_ctrl.sv
│   └── axi_irq_top.sv
├── tb/
│   └── axi_irq_tb.sv
├── formal/
│   └── axi_irq_assertions.sv
├── sim/
│   ├── axi_irq_wave.vcd
│   └── axi_irq_sim
├── synth/
│   ├── axi_irq_synth.ys
│   ├── logs/synthesis.log
│   ├── netlist/axi_irq_top_netlist.v
│   └── reports/
│       ├── area.rpt
│       └── timing.rpt
├── docs/
│   └── axi_irq_waveform.png
└── README.md
```

---

## ▶️ How to Run

### 1. Simulation + Assertions
```bash
cd sim
iverilog -g2012 -o axi_irq_sim \
  ../rtl/*.sv ../tb/axi_irq_tb.sv ../formal/axi_irq_assertions.sv
vvp axi_irq_sim
gtkwave axi_irq_wave.vcd
```

### 2. Synthesis
```bash
cd ~/axi-interrupt-controller
yosys -s synth/axi_irq_synth.ys
```

---

## 🔬 Verification Strategy

### Directed Simulation
- AXI-Lite register reads and writes verified
- External interrupts correctly set status bits
- Clear and force registers validated

### Assertion-Based Verification (ABV)
The following properties are formally checked during simulation:
- `irq_out` always equals masked interrupt status
- Interrupts latch until explicitly cleared
- No spurious interrupt when all interrupts are disabled

Assertions run continuously and terminate simulation on violation.

---

## 📊 Synthesis Results

- Technology-independent RTL synthesis completed
- Gate-level netlist generated
- Area and timing summaries available under `synth/reports/`

> Note: No foundry liberty file was used; timing is relative.

---

## 🧠 Key Learning Outcomes

- AXI-Lite protocol fundamentals
- Interrupt controller design principles
- Register-mapped IP development
- Assertion-based verification methodology
- RTL-to-netlist synthesis flow

---

## 💼 Resume-Ready Description

> Designed and verified an AXI-Lite–based interrupt controller with programmable masking and software-controlled interrupts. Implemented assertion-based verification using SystemVerilog Assertions to prove correctness properties, and completed post-RTL synthesis with area and timing analysis using Yosys.

---

## 📌 Project Status

**Status:** ✅ Complete

This project is suitable for **junior ASIC / RTL / verification engineer interviews**.

---

*Author: Atharva*

