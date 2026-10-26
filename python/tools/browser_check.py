from pathlib import Path
import subprocess,sys,re,json
root=Path(__file__).resolve().parents[1];out=root/'output/playwright';name=sys.argv[1]
r=subprocess.run(['C:/Program Files/nodejs/npx.cmd','--no-install','--package','@playwright/cli','playwright-cli','-s=vi-python','run-code','--filename',name+'.js'],cwd=out,capture_output=True,text=True,encoding='utf-8')
(out/(name+'.log')).write_text(r.stdout+r.stderr,encoding='utf-8')
match=re.search(r'### Result\s*\n(.*?)\n###',r.stdout,re.S)
if r.returncode or not match:print(r.stdout[-2000:]);raise SystemExit(1)
x=json.loads(match.group(1));(out/(name+'.json')).write_text(json.dumps(x,indent=2)+'\n',encoding='utf-8');print([(c['name'],c['pass']) for c in x['checks']]);print('errors',x.get('errors'));assert x['pass']
