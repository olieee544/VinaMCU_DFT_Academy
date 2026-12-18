#!/usr/bin/env bash
set -euo pipefail
ROOT=$(cd "$(dirname "$0")/../../../.." && pwd)
D="$ROOT/experiments/week01/day02"; B="$ROOT/build/week01/day02"; mkdir -p "$B"; cd "$B"
RTL="$D/rtl/day02_dff.v"; TB="$D/tb/tb.v"
lib(){ : "${DAY02_LIBERTY:?Set DAY02_LIBERTY to SKY130 HD TT Liberty}"; }
models(){ : "${DAY02_MODELS:?Set DAY02_MODELS to compiled or aggregate Verilog functional model file}"; }
final(){ : "${DAY02_FINAL:?Set DAY02_FINAL to selected LibreLane run/final directory}"; }
lec(){ lib; yosys -p "read_verilog $RTL; rename day02_dff gold; read_liberty -ignore_miss_func $DAY02_LIBERTY; read_verilog $1; rename day02_dff gate; proc; flatten gold; flatten gate; equiv_make gold gate equiv; hierarchy -top equiv; equiv_simple; equiv_induct -seq 4; equiv_status -assert" 2>&1 | tee "$2"; }
case "${1:-}" in
lint) verilator --lint-only -Wall "$RTL" 2>&1 | tee lint.log;;
sim) iverilog -g2012 -s tb -o sim "$RTL" "$TB"; vvp sim | tee sim.log;;
cocotb) python "$D/tb/run_cocotb.py" 2>&1 | tee cocotb.log;;
synth) lib; yosys -p "read_liberty -lib $DAY02_LIBERTY; read_verilog $RTL; synth -top day02_dff; dfflibmap -liberty $DAY02_LIBERTY; abc -liberty $DAY02_LIBERTY; clean; stat -liberty $DAY02_LIBERTY; write_verilog -noattr mapped.v" 2>&1 | tee synth.log;;
gls) models; iverilog -g2012 -DFUNCTIONAL -DUNIT_DELAY= -DGLS -s tb -o gls "$DAY02_PRIMITIVES" "$DAY02_MODELS" mapped.v "$TB"; vvp gls | tee gls.log;;
lec) lec "$B/mapped.v" lec_prelayout.log;;
asic) librelane "$D/config.json" 2>&1 | tee asic.log;;
postgls) final; models; iverilog -g2012 -DFUNCTIONAL -DUNIT_DELAY= -DGLS -DPOST -s tb -o postgls "$DAY02_PRIMITIVES" "$DAY02_MODELS" "$DAY02_FINAL/nl/day02_dff.nl.v" "$TB"; vvp postgls | tee postgls.log;;
postlec) final; lec "$DAY02_FINAL/nl/day02_dff.nl.v" lec_postlayout.log;;
metrics) final; python -m json.tool "$DAY02_FINAL/metrics.json" | tee metrics.log;;
connectivity) final; DAY02_ODB="$DAY02_FINAL/odb/day02_dff.odb" openroad -exit "$D/scripts/connectivity.tcl" | tee connectivity.log;;
*) echo 'stages: lint sim cocotb synth gls lec asic postgls postlec metrics connectivity'; exit 2;; esac
