"""Record evidence scope without relabeling carried baseline checks as new runs."""
import csv,json,re,hashlib
from pathlib import Path
root=Path('.qualification/v2');out=Path('dev/tools/visual_acceptance_v2/results');out.mkdir(exist_ok=True)
def result(name):
 text=(root/name).read_text(encoding='utf-8')
 return json.loads(text.split('### Result\n',1)[1].split('\n###',1)[0])
logs={'axes':'axis-browser-final.log','parallel':'parallel-browser-final.log','scientific':'scientific-browser.log','ternary':'ternary-browser-final.log','chord':'chord-browser.log','composition':'composition-browser.log','controls':'controls-browser.log','autoplots':'autoplots-browser.log','r_live':'live-r-browser-final.log','python_live':'python-live-after.log'}
evidence={k:result(v) for k,v in logs.items()}
comparison=result('comparison-browser.log');original=json.loads(Path('dev/tools/visual_acceptance/parallel-data.json').read_text());fields=list(original)[:10]
expected={k:original[k] for k in fields}
for row in comparison:
 source=row.pop('source');row['suppliedValuesUnchanged']=all(source[k]==expected[k] for k in fields)
 row['rows']=len(source[fields[0]]);row['inputSha256']=hashlib.sha256(Path('dev/tools/visual_acceptance/parallel-data.json').read_bytes()).hexdigest()
evidence['comparison']=comparison
for key,value in evidence.items():(out/(key+'.json')).write_text(json.dumps(value,indent=2),encoding='utf-8')
rows=list(csv.DictReader(Path('dev/tools/visual_acceptance/results/matrix.csv').open()))
for row in rows:row['provenance']='carried baseline; see 69bb7f7 dev/tools/visual_acceptance/HANDOFF.md';row['status']='prior evidence, not rerun'
bykey={(r['host'],r['family'],r['theme']):r for r in rows}
browser=evidence['scientific']+evidence['ternary']+evidence['chord']
for host in ['r','python']:
 for case in json.loads((root/'browser/scientific'/host/'matrix.json').read_text()):
  checked=[r for r in browser if r['host']==host and r['family']==case['family'] and r['theme']==case['theme']]
  # The final targeted Ternary run supersedes its initial observations.
  if case['family']=='ternary':checked=[r for r in evidence['ternary'] if r['host']==host and r['theme']==case['theme']]
  row=dict(host=host,**case,provenance='current installed candidate',browser='checked' if checked else 'unexecuted',widths='1200,768,390' if checked else '',browser_errors=sum(bool(r.get('errors') or r.get('failure')) for r in checked),overflow=sum(bool(r.get('overflow')) for r in checked),status='Codex callback-trust dependency' if case['constructor']=='failed' else 'constructor checked; pixel review is selective')
  if (host,case['family'],case['theme']) in {('r','ternary','journal'),('python','ternary','journal'),('r','vectors','blueprint'),('python','surfaceviews','nocturne'),('r','chord','nocturne'),('python','chord','journal')}:
   row['pixel']='inspected at 390px'
  bykey[(host,case['family'],case['theme'])]=row
rows=list(bykey.values());columns=['host','family','theme','constructor','browser','widths','browser_errors','overflow','pixel','provenance','status','error']
with (out/'matrix.csv').open('w',newline='',encoding='utf-8') as f:
 w=csv.DictWriter(f,fieldnames=columns,extrasaction='ignore');w.writeheader();w.writerows(rows)
tests={}
for host in ['r','python']:
 text=(root/('test-'+host+'-final.log')).read_text(encoding='utf-16-le')
 tests[host]=re.findall(r'\[ FAIL (\d+) \| WARN (\d+) \| SKIP (\d+) \| PASS (\d+) \] Done!',text) if host=='r' else re.findall(r'(\d+) passed in ([0-9.]+)s',text)
(out/'tests.json').write_text(json.dumps(tests,indent=2))
for host in ['r','python']:
 (out/('prior-archives-'+host+'.json')).write_bytes((root/('old-'+host+'.json')).read_bytes())
for kind in ['scientific','composition','axes','parallel']:
 path=root/('publish-'+kind+'-r.log')
 if path.exists():(out/('final-installed-r-'+kind+'.json')).write_text(json.dumps(result(path.name),indent=2))
print({'matrix_rows':len(rows),'tests':tests,'comparison_values':all(r['suppliedValuesUnchanged'] for r in comparison)})
