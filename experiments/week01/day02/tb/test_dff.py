import cocotb
from cocotb.triggers import Timer
@cocotb.test()
async def capture_hold(dut):
    dut.CK.value=0
    for i in range(32):
        d=int(i%3!=0)
        dut.D.value=d
        await Timer(5,unit="ns")
        dut.CK.value=1
        await Timer(5,unit="ns")
        assert int(dut.Q.value)==d
        dut.D.value=1-d
        await Timer(5,unit="ns")
        assert int(dut.Q.value)==d
        dut.CK.value=0
        await Timer(5,unit="ns")
        assert int(dut.Q.value)==d
