# Serial-Input Primitive CPU (Verilog)

A primitive 8-bit data, 12-bit instruction CPU implemented in **Verilog HDL** as a Logic Circuits course project. Unlike parallel-bus designs, this processor receives instructions serially (1 bit per clock cycle) and executes one instruction every 12 clock cycles.

## Architecture Overview

The processor consists of three core hardware modules connected inside the top-level `CPU` module:

1. **Serial-to-Parallel Converter (`src/SerToPar.v`)**  
   Shifts incoming 1-bit serial data into a 12-bit instruction register over 12 clock cycles.

2. **ALU & Register File (`src/ALU.v`)**  
   Contains 16 general-purpose 8-bit registers (`R[0]`–`R[15]`) and executes arithmetic, logical, shift, and data-movement operations.

3. **256-Byte 2D Memory (`src/Memory.v`)**  
   A byte-addressable 256-byte memory organized as a 2D array, controlled by active-low `CE`, `OE`, and `WE` signals decoded from the 4-bit opcode.

## Instruction Set Architecture (ISA)

Each instruction is **12 bits** wide, starting with a **4-bit Opcode**.

### R-Type

Instruction format:

`Opcode[11:8] | Operand1[7:4] | Operand2[3:0]`

| Opcode | Operation | Description |
| :--- | :--- | :--- |
| `0000` | `ADD` | `R[op1] = R[op1] + R[op2]` |
| `0001` | `SUB` | `R[op1] = R[op1] - R[op2]` |
| `0010` | `MUL` | 16-bit product: `R[1] = result[7:0]`, `R[2] = result[15:8]` |
| `0011` | `AND` | `R[op1] = R[op1] & R[op2]` |
| `0100` | `OR` | `R[op1] = R[op1] \| R[op2]` |
| `0101` | `XOR` | `R[op1] = R[op1] ^ R[op2]` |
| `0110` | `MOV` | `R[op1] = R[op2]` |
| `0111` | `MOVI` | `R[op1] = op2` (4-bit immediate) |
| `1000` | `SHL` | `R[op1] = R[op1] << R[op2]` |
| `1001` | `SHR` | `R[op1] = R[op1] >> R[op2]` |

### RM-Type

Instruction format:

`Opcode[11:8] | MemAddress[7:0]`

| Opcode | Operation | Description |
| :--- | :--- | :--- |
| `1010` | `LOAD` | `R[0] = Mem[address]` |
| `1011` | `STORE` | `Mem[address] = R[0]` |

## Project Structure

```text
serial-input-cpu-verilog/
├── src/          # Verilog RTL modules (CPU, ALU, Memory, SerToPar)
├── tb/           # Testbench (CPU_TB_NF.v)
└── docs/         # Project specification and simulation waveforms
```

## Simulation & Waveforms

The project was verified in **EDA Playground** using **Icarus Verilog** and **EPWave**, with the testbench in `tb/CPU_TB_NF.v` and the six sample instructions from the project specification.

The following waveforms document the simulation results:

- `docs/01-reset-and-first-inst.png` — Reset behavior, 12-cycle bit counting (`bit_cnt`), `inst_ready` pulse, and execution of `MOVI R[15], 9`.
- `docs/02-move-and-mul.png` — Execution of `MOV R[0], R[15]` and start of the multiplication instruction.
- `docs/03-multiply-81.png` — Completion of `MUL R[0], R[15]`, producing `81` (`0x51`).
- `docs/04-memory-store-and-load.png` — Memory write (`STORE`), bitwise `AND`, and memory read (`LOAD`) with active-low `ce_n`, `we_n`, and `oe_n` control signals.

## How to Simulate

You can run the testbench using **Icarus Verilog (`iverilog`)**.

Compile the Verilog source files and testbench:

```bash
iverilog -o cpu_sim src/*.v tb/CPU_TB_NF.v
```

Run the simulation:

```bash
vvp cpu_sim
```

## License

This project is licensed under the MIT License.
