"""Execute atlas sources with this interpreter's installed PlotEngine package."""
from pathlib import Path
import argparse,contextlib,hashlib,importlib.metadata,json,platform,runpy,sys,traceback
import plotengine as pe

def main():
 parser=argparse.ArgumentParser();parser.add_argument('--output',type=Path,required=True);parser.add_argument('--examples',type=Path,default=Path(__file__).resolve().parents[2]/'inst/examples/plotengine/atlas');parser.add_argument('--themes',action='store_true');parser.add_argument('--lifecycle',action='store_true');args=parser.parse_args()
 out=args.output.resolve();out.mkdir(parents=True,exist_ok=True)
 root=args.examples/('themes' if args.themes else 'lifecycle' if args.lifecycle else '')
 rows=json.loads((root/'MANIFEST.json').read_text());records=[]
 for row in rows:
  slug=row.get('slug',row.get('theme'));source=root/(slug+'.py');r={'id':slug,'source_sha256':hashlib.sha256(source.read_bytes()).hexdigest()}
  try:
   with (out/(slug+'.log')).open('w',encoding='utf-8') as log,contextlib.redirect_stdout(log):
    ns=runpy.run_path(str(source))
    for stage,key in ([('theme','chart')] if args.themes else [('minimal','chart')] if args.lifecycle and slug=='world' else [('minimal','chart'),('customized','customized')]):
     chart=ns[key];option=pe.PlotOption(chart);archive=out/(slug+'-'+stage+'.json')
     pe.Save(chart,archive);opened=pe.Open(archive)
     assert pe.PlotOption(opened)==option,'archive changed native options'
     r[stage]=str(pe.Export(opened,out/(slug+'-'+stage)))
     (out/(slug+'-'+stage+'-option.json')).write_text(json.dumps(option,default=str,ensure_ascii=False),encoding='utf-8')
    r['status']='PASS'
  except Exception as exc:r.update(status='FAIL',error=repr(exc),traceback=traceback.format_exc())
  records.append(r);print(slug,r['status'],r.get('error',''),flush=True)
 manifest={'package':pe.__file__,'version':importlib.metadata.version('PlotEngine'),'python':sys.executable,'platform':platform.platform(),'records':records,'native_browser_verification':'separate required step'}
 (out/'EXECUTION.json').write_text(json.dumps(manifest,indent=2)+'\n',encoding='utf-8')
 if any(r['status']!='PASS' for r in records):raise SystemExit(1)
if __name__=='__main__':main()
