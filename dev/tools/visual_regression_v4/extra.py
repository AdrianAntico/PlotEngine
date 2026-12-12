from pathlib import Path
import polars as pl,json
import plotengine as vi
root=Path('.qualification/v4/browser/extra-checked/python');root.mkdir(parents=True,exist_ok=True)
nodes=pl.DataFrame(dict(id=['root','north','south','east','west'],label=['Supplied regional network','Northern operations','Southern operations','Eastern observations','Western observations'],parent=[None,'root','root','north','south']))
edges=pl.DataFrame(dict(source=['root','root','north','south'],target=['north','south','east','west'],value=[12,9,7,6]))
d=pl.DataFrame(dict(x=list(range(1,9)),y=[2,4,3,7,5,6,4,8],volume=[1200,1500,1300,1800,1700,1600,1900,2200]))
cases=dict(tree=lambda:vi.Tree(nodes,label='label',theme='editorial'),network=lambda:vi.Network(nodes,edges,theme='journal'),calendar=lambda:vi.Calendar(pl.DataFrame(dict(day=['2026-01-01','2026-01-03','2026-02-01'],value=[2,None,7])),'day','value',theme='studio'),long=lambda:vi.Lines(d,'x','y',layers=[vi.layer(y='volume',type='bar',axis=1,name='Supplied volume from Northern operations')],secondary_label='Volume (L)',TitleParams=vi.TitleParams(text='Supplied observations across regions and reporting periods'),native=dict(title=dict(subtext='Illustrative supplied observations; no scientific estimates. Source: unspecified; currentness: unknown')),height=600))
results={}
for name,make in cases.items():
 try:
  c=make();c.save(root/f'{name}.vi',overwrite=True);vi.open_chart(root/f'{name}.vi').export(root/name);results[name]=dict(status='passed')
 except Exception as e:results[name]=dict(status='failed',error=str(e))
(root/'results.json').write_text(json.dumps(results,indent=2))
