from cocotb_tools.runner import get_runner
from pathlib import Path
p=Path(__file__).resolve().parent
r=get_runner("icarus")
r.build(sources=[p.parent/"rtl/day02_dff.v"],hdl_toplevel="day02_dff",always=True)
r.test(hdl_toplevel="day02_dff",test_module="test_dff",test_dir=p)
