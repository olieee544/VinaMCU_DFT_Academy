# VinaMCU DFT Academy — Phase 1A
Bootstrap only. Phase 0A, 0B rev 2, 0C approved. No RTL or ASIC results yet.
Run `make doctor` from the project root. Required tools must be available in your existing Linux/Nix environment. `make doctor TARGET=logic` checks the minimum simulation/synthesis tools; `TARGET=full` checks the ASIC toolchain too. Logs and inventory are under build/doctor/. No tool versions are pinned yet: capture the actual environment first. Do not treat presence as functional validation. Phase 1B will validate LibreLane and SKY130 with a real smoke test.
