from pathlib import Path
import json,subprocess,sys,os
root=Path(sys.argv[1]);source=Path(sys.argv[2]);label=sys.argv[3]
files=[p.name for p in sorted((root/'gallery').glob('*.html')) if not sys.argv[4:] or any(p.name.startswith(x+'-') for x in sys.argv[4:])]
if os.environ.get('VI_BROWSER_TASKS'):files=[f for f in files if f.split('-',1)[1].removesuffix('.html') in os.environ['VI_BROWSER_TASKS'].split(',')]
if (root/('BROWSER_'+label+'.json')).exists():raise SystemExit('Refusing to overwrite prior browser result '+label)
js=source.read_text().replace('FILES',json.dumps(files)).replace('http://127.0.0.1:27945/gallery/',os.environ.get('VI_BENCHMARK_URL_BASE','http://127.0.0.1:27945/gallery/'))
(root/('BROWSER_'+label+'.js')).write_text(js)
p=subprocess.run([r'C:/Program Files/nodejs/npx.cmd','--no-install','--package','@playwright/cli','playwright-cli','-s=vi-competitive-1','run-code','--filename',str(root/('BROWSER_'+label+'.js'))],capture_output=True,text=True,encoding='utf-8')
(root/('BROWSER_'+label+'.log')).write_text(p.stdout+p.stderr)
if p.returncode:raise SystemExit(p.returncode)
text=p.stdout.split('### Result\n',1)[1].split('\n###',1)[0]
r=json.loads(text);(root/('BROWSER_'+label+'.json')).write_text(json.dumps(r,indent=2))
print(json.dumps({'pages':len(r),'passed':sum(x['pass'] for x in r),'failures':[{'file':x['file'],'checks':x.get('checks'),'error':x.get('error'),'errors':x.get('errors'),'assets':x.get('assets')} for x in r if not x['pass']]},indent=2))
