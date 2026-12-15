"""Run the PRF workload on a fresh installed environment, outside the checkout."""
import argparse
import hashlib
from importlib.metadata import version
import json
import os
from importlib.util import find_spec
from pathlib import Path
import platform
from statistics import median
import subprocess
import sys
from time import perf_counter

here=Path(__file__).resolve().parent
args=argparse.ArgumentParser(description=__doc__)
args.add_argument('output',type=Path)
args.add_argument('--browser-python',default=sys.executable)
args.add_argument('--baseline',type=Path,help='Previous qualified result.json on the same machine')
opts=args.parse_args()
out=opts.output.resolve()
out.mkdir(exist_ok=False,parents=True)
html=out/'index.html'


def run(script, browser=False):
    t=perf_counter()
    command = [opts.browser_python if browser else sys.executable, here/script]
    if script != "verify_bundle.py":
        command.append(html)
    subprocess.run(command,check=True,cwd=out)
    return round((perf_counter()-t)*1000,1)


def read(name):
    return json.loads((out/name).read_text())


def sha(f):
    return hashlib.sha256(f.read_bytes()).hexdigest()


def require(condition,message):
    if not condition:
        raise RuntimeError(message)


for package in ('plotengine','tableengine','textengine','diagramengine'):
    require(not Path(find_spec(package).origin).resolve().is_relative_to(here.parents[1]),'Use installed wheels')
require(not sys.flags.optimize and not os.getenv('PYTHONOPTIMIZE'), 'Run with assertions enabled')
publication=[]
trials=[]
for i in range(3):
    publication.append(run('build.py'))
    run('check.py',True)
    run('paint.py',True)
    trial=read('results.json')
    trial['frames']=read('paint.json')
    require(len(trial['frames'])==len(trial['tables'])==30 and trial['charts']==33
            and len(trial['visits'])==7 and not trial['errors'], 'Incomplete traversal')
    trial['html_sha256']=sha(html)
    trials.append(trial)
run('audit.py')
run('verify_bundle.py')
run('interactions.py',True)
run('profile_panels.py',True)
run('stress.py',True)
run('lifecycle.py',True)
stress=read('stress.json')
require(stress['mounts']==3 and stress['themeRemounts']==0 and len(stress['filters'])==12
        and not stress['errors'], 'Unexpected reader or theme rebuild')
require(len(stress['heap'])==5 and stress['heap'][-1]-stress['heap'][1]<8*1024**2,
        'Repeated filters retained at least 8 MiB after warmup')
metrics={
    'publish':median(publication),
    'open':median(t['open'][0] for t in trials),
    'investigation':median(t['investigation'] for t in trials),
    'traversal':median(t['traversal'] for t in trials),
    'panels':median(sum(r['all'] for r in t['frames']) for t in trials),
    'first_panel':median(t['frames'][0]['all'] for t in trials),
    'panel_p95':sorted(r['all'] for t in trials for r in t['frames'])[85],
    'filter_p95':max(stress['filters']),
    'complete':median(pub+t['launch']+t['open'][0]+t['investigation']+t['traversal'] for pub,t in zip(publication,trials)),
}
result=dict(dimension='PRF',scope='Python offline decomposition',system=platform.platform(),cpu=platform.processor(),
            python=sys.version,chromium=stress['chromium'],source=sha(here/'day.csv'),
            html=sha(html),bytes=html.stat().st_size,
            packages={name:version(name) for name in ['plotengine','tableengine','diagramengine','textengine-py','polars','numpy']},
            publication_ms=publication,trials=trials,stress=stress,median_ms=metrics)
budgets={'publish':12000,'open':950,'investigation':2200,'traversal':9000,'panels':4000,
         'first_panel':1100,'panel_p95':200,'filter_p95':450,'complete':24000}
if opts.baseline:
    previous=json.loads(opts.baseline.read_text())
    for key in ('system','cpu','python','chromium','source','scope'):
        require(previous[key]==result[key], 'Unmatched benchmark '+key)
    require(previous['passed'], 'Baseline did not qualify')
    for key in budgets:
        budgets[key]=min(budgets[key],previous['median_ms'][key]*1.15)
failures=[k for k,v in metrics.items() if v>budgets[k]]
if result['bytes']>15000000:
    failures.append('bytes')
result.update(limits_ms=budgets,failures=failures,passed=not failures)
(out/'result.json').write_text(json.dumps(result,indent=2))
print(metrics)
require(not failures,'PRF budget exceeded: '+', '.join(failures))
