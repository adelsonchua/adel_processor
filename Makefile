IVERILOG ?= iverilog
VVP ?= vvp
YOSYS ?= yosys
OPENLANE ?= openlane
PROGRAM ?= asic/examples/sum.hex
WORDS ?= 6
CYCLES ?= 16

.PHONY: test sim synth-check layout

test:
	@set -eu; out=$$(mktemp -d); trap 'rm -rf "$$out"' EXIT; \
	$(IVERILOG) -g2012 -s tb_adel -o "$$out/sim" adel.sv asic/tb_adel.sv; \
	$(VVP) "$$out/sim"

sim:
	@set -eu; out=$$(mktemp -d); trap 'rm -rf "$$out"' EXIT; \
	$(IVERILOG) -g2012 -s run_adel -o "$$out/sim" adel.sv asic/run_adel.sv; \
	$(VVP) "$$out/sim" "+program=$(PROGRAM)" "+words=$(WORDS)" "+cycles=$(CYCLES)"

synth-check:
	$(YOSYS) -Q -p 'read_verilog -sv adel.sv; synth -top adel -noabc; check -assert'

layout:
	$(OPENLANE) --pdk sky130A openlane.json
