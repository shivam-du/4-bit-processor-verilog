# Single-cycle 4-bit processor in Verilog

![HDL:Verilog](https://img.shields.io/badge/HDL-Verilog-125C83) ![Datapath:4 bit](https://img.shields.io/badge/Datapath-4%20bit-08776B) ![ISA:8 bit](https://img.shields.io/badge/ISA-8%20bit-63499E) ![Simulation:Icarus Verilog](https://img.shields.io/badge/Simulation-Icarus%20Verilog-9C542A)

A five-instruction program shows how a processor fetches an instruction, reads two registers, computes a result and writes it back on the next rising edge. The datapath connects seven [RTL modules](src/) and has four 4-bit registers and a 16-address instruction ROM.

[Project report](report/Project_Report_4_bit_Processor.pdf) · [Testbenches](testbench/) · [Schematics and waveforms](images/)

![Processor datapath](images/cpu_datapath_detailed_flowchart.png)

[Datapath and instruction cycle](#datapath-and-instruction-cycle) · [Instruction set](#instruction-set) · [Trace the demo program](#trace-the-demo-program) · [Run the simulation](#run-the-simulation) · [Design gallery](#design-gallery) · [Further verification](#further-verification)

## Datapath and instruction cycle

The [program counter](src/program_counter.v) selects one of 16 addresses. The [ROM](src/instruction_memory.v) returns an instruction combinationally. The [decoder](src/instruction_decoder.v) splits it into three fields, and the [control unit](src/control_unit.v) decides whether the next rising edge advances the PC and writes a result.

![Fetch, decode, execute and write-back within one clock cycle](images/cpu_instruction_cycle_flowchart.png)

The four steps above are logical operations within one clock period. There are no pipeline registers between them. The [register file](src/register_file.v) supplies two asynchronous reads. The first read selects Rd, so the same register serves as an input and the destination. The second selects Rs. On the active edge, the register file captures the [ALU result](src/alu.v) if write-back is enabled.

<details>
<summary>Explore the program counter, ROM, decoder and control logic</summary>

![program counter flowchart](images/program_counter_flowchart.png)

![instruction memory flowchart](images/instruction_memory_flowchart.png)

![instruction decoder flowchart](images/instruction_decoder_flowchart.png)

![control unit flowchart](images/control_unit_flowchart.png)

</details>

## Instruction set

```text
  7             4 3     2 1     0
 +---------------+-------+-------+
 |    opcode     |  Rd   |  Rs   |
 +---------------+-------+-------+
```

| Opcode | Instruction | Operation |
|--------|------------|-----------|
| 0000 | ADD | Rd ← Rd + Rs |
| 0001 | SUB | Rd ← Rd − Rs |
| 0010 | AND | Rd ← Rd AND Rs |
| 0011 | OR | Rd ← Rd OR Rs |
| 0100 | XOR | Rd ← Rd XOR Rs |
| 0101 | MOV | Rd ← Rs |
| 0110 | INC | Rd ← Rd + 1 |
| 0111 | DEC | Rd ← Rd − 1 |
| 1000 | NOT | Rd ← NOT(Rd) |
| 1001 | NOP | Preserve registers and advance PC |
| 1111 | HLT | Halt Processor Execution |

The low four bits of each arithmetic result go back to the register file. The ALU also produces Carry and Zero internally. For example, adding 15 and 1 returns zero and sets both flags. The processor has no conditional branch that consumes them.

<details>
<summary>Register organization and ALU operation</summary>

![register file 4x4 diagram](images/register_file_4x4_diagram.png)

![alu architecture flowchart](images/alu_architecture_flowchart.png)

![alu rtl](images/alu_rtl.png)

![alu waveform](images/alu_waveform.png)

</details>

## Trace the demo program

The [system testbench](testbench/processor_4bit_tb.v) preloads R0–R3 with 5, 2, 3 and 1 after reset. Each instruction encodes the opcode in bits 7–4, destination in 3–2 and source in 1–0.

| PC | Byte | Instruction | Expected R0 |
|---|---|---|---|
| 0 | 0x51 | MOV R0, R1 | 2 |
| 1 | 0x02 | ADD R0, R2 | 5 |
| 2 | 0x13 | SUB R0, R3 | 4 |
| 3 | 0x60 | INC R0 | 5 |
| 4 | 0xF0 | HLT | 5, with PC held at 4 |

The [control unit](src/control_unit.v) also supports AND, OR, XOR, DEC and NOT. Unused addresses return 0x90, a reserved opcode that disables write-back and advances the PC.

For instruction **0x02**, the opcode selects ADD, Rd selects R0 and Rs selects R2. The preceding MOV has already written 2 to R0. The ALU adds 3 from R2 and the next edge writes 5 back to R0. At HLT both write-back and the PC stop, leaving the result available for inspection.

## Run the simulation

From the repository root with Icarus Verilog installed, run

```sh
iverilog -g2012 -s processor_4bit_tb -o cpu.vvp src/*.v testbench/processor_4bit_tb.v
vvp cpu.vvp
```

The self-checking bench verifies each write-back, holds HLT for several cycles, checks the source registers and restarts without preloading. It prints PASS on success and stops with a fatal error on mismatch or timeout.

The top level exposes **pc**, **rd_data** (the current destination register value) and **halted**. The demo ROM selects R0 throughout. Its simulation-only preload produces R0 = 5 at halt. A cold start clears all registers and reaches R0 = 1 instead.

The [saved waveform](images/processor_waveform.png) and report document the earlier design revision. Synthesis results for this revision have not been measured.

## Design gallery

These Vivado 2025.2 figures show the earlier processor. The current self-checking testbench is the reference for the new output ports and reset checks.

![Earlier Vivado integration schematic](images/processor_rtl.png)

![Earlier processor simulation showing program execution](images/processor_waveform.png)

<details>
<summary>Inspect module-level RTL and waveforms</summary>

![pc rtl](images/pc_rtl.png)

![pc waveform](images/pc_waveform.png)

![instruction memory rtl](images/instruction_memory_rtl.png)

![instruction memory waveform](images/instruction_memory_waveform.png)

![instruction decoder rtl](images/instruction_decoder_rtl.png)

![instruction decoder waveform](images/instruction_decoder_waveform.png)

![cu rtl](images/cu_rtl.png)

![cu waveform](images/cu_waveform.png)

![register rtl](images/register_rtl.png)

![register waveform](images/register_waveform.png)

</details>

## Further verification

The demo covers four data operations and HLT. The [ALU bench](testbench/alu.tb) exercises the remaining operations separately. Include that file explicitly when compiling because its extension is .tb. A useful next test would execute a second ROM program that writes R1–R3 and checks the reserved opcode independently.

[Shivam Chaurasiya](https://github.com/shivam-du) · [MIT license](LICENSE)
