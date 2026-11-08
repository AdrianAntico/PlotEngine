from pathlib import Path
import json,sys,datetime
import polars as pl
import plotengine as vi
root=Path(sys.argv[1]);root.mkdir(parents=True,exist_ok=True)
d=pl.DataFrame(dict(x=[0.,1.,0.,1.],y=[0.,0.,1.,1.],z=[0.,1.,2.,3.],path=['A']*4,xe=[1.,2.,1.,2.],ye=[1.,1.,2.,2.],ze=[1.,2.,3.,4.]))
cases=dict(surface=vi.Surface3D(d,'x','y','z',zlim=(-1,3),z_formatter='{value} m'),points=vi.Points3D(d,'x','y','z',zlim=(-1,3)),path=vi.Path3D(d,'x','y','z',path='path',zlim=(-1,3)),vectors=vi.Vectors3D(d,'x','y','z','xe','ye','ze',zlim=(-1,4)))
rows={}
for family,a in cases.items():
 for theme in ['nocturne','studio','editorial']:
  name=f'{family}-{theme}'
  try:
   b=a.customize(theme=theme).customize(z_label='Supplied depth (m)',font_family='Georgia').customize(theme=theme)
   axis=b._option['zAxis3D'];axis=axis[0] if isinstance(axis,list) else axis
   assert axis['min']==-1
   assert [s.get('data') for s in a._option['series']]==[s.get('data') for s in b._option['series']]
   b.save(root/f'{name}.vi',overwrite=True);b=vi.open_chart(root/f'{name}.vi');b.export(root/name)
   rows[name]=dict(status='passed',axis=axis)
  except Exception as e:rows[name]=dict(status='failed',error=str(e))
dates=pl.DataFrame(dict(date=[datetime.date(2026,1,1)+datetime.timedelta(days=i) for i in range(8)],value=[2,4,3,7,5,6,4,8]))
for theme in ['nocturne','studio','editorial']:
 c=vi.Lines(dates,'date','value',theme=theme,TitleParams=vi.TitleParams(text='Supplied daily observations'),height=600);c.export(root/f'dates-{theme}')
 rows[f'dates-{theme}']=dict(gap=c._option['xAxis'].get('nameGap'))
(root/'results.json').write_text(json.dumps(rows,indent=2))
