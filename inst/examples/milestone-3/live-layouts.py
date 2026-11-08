import sys,json,time,traceback,struct
from pathlib import Path
E=Path(sys.argv[1]);E.mkdir(parents=True,exist_ok=True)
import plotengine as vi
import polars as pl
d=pl.DataFrame(dict(id=['u0','u1','u2','u3'],x=[-0.,1.+2**-52,2.,3.],y=[2.,3.,4.,5.],other=[3.,4.,3.,2.],cohort=['A','A','B','B']))
a=vi.Lines(data=d,x='x',y=['y','other'],theme='nocturne',TitleParams=vi.TitleParams(text='Supplied grouped signal'),height=320)
b=vi.Points(data=d,x='x',y='y',theme='nocturne',TitleParams=vi.TitleParams(text='Supplied relationship'),height=320)
def linked(chart):
 spec=chart.to_spec();spec['interactions']={'selection':{'keys':['id'],'mode':'multiple'},'group':'m3-integrated'}
 return vi.from_spec(spec,{name:chart.data(name) for name in chart.data_refs})
a=linked(a);b=linked(b)
bars=vi.Bars(data=d,x='id',y='y',theme='nocturne',height=320)
funnel=vi.Funnel(data=pl.DataFrame({'stage':['Input','Retained'],'n':[8.,3.]}),label='stage',value='n',theme='nocturne',height=320)
w=vi.Display(main=a,support=vi.Display(points=b,bars=bars,columns=2),flow=funnel,layout=['main main support','flow flow support'],row_height=180)
vi.Display(a,b,bars,funnel,columns=2).export(E/'python-auto.html')
vi.Lines(data=d,x='x',y=['y','other'],group='cohort',theme='nocturne',TitleParams=vi.TitleParams(text='Supplied grouped signal'),height=320,display={'type':'grid','columns':2}).export(E/'python-facet.html')
with w.serve() as live:
 (E/'python-url.txt').write_text(live.url)
 print(live.url,flush=True)
 while not (E/'stop-python').exists():
  p=E/'python-command.json'
  if not p.exists():time.sleep(.05);continue
  request=json.loads(p.read_text());p.unlink();start=time.perf_counter()
  try:
   op=request['op']
   if op=='wide':out=live.relayout(layout=['main main flow','support support support'],timeout=12)
   elif op=='nested':out=live.relayout(view='support',columns=1,timeout=12)
   elif op=='reverse':out=live.relayout(layout=['main main support','flow flow support'],timeout=12)
   elif op=='edit':
    out=live.customize(view=('support','points'),title='Targeted after live relayout',timeout=12)
    out=live.wait_painted(out,index=1,timeout=12)
   elif op=='save':
    snap=live.snapshot(capture_position=True);snap.save(E/'live-layout.vi');reopened=vi.open_chart(E/'live-layout.vi')
    assert reopened.to_spec()==snap.to_spec()
    assert reopened.charts[0].data().equals(d)
    reopened.export(E/'python-reopened.html');out={'saved':True,'layout':snap.inspect()}
   else:raise ValueError(op)
   out={'ok':True,'receipt':out,'seconds':time.perf_counter()-start}
  except Exception as exc:out={'ok':False,'error':str(exc),'trace':traceback.format_exc()}
  (E/(request['name']+'.json')).write_text(json.dumps(out,ensure_ascii=True,indent=2))
