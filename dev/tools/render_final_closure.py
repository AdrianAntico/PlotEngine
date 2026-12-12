"""Installed public-package visual fixtures; pass a new external output directory."""
from pathlib import Path
import sys,json,polars as pl
import plotengine as pe
out=Path(sys.argv[1]).resolve();out.mkdir(parents=True,exist_ok=True)
records=[]
for theme in ('nocturne','editorial'):
    d=pl.DataFrame(dict(x=[0.,10.,0.,10.],y=[0.,0.,10.,10.],caption=['Left lower endpoint with literal {c} and full supplied label','Right lower endpoint with a long supplied label','Left upper endpoint with a long supplied label','Right upper endpoint with literal <b> markup'],other=[10.,10.,0.,0.]))
    g=pe.Points(d,x='x',y=['y','other'],theme=theme,LabelParams=pe.LabelParams(show=True,formatter='{@caption}',position='top'),TitleParams=pe.TitleParams(text='Exact supplied endpoint labels'))
    name='python-labels-'+theme;pe.Save(g,out/(name+'.json'));pe.Export(pe.Open(out/(name+'.json')),out/(name+'.html'));records.append(name)
    single=pe.Points(d,x='x',y='y',theme=theme,LabelParams=pe.LabelParams(show=True,formatter='{@caption}',position='top'),TitleParams=pe.TitleParams(text='Full supplied endpoint labels'))
    name='python-labels-single-'+theme;pe.Save(single,out/(name+'.json'));pe.Export(pe.Open(out/(name+'.json')),out/(name+'.html'));records.append(name)
    v=pe.Vectors(pl.DataFrame(dict(x=[-0.,0.,0.],y=[0.,0.,0.],xe=[4.,0.,1.],ye=[0.,1.0000000000000002,1.])),x='x',y='y',xend='xe',yend='ye',theme=theme,TitleParams=pe.TitleParams(text='Equal physical units: supplied vectors'))
    for mode in ('equal','auto'):
        h=pe.Update(v,aspect=mode,**({'GridParams':pe.GridParams(left=64,top=160,width='60%',height='30%')} if mode=='auto' else {}));name='python-vectors-'+mode+'-'+theme
        pe.Save(h,out/(name+'.json'));pe.Export(pe.Open(out/(name+'.json')),out/(name+'.html'));records.append(name)
    d=pl.DataFrame(dict(x=[0.,1.,0.,1.],y=[0.,0.,1.,1.],z=[0.,1.,2.,3.]))
    for family in ('Points3D','Path3D','Surface3D'):
        g=getattr(pe,family)(d,x='x',y='y',z='z',theme=theme,TitleParams=pe.TitleParams(text='A deliberately long scientific heading describing exact supplied three dimensional observations'))
        name='python-'+family+'-'+theme;pe.Save(g,out/(name+'.json'));pe.Export(pe.Open(out/(name+'.json')),out/(name+'.html'));records.append(name)
(out/'python-cases.json').write_text(json.dumps(records,indent=2))
print(records)
