"""Assemble the visual-first README only from verified installed atlas artifacts."""
from pathlib import Path
import argparse,hashlib,json,re,shutil,subprocess
ROOT=Path(__file__).resolve().parents[1]
EXAMPLES=ROOT/'inst/examples/plotengine/atlas'
FIG=ROOT/'man/figures/plotengine-atlas'
GROUPS={
 'Follow measurements and compare categories':['Areas','Lines','Bars','Points','Candles','Calendar','Pie'],
 'Read supplied distributions and evidence':['Histogram','Boxes','Distribution','Diagnostics','Forest','Gauge','Funnel'],
 'Explore multivariate and scientific geometry':['Heatmap','Parallel','Radar','Ternary','Surface3D','SurfaceViews','Points3D','Path3D','Bar3D','Vectors','Vectors3D'],
 'Trace relationships and hierarchies':['Network','Sankey','Chord','Tree','Treemap','Sunburst','Scene','Transitions'],
}

def sha(path):return hashlib.sha256(path.read_bytes()).hexdigest()
def result_files(directory):
 rows=[]
 for p in sorted(directory.glob('RESULT-*.txt')):
  s=p.read_text(encoding='utf-16').replace('\r\n','\n')
  rows+=json.loads(s.split('### Result\n')[1].split('\n### Ran')[0])
 return rows

def table(cells,columns=2):
 # A partial last row gets its own correctly sized table, never empty cells.
 tables=[]
 for i in range(0,len(cells),columns):
  row=cells[i:i+columns]
  if i and len(row)==columns:
   tables[-1]+='\n| '+' | '.join(row)+' |'
  else:
   tables.append('| '+' | '.join(row)+' |\n| '+' | '.join([':---:']*len(row))+' |')
 return '\n\n'.join(tables)

def build_thumbnails(assets):
 from PIL import Image,ImageChops,ImageOps
 folder=FIG/'thumbs';folder.mkdir(exist_ok=True)
 records=[]
 for row in assets:
  full=ROOT/row['image']
  assert sha(full)==row['sha256'],('image provenance changed',full)
  source=ROOT/row['source'];raw=source.read_bytes()
  assert row['source_sha256'] in (hashlib.sha256(raw).hexdigest(),hashlib.sha256(raw.replace(b'\r\n',b'\n')).hexdigest()),('example provenance changed',source)
  if full.suffix.lower()!='.png':continue
  image=Image.open(full).convert('RGB');paper=image.getpixel((0,0))
  # Trim only the uniform outer border, never internal plot/context pixels.
  bounds=ImageChops.difference(image,Image.new('RGB',image.size,paper)).getbbox() or (0,0,*image.size)
  pad=12;box=(max(0,bounds[0]-pad),max(0,bounds[1]-pad),min(image.width,bounds[2]+pad),min(image.height,bounds[3]+pad))
  content=ImageOps.contain(image.crop(box),(616,376),Image.Resampling.LANCZOS)
  thumb=Image.new('RGB',(640,400),paper);thumb.paste(content,((640-content.width)//2,(400-content.height)//2))
  target=folder/full.name;thumb.save(target,optimize=True)
  records.append(dict(thumbnail=target.relative_to(ROOT).as_posix(),sha256=sha(target),full_resolution=row['image'],full_sha256=sha(full),uniform_border_crop=list(box),size=[640,400],rule='Uniform outer-border trim, proportional fit, padded canvas; no stretching or internal cropping'))
 (EXAMPLES/'THUMBNAILS.json').write_text(json.dumps(records,indent=2)+'\n',encoding='utf-8')

def polish_document(text):
 import html
 def image(alt,path):
  target=FIG/'thumbs'/Path(path).name
  thumb=target.relative_to(ROOT).as_posix() if target.exists() else path
  return '<a href="'+html.escape(path,quote=True)+'"><img src="'+html.escape(thumb,quote=True)+'" alt="'+html.escape(alt,quote=True)+'" width="320"></a>'
 # GitHub supports ordinary links, tables, details and img width attributes.
 # No object-fit, grid CSS, styles or sanitized layout tricks are required.
 text=re.sub(r'\[!\[([^\]]*)\]\(([^)]+)\)\]\([^)]+\)',lambda m:image(m[1],m[2]),text)
 return re.sub(r'!\[([^\]]*)\]\(([^)]+)\)',lambda m:image(m[1],m[2]),text)

from check_plotengine_docs import check_documents

def assemble_documents(families,themes,motion):
 # Family source is complete and independently executable; technical depth is
 # organized by family, leaving the README an immediately scannable product.
 gallery=['# PlotEngine visual atlas','Every chart below is an actual installed-package render. Inputs are explicitly illustrative. No estimate, forecast, aggregation or scientific confidence is inferred.','[Opening gallery](README.md) / [Themes](THEMES.md) / [API workflows](docs/PUBLIC-API-WORKFLOWS.md)']
 for row in families:
  n=row['family'];slug=row['slug']
  gallery += [f'<a id="{slug}"></a>','## '+n,row['scope'],f'[Constructor & defaults](#{slug}-constructor) / [Inspect & customize](#{slug}-customize) / [R source](inst/examples/plotengine/atlas/{slug}.R) / [Python source](inst/examples/plotengine/atlas/{slug}.py)',f'<a id="{slug}-constructor"></a>','### Minimal constructor',table([f'![{n}, installed Python defaults](man/figures/plotengine-atlas/{slug}-minimal-python.png)',f'![{n}, installed R defaults](man/figures/plotengine-atlas/{slug}-minimal-r.png)'],2),f'<a id="{slug}-customize"></a>','### Typed configuration and retained customization',table([f'![{n}, installed Python customization](man/figures/plotengine-atlas/{slug}-customized-python.png)',f'![{n}, installed R customization](man/figures/plotengine-atlas/{slug}-customized-r.png)'],2)]
  for language,ext,fence in [('Python','py','python'),('R','R','r')]:
   text=(EXAMPLES/(slug+'.'+ext)).read_text(encoding='utf-8')
   gallery.append('<details><summary>'+language+': complete data, creation, configuration inspection and typed Update</summary>\n\n```'+fence+'\n'+text+'```\n\n</details>')
 (ROOT/'GALLERY.md').write_text(polish_document('\n\n'.join(gallery)+'\n'),encoding='utf-8')
 theme_doc=['# PlotEngine themes','Thirty-two maintained themes, shown on identical supplied observations and the same native three-panel composition. Themes change presentation; values and geometry remain supplied.','[Visual atlas](README.md) / [Theme inheritance source: Python](inst/examples/plotengine/atlas/lifecycle/inheritance.py) / [R](inst/examples/plotengine/atlas/lifecycle/inheritance.R)','## Inspect, derive, save and reuse']
 theme_doc.append(table([f'![{language}: {stage}](man/figures/plotengine-atlas/inheritance-{stage}-{language}.png)'for language in ['python','r']for stage in ['minimal','customized']],2))
 for ext,fence in [('py','python'),('R','r')]:
  theme_doc.append('```'+fence+'\n'+(EXAMPLES/'lifecycle'/('inheritance.'+ext)).read_text(encoding='utf-8')+'```')
 for row in themes:
  name=row['theme'];theme_doc += ['## '+name,table([f'![{name}, installed Python](man/figures/plotengine-atlas/{name}-theme-python.png)',f'![{name}, installed R](man/figures/plotengine-atlas/{name}-theme-r.png)'],2),f'[Python source](inst/examples/plotengine/atlas/themes/{name}.py) / [R source](inst/examples/plotengine/atlas/themes/{name}.R)']
 (ROOT/'THEMES.md').write_text(polish_document('\n\n'.join(theme_doc)+'\n'),encoding='utf-8')
 readme=['# PlotEngine','**Supplied data. Distinctive visual worlds. Canonical typed ECharts control.**','R with data.table. Python with Polars. Your observations, intervals and identities stay supplied.','[33-family atlas](#chart-atlas) / [Start here](#start-here) / [32 themes](#themes) / [Compose and explore](#compose-and-explore) / [API guide](docs/PUBLIC-API-WORKFLOWS.md) / [Reference](API.md) / [Verified scope](PLOTENGINE-API-CONSISTENCY.md)','## Chart atlas','Chart names open defaults and executable R/Python source. Thumbnails open full-resolution renders.']
 lookup={r['family']:r for r in families}
 for heading,names in GROUPS.items():
  readme.append('### '+heading)
  cells=[]
  for n in names:
   slug=lookup[n]['slug'];cells.append(f'**[{n}](GALLERY.md#{slug})**<br>[![{n}](man/figures/plotengine-atlas/{slug}-customized-python.png)](GALLERY.md#{slug})<br>[Create](GALLERY.md#{slug}-constructor) / [Customize](GALLERY.md#{slug}-customize) / [R](inst/examples/plotengine/atlas/{slug}.R) / [Python](inst/examples/plotengine/atlas/{slug}.py)')
  readme.append(table(cells))
 readme += ['## Start here','Create a chart from supplied columns. No session, registration or configuration object is required. Nocturne is the default.']
 for ext,fence in [('R','r'),('py','python')]:readme.append('<details open><summary>'+('R'if ext=='R'else'Python')+'</summary>\n\n```'+fence+'\n'+(ROOT/'inst/examples/plotengine'/('01.'+ext)).read_text(encoding='utf-8')+'```\n\n</details>')
 readme += ['### Three levels, one vocabulary','1. **Create:** `Lines`, `Forest`, `Surface3D` and the other supplied-data constructors.\n2. **Customize:** explicit typed `title`, `lineStyle`, `xAxis` / `yAxis`, `series` and nested native components. Your IDE exposes their signatures.\n3. **Author native detail:** `NativeChart` and typed ECharts configuration for independently configurable series, axes, materials, lights and cameras.','Use `Update` for an existing chart, targeted composition panel or live handle. Explicit caller configuration outranks generated defaults. Native component retirement uses `replaceMerge`; clearing live media/options requires explicit full replacement.','[Ten self-contained bilingual workflows](docs/PUBLIC-API-WORKFLOWS.md) cover multiple Y columns, multiple axes, mixed typed layers, targeted series edits, composition and persistence.','## Themes','The same observations and three-panel composition under every maintained theme, with explicit 460px child viewports. R retains its required provenance and unit context; native host geometry is recorded separately. Open a tile for full R/Python renders and executable source.']
 readme.append(table([f'**[{r["theme"]}](THEMES.md#{r["theme"]})**<br>[![{r["theme"]}](man/figures/plotengine-atlas/{r["theme"]}-theme-python.png)](THEMES.md#{r["theme"]})'for r in themes],3))
 readme += ['Start with `Theme("nocturne")`, derive an immutable value with typed overrides, inspect it, then `Save` / `Open` and reuse it across families. There is no global registration step. [Inheritance, targeted overrides and portable themes](THEMES.md#inspect-derive-save-and-reuse).','## Compose and explore','Assemble independent charts with `Display`: automatic grids, asymmetric bento layouts, nested boards, tabs and sections. Target a panel with `Update(view=...)`; supported linked selection uses explicitly supplied identities.','[Composition examples](docs/PUBLIC-API-WORKFLOWS.md#9-compose-multiple-charts) / [Multiple axes and layers](docs/PUBLIC-API-WORKFLOWS.md) / [Supplied-state World: Python](inst/examples/plotengine/atlas/lifecycle/world.py) / [R](inst/examples/plotengine/atlas/lifecycle/world.R)','World and Evolution traverse supplied states and scenarios. A position is not automatically calendar time. Scientific intervals retain their supplied meaning; a distribution mass is not a confidence interval. Captures record the last acknowledged native-painted scientific position, not an atomic camera, zoom or browser-focus snapshot.','## Keep editing','`Save` preserves editable charts and compositions. `Open` returns an editable value; `Export` produces the native browser artifact. A portable file does not authorize executable callbacks. Safe data-only export and interactive native charts have distinct contracts.','[Save/Open/Export](docs/PUBLIC-API-WORKFLOWS.md#10-save-and-export-results) / [API and language details](API.md) / [Representation contract](CONTRACT.md)','## Measured scope','The R 200-full-replacement workload is measured through real native completion, with source-specific profiles and exact values. Current timings, complete installed test totals and bounded limitations are recorded in [API and native qualification](PLOTENGINE-API-CONSISTENCY.md). No independent readiness certification is implied.','The generated naming audit accounts for all 980 predecessor constructors, 3,200 typed public parameter/callable pairs and 3,123 native typed fields. [Copy a parameter name and call it](docs/NATIVE-NAME-CONFIGURATION.md), recursively. Shared constructors retain native context refusals. Declaration checks are distinguished from actual native execution; every GL property and union arm is not individually certified.','## Reproduce the gallery','The [build guide](docs/BUILD-VISUAL-ATLAS.md) executes complete sources against installed packages, exports editable archives, captures native browser output and checks the source-to-image chain. The [machine-readable manifest](inst/examples/plotengine/atlas/BUILD-MANIFEST.json) records source and image hashes. Historical screenshots remain in Git history and separate historical documentation; they are not used as current atlas evidence.']
 if motion:readme.insert(readme.index('## Keep editing'),table([f'![{language}: supplied states and reversible scenarios](man/figures/plotengine-atlas/world-{language}.gif)'for language in motion],2))
 vectorized=ROOT/'docs/VECTORIZED-CONFIGURATION.md'
 if vectorized.exists():
  readme.insert(readme.index('## Start here'),vectorized.read_text(encoding='utf-8'))
  readme.insert(readme.index('## Chart atlas'),'[Configure one series or dozens](#configure-one-series-or-dozens)')
 (ROOT/'README.md').write_text(polish_document('\n\n'.join(readme)+'\n'),encoding='utf-8')
 check_documents(ROOT)


def main():
 p=argparse.ArgumentParser();p.add_argument('--documents-only',action='store_true');p.add_argument('--evidence',type=Path);p.add_argument('--runtime');p.add_argument('--artifacts',type=Path);p.add_argument('--bindings',type=Path);p.add_argument('--capture-reference');a=p.parse_args()
 if a.documents_only:
  manifest=json.loads((EXAMPLES/'BUILD-MANIFEST.json').read_text(encoding='utf-8'))
  families=json.loads((EXAMPLES/'MANIFEST.json').read_text(encoding='utf-8'));themes=json.loads((EXAMPLES/'themes/MANIFEST.json').read_text(encoding='utf-8'))
  assert len(families)==33 and len(themes)==32
  build_thumbnails(manifest['images'])
  motion={r['language']:{} for r in manifest['images'] if r['family']=='world'}
  assemble_documents(families,themes,motion)
  print('Regenerated documents from unchanged verified images; original capture identities preserved')
  return
 if a.evidence is None or a.runtime is None:p.error('--evidence and --runtime are required for a new atlas capture')
 locations=json.loads(a.artifacts.read_text(encoding='utf-8')) if a.artifacts else {}
 families=json.loads((EXAMPLES/'MANIFEST.json').read_text(encoding='utf-8'));themes=json.loads((EXAMPLES/'themes/MANIFEST.json').read_text(encoding='utf-8'))
 assert len(families)==33 and len(themes)==32
 assert set(sum(GROUPS.values(),[]))=={f['family']for f in families}
 FIG.mkdir(parents=True,exist_ok=True);assets=[];executions={}
 for group,rows in [('atlas',families),('themes',themes)]:
  for language,extension in [('python','py'),('R','R')]:
   location=locations.get(group+'-'+language,dict(exports=group+'-current/'+language,captures='captures-'+group+'-'+language))
   out=a.evidence/location['exports']
   execution=json.loads((out/'EXECUTION.json').read_text(encoding='utf-8'));executions[group+'-'+language]=execution
   assert len(execution['records'])==len(rows)
   proofs=result_files(a.evidence/location['captures'])
   assert len(proofs)==len(rows)*(2 if group=='atlas' else 1)
   assert all(r['status']=='PASS'for r in proofs),[r for r in proofs if r['status']!='PASS']
   by_id={r['id']:r for r in execution['records']}
   captured={r['id']:r for r in json.loads((a.evidence/location['captures']/'CASES.json').read_text(encoding='utf-8'))}
   assert {r['id']for r in proofs}==set(captured)
   for row in rows:
    slug=row.get('slug',row.get('theme'));source=EXAMPLES/('themes'if group=='themes'else '')/(slug+'.'+extension)
    assert by_id[slug]['status']=='PASS' and by_id[slug]['source_sha256']==sha(source),(slug,language,'source mismatch')
    for stage in (['minimal','customized']if group=='atlas'else ['theme']):
     case=slug+'-'+stage
     assert captured[case]['source_sha256']==sha(source),(case,language,'capture source mismatch')
     for width in [1140]:
      src=a.evidence/location['captures']/'screens'/(case+'-'+str(width)+'.png')
      assert src.read_bytes()[:8]==b'\x89PNG\r\n\x1a\n'
      name=slug+'-'+stage+'-'+language.lower()+'.png';dst=FIG/name;shutil.copyfile(src,dst)
      assets.append(dict(image=dst.relative_to(ROOT).as_posix(),sha256=sha(dst),family=slug,language=language,stage=stage,source=source.relative_to(ROOT).as_posix(),source_sha256=sha(source),artifact_sha256=sha(out/(case)/'index.html')))
 # Inheritance is executed through the same installed public lifecycle and
 # its before/after renders are kept separate from the built-in theme atlas.
 for language,extension in [('python','py'),('R','R')]:
  life=locations.get('lifecycle-'+language,dict(exports='lifecycle-current/'+language,captures='captures-lifecycle/'+language))
  execution=json.loads((a.evidence/life['exports']/'EXECUTION.json').read_text(encoding='utf-8'))
  life_proofs=result_files(a.evidence/life['captures']);assert len(life_proofs)==3 and all(r['status']=='PASS'for r in life_proofs)
  life_cases={r['id']:r for r in json.loads((a.evidence/life['captures']/'CASES.json').read_text(encoding='utf-8'))}
  for record in execution['records']:
   source=EXAMPLES/'lifecycle'/(record['id']+'.'+extension)
   assert record['status']=='PASS' and record['source_sha256']==sha(source)
  for stage in ['minimal','customized']:
   src=a.evidence/life['captures']/'screens'/('inheritance-'+stage+'-1140.png')
   assert src.read_bytes()[:8]==b'\x89PNG\r\n\x1a\n'
   dst=FIG/('inheritance-'+stage+'-'+language.lower()+'.png');shutil.copyfile(src,dst)
   source=EXAMPLES/'lifecycle'/('inheritance.'+extension)
   assert life_cases['inheritance-'+stage]['source_sha256']==sha(source)
   assets.append(dict(image=dst.relative_to(ROOT).as_posix(),sha256=sha(dst),family='inheritance',language=language,stage=stage,source=source.relative_to(ROOT).as_posix(),source_sha256=sha(source)))
 motion=locations.get('motion',{})
 for language,entry in motion.items():
  source=EXAMPLES/'lifecycle'/('world.py' if language=='python' else 'world.R')
  assert entry['source_sha256']==sha(source)
  src=a.evidence/entry['image'];assert src.read_bytes()[:6] in [b'GIF87a',b'GIF89a']
  dst=FIG/('world-'+language+'.gif');shutil.copyfile(src,dst)
  assets.append(dict(image=dst.relative_to(ROOT).as_posix(),sha256=sha(dst),family='world',language=language,stage='supplied-state-cycle',source=source.relative_to(ROOT).as_posix(),source_sha256=sha(source)))
 build_thumbnails(assets)
 assemble_documents(families,themes,motion)
 manifest={'runtime_commit':a.runtime,'capture_reference':a.capture_reference or a.runtime,'reference_repository':'AdrianAntico/VisualizationIntelligence','reference_main':'bb42b5f25b908d25706591798ade181985b570a1','R':'0.3.0','Python':'0.1.0','installed_execution':{key:{'package_version':'0.3.0' if key.endswith('-R') else '0.1.0','source_hashes':{row['id']:row['source_sha256'] for row in value['records']}}for key,value in executions.items()},'families':33,'themes':32,'images':assets,'runtime_bindings':json.loads((a.bindings if a.bindings else ROOT/'validation/performance-visual-10/RUNTIME-BINDINGS.json').read_text(encoding='utf-8')),'scope':'Installed example/archive execution and source-bound actual Chrome native resize captures; individual GL union arms and cross-platform certification are not claimed.'}
 (EXAMPLES/'BUILD-MANIFEST.json').write_text(json.dumps(manifest,indent=2)+'\n',encoding='utf-8')
 print('Assembled visual-first README:',len(assets),'verified images; 33 families; 32 themes')
if __name__=='__main__':main()
