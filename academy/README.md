# Phase 1C-B
Offline prototype overlay; open index.html, dff.html, scan.html. Run `node academy/tests/engine.test.js` from repo root. No EDA rerun required. VCD upload supports scalar and vector value changes, aliases and scope, timestamps; map full hierarchical signal names manually if necessary. Educational model is zero-delay, not Verilog simulator; no contention resolution, timing checks, full hierarchy or SDF. Fault applies to AND output or Q; golden state remains independent. Browser interaction requires manual acceptance. Existing RTL and Makefile untouched.

Review: click inputs, select cursor, toggle wrapper, zoom, choose fault, reset, upload actual VCD from Phase 1B. If traces folder is empty use `find build -name "*.vcd"`.
