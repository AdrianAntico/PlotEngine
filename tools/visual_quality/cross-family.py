import sys,json
from pathlib import Path
import polars as pl
import visualization_intelligence as vi
out=Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=True)
d=pl.DataFrame(json.loads(Path('tools/visual_quality/cross-family-data.json').read_text()))
for name,part,kw in [('parallel',d,{}),('parallel_sparse',d.head(8),{}),('parallel_group',d,{'group':'cohort'}),('parallel_long',d.head(8),{'labels':['Supplied station '+str(i) for i in range(1,7)]})]:
 for design in [None,'journal','aurora']:
  settings={} if design is None else {'design':design}
  chart=vi.Parallel(part,variables=['x'+str(i) for i in range(1,7)],id='id',height=560,**kw,**settings)
  (out/(name+'_'+str(design)+'.html')).write_text(chart.to_html(),encoding='utf-8')
for mode in ['grid','tabs','sections']:
 chart=vi.Parallel(d,variables=['x'+str(i) for i in range(1,7)],id='id',group='cohort',display=mode)
 (out/('parallel_'+mode+'.html')).write_text(chart.to_html(),encoding='utf-8')
print('Python parallel fixtures rendered')

tree=pl.DataFrame({'id':['root','a','b'],'parent':[None,'root','root'],'value':[100,60,40],'label':['All','North','South']})
for name in vi.designs().inspect():
    chart=vi.Display(vi.Parallel(d,variables=['x'+str(i) for i in range(1,7)],group='cohort',design=name,height=420),vi.Treemap(tree,roots=['root'],label='label',design=name,height=360),columns=1)
    (out/('theme_'+name+'.html')).write_text(chart.to_html(),encoding='utf-8')

compositions=pl.DataFrame({'a':[.7,.2,.1],'b':[.2,.5,.3],'c':[.1,.3,.6]})
vectors=pl.DataFrame({'x':[0.,1.,2.],'y':[0.,1.,0.],'xe':[1.,2.,1.],'ye':[1.,0.,-1.]})
surface=pl.DataFrame({'x':[0.,1.,0.,1.],'y':[0.,0.,1.,1.],'z':[2.,4.,1.,3.]})
for name,chart in {'ternary':vi.Ternary(compositions,'a','b','c'),'vectors':vi.Vectors(vectors,'x','y','xe','ye'),'surfaceviews':vi.SurfaceViews(surface,'x','y','z')}.items():
    (out/(name+'.html')).write_text(chart.to_html(),encoding='utf-8')
