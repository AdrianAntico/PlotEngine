"""Prepare real-browser batches from installed README execution receipts."""
from pathlib import Path
import argparse,json,hashlib
ROOT=Path(__file__).resolve().parents[2]
p=argparse.ArgumentParser();p.add_argument('--evidence',type=Path,required=True);p.add_argument('--url',required=True);p.add_argument('--batch-size',type=int,default=20);p.add_argument('--execution',type=Path);p.add_argument('--image-root',type=Path,help='External review directory; defaults to maintained README figure directory');a=p.parse_args();E=a.evidence.resolve();rows=json.loads((a.execution or E/'EXECUTION.json').read_text(encoding='utf-8'))
if any(r['returncode']for r in rows):raise ValueError('Refuse failed installed examples')
images=(a.image_root or ROOT/'man/figures/readme-14').resolve();images.mkdir(parents=True,exist_ok=True)
themes=json.loads((ROOT/"inst/designs/theme-catalog.json").read_text(encoding="utf-8"))
jobs=[]
for r in rows:
 source=ROOT/'inst/examples/plotengine/readme'/(r['id']+('.py'if r['language']=='python'else'.R'))
 if hashlib.sha256(source.read_bytes()).hexdigest()!=r['source_sha256']:raise ValueError('Source drift: '+r['id'])
 if r['image_required']:
  f=Path(r['html']).resolve()
  if not f.is_relative_to(E)or not f.is_file():raise ValueError('Missing owned native export')
  jobs.append(dict(id=r['id'],language=r['language'],theme_builtin=r['id'].startswith('theme-') and r['id'][6:] in themes,url=a.url.rstrip('/')+'/'+f.relative_to(E).as_posix(),image=str(images/(r['id']+'-'+r['language']+'.png'))))
template=(ROOT/'dev/tools/readme_capture.js').read_text(encoding='utf-8').replace('NATIVE_THEME_PROBE',(ROOT/'dev/tools/visual_quality/native-theme-glyphs.js').read_text(encoding='utf-8').strip())
for i in range(0,len(jobs),a.batch_size):(E/('CAPTURE-'+str(i//a.batch_size).zfill(2)+'.js')).write_text(template.replace('CASES',json.dumps(jobs[i:i+a.batch_size])),encoding='utf-8')
print('Prepared',len(jobs),'genuine native capture jobs')
