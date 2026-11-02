from pathlib import Path
import polars as pl
import visualization_intelligence as vi
root=Path('.qualification/v2/browser/composition/python');root.mkdir(parents=True,exist_ok=True)
d=pl.DataFrame({'x':[1,2,3,1,2,3],'y':[2,5,3,4,2,6],'z':[200,500,300,400,200,600],'cohort':['North']*3+['South']*3})
charts={mode:vi.Lines(d,'x','y',group='cohort',display=mode,layers=[vi.layer(y='z',type='bar',axis=1,name='Volume')],secondary_label='Volume (L)',theme='journal') for mode in ['grid','tabs','sections']}
charts['nested']=vi.Display(main=charts['tabs'],side=charts['sections'],layout=['main main side'],design='journal')
for name,chart in charts.items():
 chart.save(root/(name+'.vi'),overwrite=True);chart=vi.open_chart(root/(name+'.vi'))
 chart.export(root,overwrite=True);(root/'index.html').replace(root/(name+'.html'))
