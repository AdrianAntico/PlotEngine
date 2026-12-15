"""Alternate two installed versions without sharing interpreters or browser sessions."""
import json, os, sys, time, subprocess
from pathlib import Path
here=Path(__file__).resolve().parent
dest=Path(sys.argv[1]).resolve()
browser=sys.argv[2]
baseline=Path(sys.argv[3]).resolve()
previous_site=Path(sys.argv[4]).resolve()
dest.mkdir(parents=True)
results=[]
for n,old in enumerate([True,False,False,True,True,False]):
    folder=dest/str(n)
    folder.mkdir()
    source=baseline if old else here
    env=dict(os.environ)
    if old:
        env['PYTHONPATH']=str(previous_site)+os.pathsep+env.get('PYTHONPATH','')
    if (source/'day.csv').read_bytes()!=(here/'day.csv').read_bytes():
        raise ValueError('Different observations')
    html=folder/'index.html'
    with (folder/'run.log').open('w') as log:
        def run(py,script):
            subprocess.run([py,source/script,html],cwd=folder,env=env,check=True,stdout=log,stderr=subprocess.STDOUT)
        t=time.perf_counter()
        run(sys.executable,'build.py')
        publish=round(1000*(time.perf_counter()-t))
        run(browser,'check.py')
        run(browser,'paint.py')
    r=json.loads((folder/'results.json').read_text())
    assert len(r['tables'])==30 and r['charts']==33 and not r['errors']
    paint=json.loads((folder/'paint.json').read_text())
    assert len(paint)==30
    row=dict(old=old,publish=publish,open=r['open'][0],launch=r['launch'],investigate=r['investigation'],
             traverse=r['traversal'],panels=round(sum(x['all'] for x in paint)),size=html.stat().st_size)
    row['complete']=sum(row[k] for k in ('publish','open','launch','investigate','traverse'))
    results.append(row)
    print(row,flush=True)
    (dest/'paired.json').write_text(json.dumps(results,indent=2))
