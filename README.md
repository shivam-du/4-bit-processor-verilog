# Single-cycle 4-bit processor in Verilog

A five-instruction program shows how a processor fetches an instruction, reads two registers, computes a result and writes it back on the next rising edge. The datapath connects seven [RTL modules](src/) and has four 4-bit registers and a 16-address instruction ROM.

[Project report](report/Project_Report_4_bit_Processor.pdf) · [Testbenches](testbench/) · [Schematics and waveforms](images/)

![Processor datapath](images/cpu_datapath_detailed_flowchart.png)

## Trace the demo program

The [system testbench](testbench/processor_4bit_tb.v) preloads R0–R3 with 5, 2, 3 and 1 after reset. Each instruction encodes the opcode in bits 7–4, destination in 3–2 and source in 1–0.

| PC | Byte | Instruction | Expected R0 |
|---|---|---|---|
| 0 | 0x51 | MOV R0, R1 | 2 |
| 1 | 0x02 | ADD R0, R2 | 5 |
| 2 | 0x13 | SUB R0, R3 | 4 |
| 3 | 0x60 | INC R0 | 5 |
| 4 | 0xF0 | HLT | 5, with PC held at 4 |

The [control unit](src/control_unit.v) also supports AND, OR, XOR, DEC and NOT. Unused ROM addresses return 0x00, which decodes as ADD R0, R0.

## Run the simulation

From the repository root with Icarus Verilog installed, run

```sh
iverilog -g2012 -s processor_4bit_tb -o cpu.vvp src/*.v testbench/processor_4bit_tb.v
vvp cpu.vvp
```

The bench finishes without an automatic verdict. In Vivado, select **processor_4bit_tb** as the simulation top and inspect `DUT.pc`, `DUT.instruction` and `DUT.RF.registers[0]` after each edge. The [saved waveform](images/processor_waveform.png) provides a reference.

The processor exposes only clock and reset. The preload is simulation-only. Hardware evaluation would require observable outputs and a way to initialize operands.

[Shivam Chaurasiya](https://github.com/shivam-du) · [MIT license](LICENSE)
