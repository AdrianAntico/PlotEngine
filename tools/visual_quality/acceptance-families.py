"""Additional supplied-data acceptance fixtures; run against an installed VI."""
import sys
from pathlib import Path
import polars as pl
import visualization_intelligence as vi

out=Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=True)
bins=pl.DataFrame({'lower':[0.,1.,2.,3.,4.],'upper':[1.,2.,3.,4.,5.],'count':[4,12,18,9,3]})
nodes=pl.DataFrame({'id':['root','a','b','c'],'parent':[None,'root','root','root'],'value':[100,45,32,23],'label':['Portfolio','North','Central','South']})
network=pl.DataFrame({'id':['a','b','c','d'],'label':['Intake','Review','Decision','Archive'],'x':[0.,1.,2.,1.],'y':[0.,1.,0.,-1.]})
edges=pl.DataFrame({'source':['a','b','c','a'],'target':['b','c','d','d']})
states=pl.DataFrame({'t':[1,1,2,2,2],'id':['A','B','A','B','C'],'x':[0.,1.,0.,1.,2.],'y':[1.,2.,5.,2.,3.]})
grouped=pl.DataFrame({'day':[1,2,3,4]*3,'value':[2,5,4,8,4,6,3,9,1,3,6,7],'region':['North']*4+['East']*4+['West']*4})
charts={
 'histogram':vi.Histogram(bins,'lower','upper','count',height=560),
 'hierarchy':vi.Treemap(nodes,roots=['root'],label='label',height=560),
 'network':vi.Network(network,edges,x='x',y='y',height=560),
 'evolution':vi.Evolution(states,'x','y',time='t',keys='id',type='scatter',height=560)
}
for mode in ['grid','tabs','sections']:
 charts['composition_'+mode]=vi.Lines(grouped,'day','value',group='region',display=mode)
charts['composition_asymmetric']=vi.Lines(grouped,'day','value',group='region',display={'type':'grid','layout':['North North','East West'],'breakpoints':{'700':['North','East','West']}})
charts['composition_nested']=vi.Display(charts['composition_tabs'],charts['histogram'],design='editorial')
for name,chart in charts.items():(out/(name+'.html')).write_text(chart.to_html(),encoding='utf-8')
print('Additional installed Python families:',', '.join(charts))
