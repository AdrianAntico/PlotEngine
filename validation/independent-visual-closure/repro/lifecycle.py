import sys
from pathlib import Path
import polars as pl
import visualization_intelligence as vi
root=Path(sys.argv[1]);root.mkdir(parents=True,exist_ok=True)
d=pl.DataFrame(dict(x=['a','b'],y=['one']*2,v=[1/3,0.1+0.2]))
c=vi.Heatmap(d,'x','y','v').customize(theme='editorial');before=c.option['series'][0]['data']
c.save(root/'heat.vi');c=vi.open_chart(root/'heat.vi');assert before==c.option['series'][0]['data']
c.export(root/'reopened')
c.customize(native={'series':[{'label':{'formatter':'Authored'}}]}).export(root/'override')
