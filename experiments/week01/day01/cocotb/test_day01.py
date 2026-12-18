import cocotb
from cocotb.triggers import Timer
@cocotb.test()
async def exhaustive(dut):
    for i in range(32):
        a,b,c,d,e = [(i >> k)&1 for k in (4,3,2,1,0)]
        for name,v in zip('ABCDE',(a,b,c,d,e)):
            getattr(dut,name).value=v
        await Timer(10,unit='ns')
        assert int(dut.Y.value)==(((a&b)^(c|d))&e), i
