import importlib.util,json,unittest
from pathlib import Path
spec=importlib.util.spec_from_file_location('flow',Path(__file__).resolve().parents[1]/'run.py'); f=importlib.util.module_from_spec(spec);spec.loader.exec_module(f)
class Tests(unittest.TestCase):
    def test_filter(self):
        x='sky130_fd_sc_hd__fill_1 F ();\nsky130_fd_sc_hd__inv_1 I (.A(a),.Y(y));\nsky130_fd_sc_hd__decap_3 D (.A(a));\n'
        y=f.strip_physical(x);self.assertNotIn('F ();',y);self.assertIn('inv_1',y);self.assertIn('D (.A(a))',y)
    def test_metrics(self):
        c=json.loads(Path('config/targets/logic_smoke.json').read_text());m=json.loads(Path('tools/flow/tests/fixtures/metrics.json').read_text());self.assertEqual(len(f.timing(m,c)),9);f.physical_checks(m)
        k='timing__setup__ws__corner:max_ss_100C_1v60';m[k]=-1
        with self.assertRaises(ValueError):f.timing(m,c)
        del m[k]
        with self.assertRaises(KeyError):f.timing(m,c)
    def test_actual_netlist(self):
        x=Path('tools/flow/tests/fixtures/final.v').read_text();y=f.strip_physical(x);self.assertNotIn('tapvpwrvgnd_',y);self.assertEqual(y.count('clkdlybuf4s25_1'),6)
