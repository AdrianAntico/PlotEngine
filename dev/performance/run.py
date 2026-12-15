"""Run from a directory outside the checkout with installed packages."""
import argparse,sys,subprocess,json,os,time
from pathlib import Path
here=Path(__file__).resolve().parent
a=argparse.ArgumentParser()
a.add_argument("root",type=Path)
a.add_argument("--browser-python",default=sys.executable)
a.add_argument("--stage",choices=["publish","reader","all"],default="all")
a.add_argument("--cases",nargs="+",default=["volume10000","volume100000","volume1000000","charts100","charts500","charts1000"])
a.add_argument("--runs",type=int,default=3)
a.add_argument("--hosts",nargs="+",default=["py","r"])
args=a.parse_args()
if sys.flags.optimize or os.getenv("PYTHONOPTIMIZE"):
    raise SystemExit("Run with Python assertions enabled")
if args.runs < 1:
    raise SystemExit("At least one trial is required")
root=args.root.resolve()
root.mkdir(exist_ok=True,parents=True)
fail=[]
for case in args.cases:
    kind=case.rstrip("0123456789")
    n=int(case[len(kind):])
    for i in range(args.runs):
        for host in args.hosts[::1 if i%2==0 else -1]:
            out=root/case/host
            out.mkdir(exist_ok=True,parents=True)
            def run(task,cmd):
                print(case,host,task,i,flush=True)
                t=time.perf_counter()
                log=out/f"{task}-{i}.log"
                if log.exists():
                    raise FileExistsError(f"Use a new output directory to preserve {log}")
                with log.open('w') as f:
                    try:
                        subprocess.run(cmd,check=True,stdout=f,stderr=subprocess.STDOUT,cwd=out,timeout=360)
                    except (subprocess.SubprocessError,OSError) as exc:
                        print(str(exc),log,flush=True)
                        fail.append(str(log))
                        return False
                return round((time.perf_counter()-t)*1000,1)
            if args.stage!="reader":
                cmd=([sys.executable,here/'publish.py'] if host=="py" else ["Rscript",here/'publish.R'])
                elapsed=run("publisher",cmd+[out,kind,str(n),here/'template.html'])
                if not elapsed:continue
                stages=json.loads((out/'publish.json').read_text())
                (out/f'publisher-{i}.json').write_text(json.dumps(dict(process=elapsed,stages=stages,
                    html=(out/'index.html').stat().st_size,charts=(out/'charts.json').stat().st_size if kind=='charts' else 0)))
            if args.stage!="publish":
                modes=(['direct','cache'][::1 if i%2==0 else -1] if kind=="charts" else
                       ['volume','long'] if n==10000 and i==0 else ['volume'])
                for mode in modes:
                    run(mode,[args.browser_python,here/"browser.py",out,mode,str(i),str(n if kind=="volume" else 10000)])
if fail:sys.exit(str(fail))
