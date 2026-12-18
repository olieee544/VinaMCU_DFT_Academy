"""Small target-driven runner; no EDA results are fabricated."""
import argparse, hashlib, json, os, re, shutil, subprocess, sys, time, math
from pathlib import Path
ROOT=Path(__file__).resolve().parents[2]
os.chdir(ROOT)
STAGES=('lint','sim','synth','gls','cocotb','asic','postgls','lec','sta','connectivity')
DEPS={'gls':['synth'],'postgls':['asic'],'lec':['asic'],'sta':['asic'],'connectivity':['asic']}
PHYSICAL=re.compile(r'^\s*sky130_fd_sc_hd__(?:tapvpwrvgnd_|decap_|fill_)\w*\s+\S+\s*\(\s*\)\s*;\s*$',re.M)
def strip_physical(text):
    return PHYSICAL.sub('',text)
def digest(p): return hashlib.sha256(Path(p).read_bytes()).hexdigest()
def timing(m,c):
    rows={}
    for rc in c['corners']:
        for pvt in c['pvt']:
            corner=f'{rc}_{pvt}'; row={}
            if m[f'timing__unannotated_net_filtered__count__corner:{corner}'] != 0: raise ValueError(f'Unannotated nets: {corner}')
            for mode in ('setup','hold'):
                for key in ('ws','wns','tns'):
                    v=m[f'timing__{mode}__{key}__corner:{corner}']
                    if isinstance(v,bool) or not isinstance(v,(int,float)) or not math.isfinite(v): raise ValueError('Invalid timing metric')
                    row[f'{mode}_{key}']=v
                    if (key=='ws' and v<0) or (key!='ws' and v!=0): raise ValueError(f'Timing violation {corner}: {mode} {key}={v}')
            rows[corner]=row
    return rows
def physical_checks(m):
    for k in ('magic__drc_error__count','klayout__drc_error__count','design__lvs_error__count','antenna__violating__nets','antenna__violating__pins','route__drc_errors','design__max_slew_violation__count','design__max_cap_violation__count','design__max_fanout_violation__count'):
        if m[k]!=0: raise ValueError(f'{k}: {m[k]}')
class Flow:
    def __init__(self,target):
        if not re.fullmatch(r'[A-Za-z0-9_]+',target): raise ValueError('Invalid target')
        self.target=target; self.cfg=Path('config/targets')/(target+'.json'); self.c=json.loads(self.cfg.read_text()); self.top=self.c['top']; self.b=Path('build/engineering')/target; self.b.mkdir(parents=True,exist_ok=True); self.final=self.b/'physical/final'; self.man=self.b/'manifest.json'; self.data=json.loads(self.man.read_text()) if self.man.exists() else {}; self.done=set()
        self.libdir=Path(os.environ.get('PDK_ROOT','/missing'))/os.environ.get('PDK','sky130A')/'libs.ref'/os.environ.get('STD_CELL_LIBRARY','sky130_fd_sc_hd'); self.lib=self.libdir/'lib/sky130_fd_sc_hd__tt_025C_1v80.lib'
    def fingerprint(self):
        paths=[self.cfg,Path(self.c['rtl']),Path(self.c['tb']),Path(self.c['physical']),Path('flake.lock'),Path('tools/flow/connectivity.tcl'),Path(__file__),self.lib]+list(Path(self.c['physical']).parent.glob('*.sdc'))+list(Path(self.c['cocotb']).glob('*.py'))+[Path(self.c['cocotb'])/'Makefile']
        paths += [self.libdir/'verilog'/n for n in ('primitives.v','sky130_fd_sc_hd.v')]
        h=hashlib.sha256()
        for p in paths: h.update(str(p).encode()); h.update(digest(p).encode() if p.is_file() else b'MISSING')
        for t in ('yosys','iverilog','vvp','verilator','librelane','openroad','python3','cocotb-config'): h.update(str(shutil.which(t)).encode())
        return h.hexdigest()
    def save(self):
        tmp=self.man.with_suffix('.tmp'); tmp.write_text(json.dumps(self.data,indent=2)); tmp.replace(self.man)
    def valid(self,s):
        r=self.data.get(s,{}); return r.get('status')=='PASS' and r.get('fingerprint')==self.fingerprint() and all(Path(p).is_file() and digest(p)==h for p,h in r.get('artifacts',{}).items()) and all(self.valid(d) and self.data[d]['stamp']==r.get('dependencies',{}).get(d) for d in DEPS.get(s,[]))
    def cmd(self,args,log):
        with open(self.b/log,'a') as f:
            print('+',' '.join(map(str,args)),flush=True)
            p=subprocess.Popen(list(map(str,args)),stdout=subprocess.PIPE,stderr=subprocess.STDOUT,text=True,bufsize=1)
            for line in p.stdout: print(line,end='',flush=True); f.write(line)
            if p.wait(): raise RuntimeError(f'Command failed: {args[0]}')
    def script(self,name,text):
        p=self.b/name;p.write_text(text);return p
    def run(self,s,force=False):
        if s in self.done:return
        for d in DEPS.get(s,[]): self.run(d)
        if not force and self.valid(s): print(f'{s}: cached PASS');self.done.add(s);return
        self.data[s]={'status':'RUNNING'};self.save(); log=s+'.log';(self.b/log).write_text(''); start=time.time()
        try:
            artifacts=self.execute(s,log); artifacts.append(self.b/log)
            self.data[s]={'status':'PASS','fingerprint':self.fingerprint(),'stamp':time.time_ns(),'runtime_s':time.time()-start,'dependencies':{d:self.data[d]['stamp'] for d in DEPS.get(s,[])},'artifacts':{str(p):digest(p) for p in artifacts}}
            self.done.add(s);print(f'{s}: PASS')
        except Exception as e:
            self.data[s]={'status':'BLOCKED' if isinstance(e,(FileNotFoundError,KeyError)) else 'FAIL','reason':str(e)};raise
        finally:self.save()
    def execute(self,s,log):
        c=self.c;b=self.b;top=self.top;rtl=c['rtl'];tb=c['tb'];nl=self.final/'nl'/f'{top}.nl.v'; mapped=b/'mapped.v'
        if s=='lint':self.cmd(['verilator','--lint-only','-Wall','--top-module',top,rtl],log);return []
        if s in ('sim','gls','postgls'):
            source=rtl if s=='sim' else mapped if s=='gls' else nl; vvp=b/(s+'.vvp'); vcd=b/(s+'.vcd'); t=Path(tb).read_text(); t=re.sub(r'\$dumpfile\("[^"]+"\)',lambda _:f'$dumpfile("{vcd}")',t); temp=self.script(s+'_tb.v',t)
            args=['iverilog','-g2012','-s',c['tb_top'],'-o',vvp]
            if s!='sim':args+=['-DFUNCTIONAL','-DUNIT_DELAY=',self.libdir/'verilog/primitives.v',self.libdir/'verilog/sky130_fd_sc_hd.v']
            self.cmd(args+[source,temp],log);self.cmd(['vvp',vvp],log)
            if 'ALL 4 TEST CASES PASSED' not in (b/log).read_text():raise ValueError('Missing exhaustive test success marker')
            return [vcd,vvp]
        if s=='cocotb':
            import xml.etree.ElementTree as ET
            out=(b/'cocotb').resolve();out.mkdir(exist_ok=True); (out/'sim.vvp').unlink(missing_ok=True); result=out/'results.xml';result.unlink(missing_ok=True)
            self.cmd(['make','-C',c['cocotb'],'SIM=icarus',f'SIM_BUILD={out}',f'COCOTB_RESULTS_FILE={result}'],log)
            cases=list(ET.parse(result).iter('testcase'))
            if not cases or any(any(x.tag in ('failure','error','skipped') for x in case) for case in cases):raise ValueError('cocotb regression failed or skipped')
            return [result]
        if s=='synth':
            if not self.lib.is_file():raise FileNotFoundError(self.lib)
            excludes=' '.join('-dont_use sky130_fd_sc_hd__'+x for x in c['exclude']);script=self.script('synth.ys',f'read_verilog {rtl}\nhierarchy -check -top {top}\nsynth -top {top} -noabc\nabc -liberty {self.lib} {excludes}\nclean\nstat -liberty {self.lib}\nwrite_verilog -noattr {mapped}\nwrite_json {b}/mapped.json\n');self.cmd(['yosys','-s',script],log);return [mapped,b/'mapped.json',script]
        if s=='asic':
            if not self.lib.is_file():raise FileNotFoundError(self.lib)
            if self.final.exists():shutil.move(self.final,self.final.with_name('final_previous_'+str(time.time_ns())))
            self.final.parent.mkdir(exist_ok=True);tag='academy_'+str(time.time_ns());self.cmd(['librelane','--manual-pdk','--pdk-root',os.environ['PDK_ROOT'],'--pdk',os.environ.get('PDK','sky130A'),'--scl',os.environ.get('STD_CELL_LIBRARY','sky130_fd_sc_hd'),'--flow','classic','--run-tag',tag,'--jobs','4','--full','--save-views-to',self.final.resolve(),c['physical']],log)
            return [nl,self.final/'metrics.json',self.final/'gds'/f'{top}.gds',self.final/'odb'/f'{top}.odb',self.final/'def'/f'{top}.def']
        if s=='lec':
            clean=self.script('proof_netlist.v',strip_physical(nl.read_text())); script=self.script('lec.ys',f'''read_verilog {rtl}
hierarchy -check -top {top}
proc
opt
rename {top} gold
design -stash gold_design
read_liberty -ignore_miss_func {self.lib}
read_verilog {clean}
hierarchy -check -top {top}
flatten
proc
opt
check -assert
rename {top} gate
design -stash gate_design
design -copy-from gold_design gold
design -copy-from gate_design gate
equiv_make gold gate equiv
hierarchy -check -top equiv
equiv_simple
equiv_status -assert
''');self.cmd(['yosys','-s',script],log)
            if 'Equivalence successfully proven!' not in (b/log).read_text():raise ValueError('Missing proof marker')
            return [clean,script]
        if s=='sta':
            m=json.loads((self.final/'metrics.json').read_text());rows=timing(m,c);physical_checks(m);p=self.script('timing.json',json.dumps(rows,indent=2));print(p.read_text());return [p]
        if s=='connectivity':
            template=Path('tools/flow/connectivity.tcl').read_text();script=self.script('connectivity.tcl',template.replace('@ODB@',str(self.final/'odb'/f'{top}.odb')));self.cmd(['openroad','-exit',script],log)
            if 'FINAL_NETS_REQUIRING_REVIEW=0' not in (b/log).read_text():raise ValueError('Incomplete signal connectivity')
            return [script]
        raise ValueError(s)
    def signoff(self,force=False):
        for s in STAGES:self.run(s,force)
        if not all(self.valid(s) for s in STAGES):raise ValueError('Stale evidence')
        p=self.script('signoff.json',json.dumps({'scope':'educational combinational smoke test; review timing path coverage and warnings manually; no production power or DFT signoff','status':'PASS','fingerprint':self.fingerprint(),'stages':self.data},indent=2));print(p)
        return p

def main():
    p=argparse.ArgumentParser();p.add_argument('stage',choices=STAGES+('regression','signoff','status','release'));p.add_argument('--target',default='logic_smoke');p.add_argument('--force',action='store_true');a=p.parse_args();f=Flow(a.target)
    if a.stage=='status':
        for s in STAGES:print(s, 'PASS' if f.valid(s) else ('STALE' if f.data.get(s,{}).get('status')=='PASS' else f.data.get(s,{}).get('status','NOT_RUN')))
    elif a.stage=='regression':
        for s in ('lint','sim','synth','gls','cocotb'):f.run(s,a.force)
    elif a.stage in ('signoff','release'):
        report=f.signoff(a.force)
        if a.stage=='release':
            dest=Path('releases')/('engineering_'+a.target+'_'+str(time.time_ns()));dest.mkdir();shutil.copy2(report,dest/'signoff.json');shutil.copy2(f.b/'timing.json',dest/'timing.json');print(dest)
    else:f.run(a.stage,a.force)
if __name__=='__main__':
    try:main()
    except Exception as e:print(f'[FAIL/BLOCKED] {e}',file=sys.stderr);sys.exit(1)
