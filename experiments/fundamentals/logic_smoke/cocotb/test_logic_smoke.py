import cocotb
from cocotb.triggers import Timer


@cocotb.test()
async def exhaustive_truth_table(dut):

    cases = [
        (0, 0, (0, 0, 0, 1)),
        (0, 1, (0, 1, 1, 1)),
        (1, 0, (0, 1, 1, 0)),
        (1, 1, (1, 1, 0, 0)),
    ]

    for a, b, expected in cases:

        dut.A.value = a
        dut.B.value = b

        await Timer(10, unit="ns")

        actual = (
            int(dut.Y_AND.value),
            int(dut.Y_OR.value),
            int(dut.Y_XOR.value),
            int(dut.Y_NOT.value),
        )

        assert actual == expected, (
            f"A={a}, B={b}: "
            f"expected={expected}, actual={actual}"
        )

        dut._log.info(
            f"PASS A={a} B={b} outputs={actual}"
        )
