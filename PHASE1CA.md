# Phase 1C-A - Engineering flow update
Install from repository root using unzip after checking git status. This is an overlay, not a replacement repository. Existing Phase 1B artifacts and RTL remain unchanged. New outputs: build/engineering/logic_smoke; LibreLane run directories remain under the physical config directory. Old final views are preserved on forced ASIC rebuild.

Run in the existing Nix shell:

    source env/setup.sh
    make framework-test
    make regression TARGET=logic_smoke
    make asic TARGET=logic_smoke
    make postgls TARGET=logic_smoke
    make lec TARGET=logic_smoke
    make sta TARGET=logic_smoke
    make connectivity TARGET=logic_smoke
    make signoff TARGET=logic_smoke
    make status TARGET=logic_smoke
    make release TARGET=logic_smoke

Commands stream logs and stop on tool failure. FORCE=1 reruns a requested stage (or all stages for regression/signoff). Dependencies are run automatically if missing or stale. Do not invoke concurrent builds of the same target. Manifest caches are conservative and fingerprint source, config, selected library/model files, lock and tool paths; they are not a complete hermetic PDK hash. The pinned environment remains required. The prior synth.ys is a historical script; use make synth instead of invoking it directly. The current implementation supports the combinational logic_smoke target, not sequential DFT or arbitrary multi-file designs. The LEC filter removes only recognized empty physical-only instances; connected instances remain and require models. Final layout files are unaffected. LibreLane performs its own mapping (not the controlled ABC netlist). STA checks the nine expected corner metrics and physical checks; manually review unconstrained path reports and warnings for each new physical run. No SDF GLS, production IR-drop, TT precheck or DFT signoff is claimed. Release saves stage status and timing summaries with artifact hashes; review before publishing. Tests use actual Phase 1B fixtures. EDA execution must be validated on your Nix machine.
