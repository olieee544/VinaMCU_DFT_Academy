#!/usr/bin/env bash

export PDK_REVISION="8afc8346a57fe1ab7934ba5a6056ea8b43078e71"

export PDK_ROOT="${PDK_ROOT:-$HOME/.ciel/ciel/sky130/versions/$PDK_REVISION}"

export PDK=sky130A

export STD_CELL_LIBRARY=sky130_fd_sc_hd

echo "========================================"
echo " VinaMCU DFT Academy Environment"
echo "========================================"
echo "PDK_ROOT=$PDK_ROOT"
echo "PDK=$PDK"
echo "STD_CELL_LIBRARY=$STD_CELL_LIBRARY"

if [ ! -d "$PDK_ROOT/$PDK/libs.ref/$STD_CELL_LIBRARY" ]; then
    echo "[FAIL] Standard cell library not found"
    return 1
fi

echo "[PASS] SKY130 standard cell library found"
