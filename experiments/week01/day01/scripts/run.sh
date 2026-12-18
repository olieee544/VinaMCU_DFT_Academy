#!/usr/bin/env bash
set -euo pipefail
root=$(cd "$(dirname "$0")/../../../.." && pwd)
cd "$root"
src="$root/experiments/week01/day01"
b="$root/build/week01/day01"
mkdir -p "$b"
case "${1:-}" in
 lint) verilator --lint-only -Wall "$src/rtl/day01_comb_logic.v" 2>&1 | tee "$b/lint.log";;
 sim) iverilog -g2012 -s tb -o "$b/sim" "$src/rtl/day01_comb_logic.v" "$src/tb/tb.v"; (cd "$b"; vvp sim) 2>&1 | tee "$b/sim.log";;
 cocotb) make -C "$src/cocotb" SIM_BUILD="$b/cocotb" COCOTB_RESULTS_FILE="$b/results.xml" 2>&1 | tee "$b/cocotb.log";;
 synth) : "${DAY01_LIBERTY:?Set DAY01_LIBERTY to SKY130 HD liberty}"; yosys -p "read_verilog $src/rtl/day01_comb_logic.v; synth -top day01_comb_logic; abc -liberty $DAY01_LIBERTY; clean; check -assert; stat -liberty $DAY01_LIBERTY; write_verilog -noattr $b/mapped.v" 2>&1 | tee "$b/synth.log";;
 gls|postgls) : "${DAY01_MODELS:?Set DAY01_MODELS to functional cell Verilog model file}"; net="$b/mapped.v"; if [[ $1 == postgls ]]; then net=${DAY01_FINAL_NETLIST:?Set final functional netlist}; fi; iverilog -g2012 -DFUNCTIONAL -s tb -o "$b/$1.sim" "$DAY01_MODELS" "$net" "$src/tb/tb.v"; (cd "$b"; vvp "$1.sim"; mv day01.vcd "$1.vcd") 2>&1 | tee "$b/$1.log";;
 lec) : "${DAY01_LIBERTY:?Set liberty}"; net=${DAY01_PROOF_NETLIST:-$b/mapped.v}; yosys -p "read_verilog $src/rtl/day01_comb_logic.v; rename day01_comb_logic gold; read_liberty -ignore_miss_func $DAY01_LIBERTY; read_verilog $net; rename day01_comb_logic gate; proc; flatten gold; flatten gate; equiv_make gold gate equiv; hierarchy -top equiv; equiv_simple; equiv_status -assert" 2>&1 | tee "$b/lec.log";;
 asic) librelane --run-tag "day01_$(date +%Y%m%d_%H%M%S)" "$src/config.json" 2>&1 | tee "$b/asic.log";;
 connectivity) : "${DAY01_ODB:?Set final ODB}"; openroad -exit "$src/scripts/check_floating.tcl" 2>&1 | tee "$b/connectivity.log";;
 *) echo 'Usage: run.sh lint|sim|cocotb|synth|gls|lec|asic|postgls|connectivity'; exit 2;;
esac
