"""Prepare bounded Playwright CLI batches from installed atlas exports.

Serve --root on localhost, open a dedicated Chrome CLI session, then use
capture_plotengine_atlas.py. Every native event and screenshot uses that browser.
"""
from pathlib import Path
import argparse,json

def main():
 p=argparse.ArgumentParser();p.add_argument('--root',type=Path,required=True);p.add_argument('--exports',type=Path,required=True);p.add_argument('--output',type=Path,required=True);p.add_argument('--url',default='http://127.0.0.1:54753');p.add_argument('--session',default='pe10');p.add_argument('--themes',action='store_true');p.add_argument('--lifecycle',action='store_true');a=p.parse_args()
 a.output.mkdir(parents=True,exist_ok=True);shots=a.output/'screens';shots.mkdir(exist_ok=True)
 data=json.loads((a.exports/'EXECUTION.json').read_text());cases=[]
 for r in data['records']:
  if r['status']!='PASS':raise ValueError('Refusing failed example: '+r['id'])
  for stage in (['theme'] if a.themes else ['minimal'] if a.lifecycle and r['id']=='world' else ['minimal','customized']):
   path=a.exports/(r['id']+'-'+stage)/'index.html'
   if not path.exists():raise FileNotFoundError(path)
   cases.append(dict(id=r['id']+'-'+stage,url=a.url+'/'+path.relative_to(a.root).as_posix(),source_sha256=r['source_sha256']))
 template=Path(__file__).with_name('plotengine_atlas_browser.js').read_text();commands=[]
 for n,start in enumerate(range(0,len(cases),6)):
  code=template.replace('CASES',json.dumps(cases[start:start+6])).replace('OUT',json.dumps(str(shots).replace('\\','/'))).replace('"',"'")
  (a.output/('BATCH-'+str(n)+'.js')).write_text(code,encoding='utf-8')
 (a.output/'CASES.json').write_text(json.dumps(cases,indent=2)+'\n',encoding='utf-8')
 print('Prepared',len(cases),'source-bound actual-browser cases')
if __name__=='__main__':main()
