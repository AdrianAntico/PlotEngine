"""Prepare real-browser batches from installed README execution receipts."""
from pathlib import Path
import argparse,json,hashlib
ROOT=Path(__file__).resolve().parents[1]
p=argparse.ArgumentParser();p.add_argument('--evidence',type=Path,required=True);p.add_argument('--url',required=True);p.add_argument('--batch-size',type=int,default=20);p.add_argument('--execution',type=Path);a=p.parse_args();E=a.evidence.resolve();rows=json.loads((a.execution or E/'EXECUTION.json').read_text(encoding='utf-8'))
if any(r['returncode']for r in rows):raise ValueError('Refuse failed installed examples')
jobs=[]
for r in rows:
 source=ROOT/'inst/examples/plotengine/readme'/(r['id']+('.py'if r['language']=='python'else'.R'))
 if hashlib.sha256(source.read_bytes()).hexdigest()!=r['source_sha256']:raise ValueError('Source drift: '+r['id'])
 if r['image_required']:
  f=Path(r['html']).resolve()
  if not f.is_relative_to(E)or not f.is_file():raise ValueError('Missing owned native export')
  jobs.append(dict(id=r['id'],language=r['language'],url=a.url.rstrip('/')+'/'+f.relative_to(E).as_posix(),image=str(ROOT/'man/figures/readme-14'/(r['id']+'-'+r['language']+'.png'))))
template=(ROOT/'tools/readme_capture.js').read_text(encoding='utf-8')
for i in range(0,len(jobs),a.batch_size):(E/('CAPTURE-'+str(i//a.batch_size).zfill(2)+'.js')).write_text(template.replace('CASES',json.dumps(jobs[i:i+a.batch_size])),encoding='utf-8')
print('Prepared',len(jobs),'genuine native capture jobs')
