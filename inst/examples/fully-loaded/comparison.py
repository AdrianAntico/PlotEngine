"""Runnable VI-only comparison. Strategies are experiments, not new public profiles."""
from pathlib import Path
from datetime import datetime,timedelta
import json,time,sys,hashlib
import polars as pl
import visualization_intelligence as vi

def build(directory,fixture_root):
 out=Path(directory);out.mkdir(parents=True,exist_ok=True)
 def line(n):
  return pl.DataFrame({'x':[(datetime(2024,1,1)+timedelta(minutes=i)).isoformat()for i in range(n)],'y':[20+(i%17)*.4+(i%7)*.15 for i in range(n)],'plan':[22+(i%19)*.2 for i in range(n)]})
 small=pl.DataFrame({'x':['North','South','East','West','Central','Online'],'y':[21.,34.,-0.,1.0000000000000002,29.,42.]})
 large=pl.DataFrame({'x':['Location '+str(i+1)for i in range(120)],'y':[float(10+i%31)for i in range(120)]})
 scatter=pl.DataFrame({'id':[str(i)for i in range(180)],'x':[float(i%30)for i in range(180)],'y':[float((i*13)%47)for i in range(180)]})
 density=pl.DataFrame({'x':[-3.,-2.,-1.,0.,1.,2.,3.],'y':[.01,.05,.2,.4,.2,.05,.01]})
 heat=pl.DataFrame({'x':[str(x)for y in range(8)for x in range(12)],'y':[str(y)for y in range(8)for x in range(12)],'z':[float((x*7+y*3)%37)for y in range(8)for x in range(12)]})
 nodes=pl.DataFrame({'id':[str(i)for i in range(8)],'label':['Unit '+str(i+1)for i in range(8)],'px':[float(i%4)for i in range(8)],'py':[float(i//4)for i in range(8)]})
 links=pl.DataFrame({'source':['0','1','2','3','4','5'],'target':['4','4','5','5','6','7'],'weight':[2.,3.,4.,5.,5.,9.]})
 spatial=pl.DataFrame({'x':[float(i%3)for i in range(27)],'y':[float((i//3)%3)for i in range(27)],'z':[float(i//9)for i in range(27)]})
 phase=pl.read_csv(Path(fixture_root)/'spectacular-worlds/phase.csv',schema_overrides={'frequency':pl.String}).filter((pl.col('direction')=='right')&pl.col('shift').is_in([0,7,8]))
 datasets={'small':small,'large':large,'sparse':line(36),'medium':line(120),'dense':line(720),'area':line(96),'scatter':scatter,'density':density,'heat':heat,'nodes':nodes,'links':links,'spatial':spatial,'phase':phase}
 for n,d in datasets.items():d.write_json(out/(n+'.json'))
 def factories():
  return {
   'categorical-small':lambda:vi.Bars(data=small,x='x',y='y'),
   'categorical-large':lambda:vi.Bars(data=large,x='x',y='y'),
   'sparse-line':lambda:vi.Lines(data=datasets['sparse'],x='x',y=['y','plan']),
   'medium-line':lambda:vi.Lines(data=datasets['medium'],x='x',y=['y','plan']),
   'dense-line':lambda:vi.Lines(data=datasets['dense'],x='x',y=['y','plan']),
   'area':lambda:vi.Areas(data=datasets['area'],x='x',y=['y','plan']),
   'scatter':lambda:vi.Points(data=scatter,x='x',y='y',keys='id'),
   'distribution':lambda:vi.Distribution(density,'x','y',kind='density'),
   'heatmap':lambda:vi.Heatmap(heat,'x','y','z'),
   'mixed':lambda:vi.Bars(data=datasets['sparse'],x='x',y='y',layers=[vi.layer('plan',type='line',name='Supplied plan')]),
   'network':lambda:vi.Network(nodes,links,value='weight',x='px',y='py'),
   'flow':lambda:vi.Sankey(links,'source','target','weight'),
   'scientific-3d':lambda:vi.Points3D(spatial,'x','y','z'),
   'linked':lambda:vi.Display(vi.Points(scatter,'x','y',keys='id',selection_group='linked-demo'),vi.Bars(scatter,'id','y',keys='id',selection_group='linked-demo'),titles=['Observations','Same supplied identities']),
   'world':lambda:vi.World(phase,vi.Points(phase,'real','imag',group='frequency',native={'xAxis':{'min':-1.2,'max':1.2},'yAxis':{'min':-1.2,'max':1.2}}),time='shift',keys='frequency',scenario='direction',height=520)
  }
 def strategy(chart,mode):
  if hasattr(chart,'charts'):
   return vi.Display(*[strategy(c,mode)for c in chart.charts],titles=chart.inspect()['titles'],height=520)
  series=chart.option.get('series',[]);types={s.get('type')for s in series};cart=bool(types&{'bar','line','scatter'})
  if mode=='minimal':
   c=chart.customize(design=vi.design(style='minimal',interaction='quiet',labels='none'),native={'tooltip':{'show':False},'toolbox':{'show':False},'legend':{'show':False},'media':[]})
   if chart.to_spec().get('frames'):c=c.evolve(show_controls=False)
   return c
  if mode=='loaded':
   native={'media':[],'tooltip':{'show':True,'confine':True},'toolbox':{'show':True,'right':20,'top':18,'feature':{'saveAsImage':{'title':'Save image'},'dataView':{'readOnly':True,'title':'View supplied data'}}}}
   native['series']=[{'id':s.get('id'),'label':{'show':True},'emphasis':{'focus':'series'}}for s in series]
   if types & {'scatter3D','line3D','surface'}:native['toolbox']['feature'].pop('saveAsImage',None)
   if cart:
    native['dataZoom']=[{'type':'inside','filterMode':'none'},{'type':'slider','filterMode':'none','height':22,'bottom':12}]
    native['grid']={'bottom':110};native['legend']={'show':len(series)>1,'bottom':55,'top':'auto'}
    native['tooltip']['axisPointer']={'type':'cross'}
    native['toolbox']['feature']['dataZoom']={'yAxisIndex':'none'}
    if types<={'line','bar'}:native['toolbox']['feature']['magicType']={'type':['line','bar']}
   if chart.to_spec().get('frames'):
    native.pop('series',None)
    return chart.customize(labels=True,native=native)
   return chart.customize(native=native)
  return chart
 records=[]
 for family,f in factories().items():
  for mode in ('minimal','loaded','adaptive'):
   start=time.perf_counter();c=strategy(f(),mode);c.width='100%';c.height=520
   # The real content title/context is preserved across strategies.
   if not hasattr(c,'charts'):c=c.customize(title=family.replace('-',' ').title()+' | supplied values')
   key=family+'-'+mode;c.save(out/(key+'.vi'));reopened=vi.open_chart(out/(key+'.vi'));reopened.export(out/(key+'.html'))
   for ref in c.data_refs:assert c.data(ref).equals(reopened.data(ref))
   records.append(dict(family=family,strategy=mode,file=key+'.html',build_save_open_export_seconds=time.perf_counter()-start,html_bytes=(out/(key+'.html')).stat().st_size,source_tables={ref:{'rows':c.data(ref).height,'sha256':hashlib.sha256(c.data(ref).serialize()).hexdigest()}for ref in c.data_refs}))
 (out/'BUILD.json').write_text(json.dumps(records,indent=2))
 return records

if __name__=='__main__':
 build(sys.argv[1],sys.argv[2] if len(sys.argv)>2 else Path(__file__).resolve().parents[1])
