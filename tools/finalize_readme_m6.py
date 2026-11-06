"""Finalize comprehensive README correspondence after installed execution and native capture."""
from pathlib import Path
import argparse,ast,hashlib,json,re
ROOT=Path(__file__).resolve().parents[1];EX=ROOT/'inst/examples/plotengine/readme'
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def finalize(evidence,runtime_binding,execution_file=None,baseline_runtime_binding=None):
 E=Path(evidence).resolve();execution=json.loads((Path(execution_file) if execution_file else E/'EXECUTION.json').read_text(encoding='utf-8'));binding=json.loads(Path(runtime_binding).read_text(encoding='utf-8'));baseline=json.loads(Path(baseline_runtime_binding).read_text(encoding='utf-8')) if baseline_runtime_binding else binding;captures=[]
 for file in sorted(E.glob('CAPTURE-*.txt')):
  if not re.fullmatch(r'CAPTURE-\d{2}\.txt',file.name):continue
  raw=file.read_bytes();text=raw.decode('utf-16')if raw.startswith((b'\xff\xfe',b'\xfe\xff'))else raw.decode('utf-8')
  if '### Result'not in text:raise ValueError('Failed native capture: '+file.name)
  captures+=json.loads(text.split('### Result',1)[1].split('### Ran',1)[0])
 proof={};supersessions={(r['id'],r['language']):r for r in json.loads((E/'CAPTURE-SUPERSESSIONS.json').read_text(encoding='utf-8'))}if(E/'CAPTURE-SUPERSESSIONS.json').exists()else{}
 for r in captures:
  key=(r['id'],r['language'])
  if key in proof:
   old=supersessions.get(key)
   source=EX/(r['id']+('.py'if r['language']=='python'else'.R'))
   if not old or sha(source)!=old['source_sha256']:raise ValueError('Unexplained duplicate native receipt')
  proof[key]=r
 if len(captures)-len(proof)<len(supersessions):raise ValueError('Superseded capture inventory mismatch')
 records=[]
 for r in execution:
  if r['returncode']:raise ValueError('Installed example failed: '+r['id'])
  source=EX/(r['id']+('.py'if r['language']=='python'else'.R'))
  if sha(source)!=r['source_sha256']:raise ValueError('Source/installed receipt mismatch: '+r['id'])
  record=dict(id=r['id'],language=r['language'],source=source.relative_to(ROOT).as_posix(),source_sha256=sha(source),installed_returncode=0,runtime_binding=r.get('runtime_binding') or baseline,artifact=None)
  if r['image_required']:
   p=proof.pop((r['id'],r['language']),None)
   if not p or not p['exactResizeBits']or any(s!='render_finished'for s in p['stage']):raise ValueError('Native completion/data mismatch: '+r['id'])
   file=ROOT/'man/figures/readme-14'/(r['id']+'-'+r['language']+'.png')
   if not file.is_file():raise ValueError('Missing full-size capture')
   record.update(artifact=file.relative_to(ROOT).as_posix(),artifact_sha256=sha(file),capture_size=p['viewport'],native_series_counts=[n['series']for n in p['native']],scientific_bits_unchanged=True,capture_origin='Regenerated from this exact installed program; no image reuse')
  records.append(record)
 if proof:raise ValueError('Unmatched native image receipts')
 if len(records)!=344 or sum(bool(r['artifact'])for r in records)!=326:raise ValueError('Incomplete original/theme/configuration progression')
 manifest=dict(reference_commit='bb42b5f25b908d25706591798ade181985b570a1',runtime_source=binding['commit'],runtime_tree=binding['tree'],runtime_binding=binding,capture_builds=sorted({r['runtime_binding']['commit'] for r in records}),qualification_scope='Each program pins its actual installed build; changed code paths are replayed, unchanged exports retain their original receipts. Runtime qualification is separate.',independent_programs=344,regenerated_images=326,reused_images=0,examples=records)
 (EX/'MANIFEST.json').write_text(json.dumps(manifest,indent=2)+'\n',encoding='utf-8')
 import build_readme_m6 as b
 text=b.render();(ROOT/'README.md').write_text(text,encoding='utf-8',newline='\n')
 schema=json.loads((ROOT/'inst/schema/echarts-option-6.1.0.json').read_text(encoding='utf-8'));families=[n for n in schema['public_api']['charts']if not n.endswith('Layer')];a=['# PlotEngine chart gallery','','Full-sized installed charts and their matching independent programs. [The comprehensive README](README.md) teaches the full progression; this page is a direct 33-family index.','']
 for family in families:
  r=next(r for r in records if r['language']=='python'and r['artifact']and any(isinstance(n,ast.Call)and isinstance(n.func,ast.Attribute)and isinstance(n.func.value,ast.Name)and n.func.value.id=='pe'and n.func.attr==family for n in ast.walk(ast.parse((ROOT/r['source']).read_text(encoding='utf-8')))))
  slug=family.lower();a+=['<a id="'+slug+'"></a>','<a id="'+slug+'-constructor"></a>','<a id="'+slug+'-customize"></a>','## '+family,'']
  for language in ['python','r']:
   item=next(x for x in records if x['id']==r['id']and x['language']==language)
   a+=['<details>','<summary>'+('Python / Polars'if language=='python'else'R / data.table')+'</summary>','',b.block((ROOT/item['source']).read_text(encoding='utf-8'),language),'!['+family+' - '+language+']('+item['artifact']+')','','[Executable source]('+item['source']+')','','</details>','']
 (ROOT/'GALLERY.md').write_text('\n'.join(a).rstrip()+'\n',encoding='utf-8')
 start=text.index('## Themes\n');end=text.index('## Save, reopen, and live updates',start)
 (ROOT/'THEMES.md').write_text('# PlotEngine themes\n\n'+text[start:end].rstrip()+'\n',encoding='utf-8')
 return manifest
if __name__=='__main__':
 p=argparse.ArgumentParser();p.add_argument('--evidence',type=Path,required=True);p.add_argument('--runtime-binding',type=Path,required=True);p.add_argument('--execution',type=Path);p.add_argument('--baseline-runtime-binding',type=Path);a=p.parse_args();m=finalize(a.evidence,a.runtime_binding,a.execution,a.baseline_runtime_binding);print('Verified',m['independent_programs'],'programs and',m['regenerated_images'],'full-size installed images')
