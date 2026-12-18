# Phase 1B - ASIC Smoke Test

Status: PASS (Educational ASIC Smoke Test)

## Design
- logic_smoke
- SKY130A 130 nm
- sky130_fd_sc_hd
- LibreLane 3.0.1
- Run: smoke_20261218_143657

## Verification
- RTL simulation: 4/4 PASS
- Verilator lint: PASS
- Controlled mapping: PASS
- cocotb: 1/1 PASS
- Pre-layout GLS: 4/4 PASS
- Post-layout GLS: 4/4 PASS
- LEC: 4 proven, 0 unproven
- STA: 9/9 corners PASS
- Worst setup slack: +14.099418 ns
- Worst hold slack: +0.460950 ns
- DRC: PASS
- LVS: PASS
- Antenna: PASS
- Final floating signal nets: 0
- GDSII: Generated

## Limitations
- Intermediate RSZ-0020 warning reviewed.
- No incomplete final signal connectivity found.
- Original intermediate floating-net identities remain unknown.
- Production IR-drop signoff not performed.
- SDF timing simulation not performed.
- Tiny Tapeout precheck not performed.

## Conclusion
The educational SKY130 RTL-to-GDSII baseline is verified.
