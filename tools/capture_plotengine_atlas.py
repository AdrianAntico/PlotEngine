"""Run prepared atlas batches through the native Playwright CLI.

No PowerShell script or execution-policy change is used. Open the dedicated
Chrome CLI session first and serve the exported artifacts on loopback.
"""
from pathlib import Path
import argparse,re,shutil,subprocess

def main():
 p=argparse.ArgumentParser();p.add_argument('--batches',type=Path,required=True);p.add_argument('--session',default='pe10');p.add_argument('--start',type=int,default=0);a=p.parse_args()
 npx=shutil.which('npx.cmd') or shutil.which('npx')
 if not npx:raise SystemExit('Node.js/npx is required')
 files=sorted(a.batches.glob('BATCH-*.js'),key=lambda p:int(p.stem.split('-')[-1]))
 for path in files:
  if int(path.stem.split('-')[-1])<a.start:continue
  number=path.stem.split('-')[-1];code=re.sub(r'[\r\n]+',' ',path.read_text())
  for operation,value,name in [('run-code',code,'BATCH-'+number+'.log'),('eval','window.__atlasResult','RESULT-'+number+'.txt')]:
   r=subprocess.run([npx,'--offline','--package=@playwright/cli','playwright-cli','-s='+a.session,operation,value],stdout=subprocess.PIPE,stderr=subprocess.STDOUT,encoding='utf-8')
   (a.batches/name).write_text(r.stdout,encoding='utf-16')
   if r.returncode:raise SystemExit('Native CLI failed: '+path.name+' / '+operation)
  print('Captured',path.name,flush=True)
if __name__=='__main__':main()
