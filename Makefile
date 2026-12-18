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
