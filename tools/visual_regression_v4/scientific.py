"""Targeted matrix: four representative themes; not exhaustive theme acceptance.
The prior cross-family matrix remains baseline evidence, not a new execution.
"""
from pathlib import Path
import json,polars as pl
import visualization_intelligence as vi
root=Path('.qualification/v4/browser/scientific/python');root.mkdir(parents=True,exist_ok=True)
cases={
 'ternary':vi.Ternary(pl.DataFrame({'a':[.7,.2,.1],'b':[.2,.5,.3],'c':[.1,.3,.6]}),'a','b','c'),
 'vectors':vi.Vectors(pl.DataFrame({'x':[0.,1.,2.],'y':[0.,1.,0.],'xe':[1.,2.,1.],'ye':[1.,0.,-1.]}),'x','y','xe','ye'),
 'surfaceviews':vi.SurfaceViews(pl.DataFrame({'x':[0.,1.,0.,1.],'y':[0.,0.,1.,1.],'z':[2.,4.,1.,3.]}),'x','y','z'),
 'chord':vi.Chord(pl.DataFrame({'id':['North','East','West']}),pl.DataFrame({'source':['North','East','West','North'],'target':['East','West','North','West'],'value':[12.,7.,9.,4.]}))}
rows=[]
for family,c in cases.items():
 for theme in ['nocturne','studio','editorial','journal']:
  row=dict(family=family,theme=theme,constructor='passed',pixel='uninspected')
  try:
   styled=c.customize(theme=theme)
   if theme in ['nocturne','studio','editorial','journal']:
    styled.export(root,overwrite=True);(root/'index.html').replace(root/f'{family}__{theme}.html')
  except Exception as e:row.update(constructor='failed',error=str(e))
  rows.append(row)
(root/'matrix.json').write_text(json.dumps(rows,indent=2))
print([r for r in rows if r['constructor']=='failed'])
