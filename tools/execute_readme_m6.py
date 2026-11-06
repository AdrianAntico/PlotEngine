"""Execute comprehensive README programs in isolated installed-package processes."""
from pathlib import Path
import os,sys,argparse,subprocess,json,concurrent.futures,time
ROOT=Path(__file__).resolve().parents[1]
parser=argparse.ArgumentParser();parser.add_argument('--output',type=Path,required=True);parser.add_argument('--python',type=Path,required=True);parser.add_argument('--rscript',type=Path,required=True);parser.add_argument('--rlib',required=True);parser.add_argument('--python-library',type=Path);parser.add_argument('--construct-only',action='store_true');parser.add_argument('--retry-failures',type=Path);parser.add_argument('--only-id',action='append',default=[]);parser.add_argument('--language',choices=['python','r']);parser.add_argument('--runtime-binding',type=Path)
args=parser.parse_args();binding=json.loads(args.runtime_binding.read_text(encoding='utf-8')) if args.runtime_binding else None;E=args.output.resolve();P=ROOT;EX=P/'inst/examples/plotengine/readme';PY=args.python.resolve();R=args.rscript.resolve();m=json.loads((EX/'CONTENT.json').read_text(encoding='utf-8'))
env=os.environ.copy();env.pop('PYTHONPATH',None);
if args.python_library:env['PYTHONPATH']=str(args.python_library.resolve())
env['PYTHONIOENCODING']='utf-8';env['R_LIBS_USER']=args.rlib;env['R_LIBS_SITE']='';env['LC_ALL']='C'
for name in ['logs-final','jobs-final','html-final']:(E/name).mkdir(parents=True,exist_ok=True)
def run(item):
 id,lang,shot=item;shot=shot and not args.construct_only;code=EX/(id+('.py'if lang=='python'else'.R'));out=E/'html-final'/(id+'-'+lang);driver=E/'jobs-final'/(id+('.py'if lang=='python'else'.R'))
 if lang=='python':text='import runpy\nimport plotengine as pe\nn=runpy.run_path('+repr(str(code))+')\n'+('pe.Export(n["chart"],'+repr(str(out))+',overwrite=True)\n'if shot else '')
 else:text='source('+json.dumps(str(code).replace('\\','/'))+',local=TRUE,encoding="UTF-8")\n'+('PlotEngine::Export(chart,'+json.dumps(str(out).replace('\\','/'))+')\n'if shot else '')
 driver.write_text(text,encoding='utf-8');start=time.perf_counter();source_hash=__import__('hashlib').sha256(code.read_bytes()).hexdigest();p=subprocess.run([str(PY if lang=='python'else R),str(driver)],env=env,cwd=E,capture_output=True,timeout=120);(E/'logs-final'/(id+'-'+lang+'.log')).write_bytes(p.stdout+p.stderr);return dict(id=id,language=lang,returncode=p.returncode,source_sha256=source_hash,seconds=round(time.perf_counter()-start,3),image_required=shot,construct_only=args.construct_only,runtime_binding=binding,html=str(out/'index.html')if shot and p.returncode==0 else None)
jobs=[(e['id'],lang,e['shot'])for f in m['families']for e in f['examples']for lang in ['python','r']]+[('theme-'+name,lang,True)for name in json.loads((P/'inst/designs/theme-catalog.json').read_text(encoding='utf-8'))for lang in ['python','r']]+[('theme-inheritance',lang,True)for lang in ['python','r']]+[(p.stem,'python'if p.suffix=='.py'else'r',False)for p in sorted(EX.glob('vector-*'))]
if args.only_id:jobs=[job for job in jobs if job[0] in args.only_id]
if args.language:jobs=[job for job in jobs if job[1]==args.language]
if args.retry_failures:
 failed={(r['id'],r['language']) for r in json.loads(args.retry_failures.read_text()) if r['returncode']}
 jobs=[job for job in jobs if (job[0],job[1]) in failed]
with concurrent.futures.ThreadPoolExecutor(max_workers=2)as pool:
 results=[]
 for r in pool.map(run,jobs):
  results.append(r)
  if r['returncode']:print('FAIL',r['id'],r['language'],flush=True)
  if len(results)%30==0:print('Executed',len(results),flush=True)
(E/'EXECUTION.json').write_text(json.dumps(results,indent=2),encoding='utf-8',newline='\n');print('PASS',sum(r['returncode']==0 for r in results),'FAIL',sum(r['returncode']!=0 for r in results),flush=True)
