# ADEL on SKY130

This flow builds the standalone ADEL core from [`adel.sv`](../adel.sv), the
same RTL documented by the main repo. The top module takes a 16-bit
instruction and exposes an 8-bit program counter. Instruction ROM, simulator
peripherals, and chip I/O pads are outside this block.

The flow is adapted from [Lawrence Quizon's SKY130 ADEL demo](https://github.com/Lawrence-lugs/sky130_analog_digital_flow_demo/tree/b7c454fa1318df918da46455917c3442f9141bbc/adel_proc).
That snapshot's default RTL uses an older branch encoding, so use the current
repo's [ISA table](../README.md#complete-instruction-set) for programs and
instruction words. The upstream RTL variants, assembler, testbench, and
layout screenshots remain available at the linked snapshot. Its screenshots
illustrate that run, not a run of the current core.

## Run from the repository root

1. Run `make test` with Icarus Verilog (`iverilog` and `vvp`). The test checks
   asynchronous reset, both ALU operand forms, signed branch conditions, and
   PC wraparound. Run `make sim` to trace the [sample program](examples/sum.hex);
   it finishes with `R1=0a`, `R2=00`, and `PC=05`. For your own program, use
   `make sim PROGRAM=path/to/program.hex WORDS=6 CYCLES=16`, setting `WORDS`
   to the actual number of 16-bit hex words. The runner loads contiguous words
   starting at PC 0. It stops with an error if execution reaches an unprogrammed
   address.
2. Run `make synth-check` with Yosys. This checks that the ordinary Verilog
   frontend can synthesize the shared RTL without a SystemVerilog plugin.
3. In an [OpenLane 2](https://openlane2.readthedocs.io/en/latest/) environment
   with the SKY130 PDK, run `make layout`. The command selects `sky130A` and
   uses [`openlane.json`](../openlane.json). It retains the demo's 10 ns
   clock **target** and 0.5 floorplan aspect ratio; the target is not a
   claim about timing closure.

OpenLane places each run under `runs/`. Review the run's final artifacts
(e.g., netlist, DEF and GDS) and timing, DRC, and LVS reports before drawing
conclusions. The RTL test and generic synthesis check do not validate
physical signoff.
