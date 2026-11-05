from pathlib import Path
import sys
import plotengine as p,polars as pl
E=Path(sys.argv[1]).resolve();E.mkdir(parents=True,exist_ok=True)
D=pl.DataFrame({'x':[-0.,1.,0.,1.],'y':[0.,0.,1.,1.],'z':[1.0000000000000002,2.,3.,4.]})
for f in ['Points3D','Surface3D','Bar3D']:
 c=getattr(p,f)(D,x='x',y='y',z='z',height=520);path=E/(f+'-final.json');p.Save(c,path);p.Export(p.Open(path),E/('final-python-'+f))
rows=[[-0.,1.,1.0000000000000002],[1.,2.,3.]]
c=p.NativeChart(series=[p.series(type='scatter3D',id='a',name='A',data=rows)],grid3D=p.grid3D(viewControl=p.viewControl(alpha=30,beta=25,distance=300)),xAxis3D=p.xAxis3D(type='value',min=-1,max=2),yAxis3D=p.yAxis3D(type='value'),zAxis3D=p.zAxis3D(type='value'),height=520)
p.Export(c,E/'final-explicit-camera')
