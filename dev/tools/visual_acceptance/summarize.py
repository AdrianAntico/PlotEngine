import json,csv,collections,math
from pathlib import Path
root=Path('.qualification/responsive');dest=Path('dev/tools/visual_acceptance/results');dest.mkdir(exist_ok=True)
def result(p):return json.JSONDecoder().raw_decode(p.read_text().split('### Result\n')[1])[0]
def contrast(a,b):
 def light(c):
  if not isinstance(c,str) or len(c)!=7:return None
  rgb=[int(c[i:i+2],16)/255 for i in [1,3,5]];rgb=[v/12.92 if v<=.04045 else ((v+.055)/1.055)**2.4 for v in rgb];return sum(x*y for x,y in zip(rgb,[.2126,.7152,.0722]))
 try:x,y=light(a),light(b);return round((max(x,y)+.05)/(min(x,y)+.05),2)
 except:return None
allrows=[];summary={}
for host in ['python','r']:
 paths=list(root.glob('final-'+host+'-*.log'))
 browser=sum((result(p) for p in paths),[])
 if len(browser)!=432:raise RuntimeError((host,len(browser)))
 constructors=json.loads((root/'final'/host/'constructor-matrix.json').read_text())
 for row in constructors:
  hits=[b for b in browser if b['family']==row['family'] and b['theme']==row['theme']]
  row.update(host=host,browser='checked' if hits else 'untested',widths='1200,768,390' if hits else '',browser_errors=sum(bool(b.get('failure') or b.get('errors')) for b in hits),overflow=sum(bool(b.get('overflow')) for b in hits),pixel='uninspected')
  allrows.append(row)
 summary[host]={'constructor_cases':len(constructors),'constructor_failures':sum(r['constructor']!='passed' for r in constructors),'browser_cases':len(browser),'cases_with_errors':dict(collections.Counter(b['family'] for b in browser if b.get('errors') or b.get('failure'))),'horizontal_page_overflow':sum(bool(b.get('overflow')) for b in browser)}
 for b in browser:
  for c in b.get('chartsInfo',[]):c['foreground_contrast']=contrast(c.get('text'),c.get('paper'))
 (dest/(host+'-browser.json')).write_text(json.dumps(browser,indent=2))
# These final captures were actually inspected, not inferred from render success.
inspected={'python':{('candles','journal'),('forest','journal')},'r':{('candles','journal'),('forest','journal'),('parallel','journal')}}
for r in allrows:
 if (r['family'],r['theme']) in inspected[r['host']]:r['pixel']='390 inspected'
with (dest/'matrix.csv').open('w',newline='') as f:
 writer=csv.DictWriter(f,fieldnames=['host','family','theme','constructor','browser','widths','browser_errors','overflow','pixel'],extrasaction='ignore');writer.writeheader();writer.writerows(allrows)
(dest/'summary.json').write_text(json.dumps(summary,indent=2));print(summary)
