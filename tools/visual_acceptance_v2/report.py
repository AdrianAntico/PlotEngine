"""Package original browser PNG bytes; never redraw or retouch product output."""
from pathlib import Path
import json,base64,hashlib,html
root=Path('tools/visual_acceptance_v2');shots=Path('output/playwright/visual-v2')
publication=json.loads(Path('.qualification/v2/publication.json').read_text())
groups=[
 ('Identical prepared observations: 390px', [('autoplots-dark-390.png','AutoPlots dark: native defaults; ten dimensions, 640 observations.'),('comparison-python-390.png','Installed Python VI: full mobile dimension labels; unchanged supplied values.'),('comparison-r-390.png','Installed R VI: labels improve, but the ungrouped later-segment defect remains visible.')]),
 ('Desktop comparison', [('autoplots-dark-1200.png','AutoPlots dark at 1200px.'),('comparison-python-1200.png','Python VI at 1200px; native horizontal presentation.')]),
 ('Secondary axes and independent panels', [('axis-r-bar-390.png','R mixed Lines/Bars: independent temperature and Volume (L) axes.'),('composition-python-grid.png','Python Group + Display after save/reopen: right-axis title margin.'),('composition-r-nested.png','R asymmetric nested tabs/sections after save/reopen: legends clear the source caption.')]),
 ('Scientific theme corrections', [('ternary-r-journal-390.png','R Journal: all component labels follow the active theme, including the top corner.'),('ternary-python-journal-390.png','Python Journal: projected coordinate labels removed; supplied components remain in tooltips.'),('vectors-r-blueprint-390.png','R Blueprint supplied vectors: existing geometry, themed presentation.'),('surfaceviews-python-nocturne-390.png','Python Nocturne SurfaceViews: existing independent scientific panels. R customization dependency is unresolved.'),('chord-python-journal-390.png','Python Journal Chord through the newly integrated public constructor.'),('chord-r-nocturne-390.png','R Nocturne Chord; no constructor or geometry changes.')]),
 ('Live operation and constrained width', [('live-r-secondary.png','R/Shiny theme, semantic line-width customization and save/reopen. Theme remounts; subsequent edit retains the new instance.'),('live-python-secondary.png','Python live theme/customization/reopen update: remount confirmed; supplied values unchanged.'),('parallel-r-320.png','Grouped R Parallel at 320px: all dimensions retained; native brushing exercised.')])]
manifest=[]
def figure(name,caption):
 data=(shots/name).read_bytes();digest=hashlib.sha256(data).hexdigest();manifest.append(dict(file=name,sha256=digest,bytes=len(data)))
 uri='data:image/png;base64,'+base64.b64encode(data).decode()
 return '<figure><a href="'+uri+'" target="_blank"><img src="'+uri+'" alt="'+html.escape(caption)+'"></a><figcaption>'+html.escape(caption)+'<br><small>'+name+' · SHA256 '+digest+'</small></figcaption></figure>'
body=''.join('<section><h2>'+title+'</h2><div class="figures">'+''.join(figure(*item) for item in items)+'</div></section>' for title,items in groups)
tests=json.loads((root/'results/tests.json').read_text())
def download(path,label,mime):
 b=path.read_bytes();return '<a download="'+path.name+'" href="data:'+mime+';base64,'+base64.b64encode(b).decode()+'">'+label+'</a>'
commit=publication['commit'];repo='https://github.com/AdrianAntico/VisualizationIntelligence/blob/'+commit+'/'
sources=''.join('<li><a href="https://github.com/AdrianAntico/AutoPlots/blob/fd94ec27898eaadb01b1351044cb1fab1591bae3/R/'+p+'">AutoPlots '+p+'</a></li>' for p in ['PlotFunctions_NEW.R','theme_helpers.R','revised_echarts4r_functions.R'])
repro=''.join('<details><summary>'+p.name+'</summary><pre>'+html.escape(p.read_text(encoding='utf-8'))+'</pre></details>' for p in sorted(root.glob('*')) if p.suffix in ['.R','.py','.js'] and p.name not in ['report.py','summarize.py'])
doc='''<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>VI Visual Acceptance 2.0 — installed evidence</title><style>
body{margin:0;background:#f4f2ee;color:#20262b;font:16px/1.55 system-ui,sans-serif}main{max-width:1360px;margin:auto;padding:32px}h1{font-size:36px;line-height:1.1}h2{margin-top:40px}a{color:#125b8c}section,details{background:white;border:1px solid #d9d7d2;border-radius:12px;padding:22px;margin:20px 0}.figures{display:grid;grid-template-columns:repeat(auto-fit,minmax(340px,1fr));gap:24px}figure{margin:0;min-width:0}img{display:block;max-width:100%;height:auto;margin:auto}figcaption{padding:12px 0}small{font-size:11px;overflow-wrap:anywhere}pre{white-space:pre-wrap;overflow-wrap:anywhere;font-size:13px}.limit{border-left:5px solid #9d452e;padding-left:20px}code{overflow-wrap:anywhere}@media(max-width:600px){main{padding:14px}.figures{display:block}figure{margin-bottom:28px}h1{font-size:28px}}</style><main>
<h1>Visual Acceptance & Responsive Excellence 2.0</h1>
<p>Actual installed R and Python browser output. Original PNG bytes are embedded; click an image to open its original pixels. This is task acceptance evidence, not the product gallery.</p>
<p class="limit"><strong>Delivered styling improvements do not erase functional limits.</strong> Ungrouped R Parallel still omits later rendered segments despite retaining all dimensions and values. R SurfaceViews theme customization/export fails a callback-trust check. The report preserves those findings and does not claim universal superiority or a numerical quality score.</p>'''
doc+='<h2>Verified publication</h2><pre>'+html.escape(json.dumps(publication,indent=2))+'</pre>'
doc+='<p><a href="'+repo+'tools/visual_acceptance_v2/HANDOFF.md">Source-bound integration handoff</a> · '+download(root/'results/matrix.csv','Download acceptance matrix','text/csv')+' · '+download(Path('tools/visual_acceptance/parallel-data.json'),'Download identical prepared observations','application/json')+'</p>'
doc+='<p>The matrix distinguishes carried 69bb7f7 baseline evidence from current execution. New scientific checks cover four families × 32 themes × two hosts; anchor-theme browser checks cover 1200/768/390px. Other cells are not relabeled as newly tested or visually inspected. Focused test results:</p><pre>'+html.escape(json.dumps(tests,indent=2))+'</pre>'
doc+='<h2>Maintained comparison sources</h2><ul>'+sources+'</ul><p>The comparison uses the same 640 prepared observations, ten dimensions, 650px chart height and matching viewport sizes. Native domain and serialization defaults are retained. AutoPlots uses string-formatted coordinates; VI browser readbacks retain the supplied numeric values. Grouped VI is separate evidence.</p>'
doc+=body+'<section><h2>Full handoff and limitations</h2><pre>'+html.escape((root/'HANDOFF.md').read_text())+'</pre></section><section><h2>Reproducible fixtures and browser operations</h2>'+repro+'</section>'
doc+='<details><summary>Original-pixel hashes</summary><pre>'+html.escape(json.dumps(manifest,indent=2))+'</pre></details></main></html>'
output=Path('.qualification/v2/visual-acceptance-2.html');output.write_text(doc,encoding='utf-8')
Path('.qualification/v2/report-manifest.json').write_text(json.dumps(manifest,indent=2))
print(json.dumps({'report':str(output),'bytes':output.stat().st_size,'images':len(manifest),'commit':commit}))
