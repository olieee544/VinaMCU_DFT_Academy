PYTHON ?= python3
TARGET ?= full
.PHONY: doctor help
help:
	@echo "make doctor TARGET=logic|full"
doctor:
	@$(PYTHON) tools/flow/doctor.py --target $(TARGET)

.PHONY: smoke-lint smoke-sim smoke-cocotb

smoke-lint:
	verilator --lint-only -Wall --top-module logic_smoke experiments/fundamentals/logic_smoke/rtl/logic_smoke.v

smoke-sim:
	mkdir -p build/logic_smoke
	iverilog -g2012 -s tb_logic_smoke -o build/logic_smoke/logic_smoke.vvp experiments/fundamentals/logic_smoke/rtl/logic_smoke.v experiments/fundamentals/logic_smoke/tb/tb_logic_smoke.v
	vvp build/logic_smoke/logic_smoke.vvp

smoke-cocotb:
	$(MAKE) -C experiments/fundamentals/logic_smoke/cocotb SIM=icarus

# Phase 1C-A target-driven flow
FLOW_TARGET = $(if $(filter full,$(TARGET)),logic_smoke,$(TARGET))
FLOW_STAGES = lint sim synth gls cocotb asic postgls lec sta connectivity regression signoff status release
.PHONY: $(FLOW_STAGES) framework-test
$(FLOW_STAGES):
	$(PYTHON) tools/flow/run.py $@ --target $(FLOW_TARGET) $(if $(filter 1,$(FORCE)),--force,)
framework-test:
	$(PYTHON) -m unittest discover -s tools/flow/tests -v
