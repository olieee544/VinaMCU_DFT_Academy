SIM ?= icarus

TOPLEVEL_LANG = verilog

VERILOG_SOURCES = $(abspath ../rtl/logic_smoke.v)

COCOTB_TOPLEVEL = logic_smoke

COCOTB_TEST_MODULES = test_logic_smoke

SIM_BUILD = $(abspath ../../../../build/logic_smoke/cocotb)

COCOTB_RESULTS_FILE = $(SIM_BUILD)/results.xml

include $(shell cocotb-config --makefiles)/Makefile.sim
