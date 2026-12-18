import argparse, importlib.metadata, json, os, pathlib, shutil, subprocess, sys
p=argparse.ArgumentParser(); p.add_argument('--target', choices=['logic','full'], default='full'); a=p.parse_args()
commands={'python3':['--version'],'make':['--version'],'git':['--version'],'iverilog':['-V'],'vvp':['-V'],'verilator':['--version'],'yosys':['-V'],'librelane':['--version'],'openroad':['-version'],'sta':['-version'],'magic':['--version'],'klayout':['-v'],'netgen':[]}
required=['python3','make','git','iverilog','vvp','verilator','yosys']
if a.target=='full': required += ['librelane','openroad','magic','klayout','netgen']
results={}
for name,args in commands.items():
    path=shutil.which(name); row={'path':path,'required':name in required,'status':'PRESENT' if path else 'MISSING'}
    if path and args:
        try:
            r=subprocess.run([path,*args],capture_output=True,text=True,timeout=8); row.update(version_output=(r.stdout+r.stderr).strip()[:3000],version_exit=r.returncode)
        except (OSError,subprocess.TimeoutExpired) as e: row['version_error']=str(e)
    results[name]=row
    print(f"{name:12} {row['status']:8} {path or '-'}",flush=True)
try: cocotb=importlib.metadata.version('cocotb')
except importlib.metadata.PackageNotFoundError: cocotb=None
pdk={k:os.environ.get(k) for k in ['PDK_ROOT','PDK','STD_CELL_LIBRARY']}
root=pdk['PDK_ROOT']; candidate=pathlib.Path(root).expanduser()/(pdk['PDK'] or 'sky130A') if root else None
pdk['candidate']=str(candidate) if candidate else None; pdk['candidate_exists']=candidate.is_dir() if candidate else False
missing=[n for n in required if not results[n]['path']]
if not cocotb: missing.append('cocotb')
if a.target=='full' and not pdk['candidate_exists']: missing.append('PDK configuration (PDK_ROOT/PDK)')
out=pathlib.Path('build/doctor'); out.mkdir(parents=True,exist_ok=True)
report={'target':a.target,'tools':results,'cocotb':cocotb,'pdk':pdk,'missing':missing,'scope':'presence and inventory only; no functional validation'}
(out/'inventory.json').write_text(json.dumps(report,indent=2)+'\n')
print('Inventory:',out/'inventory.json'); print('Missing:',', '.join(missing) or 'none'); sys.exit(bool(missing))
