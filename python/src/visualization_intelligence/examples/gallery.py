"""Runnable prepared-data examples for every public plot/experience family."""
from pathlib import Path
import polars as pl
import visualization_intelligence as vi

def build(directory: str | Path) -> dict[str, vi.Chart]:
    p=Path(directory);p.mkdir(parents=True,exist_ok=True)
    d=pl.DataFrame({'x':[0.,1.,2.],'y':[1.,2.,1.5],'z':[0.,1.,2.]})
    n=pl.DataFrame({'id':['a','b','c'],'label':['Input','Model','Review']})
    e=pl.DataFrame({'source':['a','b'],'target':['b','c'],'weight':[2.,1.]})
    i=pl.DataFrame({'label':['A','B'],'estimate':[1.,2.],'lo':[.5,1.],'hi':[1.5,3.],'q1':[.7,1.5],'q3':[1.3,2.5]})
    grid=pl.DataFrame({'x':[0.,0.,1.,1.],'y':[0.,1.,0.,1.],'z':[0.,1.,1.,2.]})
    v=d.with_columns((pl.col('x')+.2).alias('xe'),(pl.col('y')+.1).alias('ye'),(pl.col('z')+.3).alias('ze')) # supplied illustrative endpoints
    candle=pl.DataFrame({'quarter':['Q1','Q2'],'open':[1.,2.],'close':[2.,1.5],'low':[.5,1.],'high':[2.5,3.]})
    examples={
      'bars':vi.Bars(d,'x',['y','z'],title='Grouped supplied series'),
      'lines':vi.Lines(d,'x','y',title='Supplied line'),
      'areas':vi.Areas(d,'x','y',title='Supplied area'),
      'points':vi.Points(d,'x','y',title='Supplied points'),
      'distribution':vi.Distribution(d,'x','y',kind='density',title='Supplied density coordinates'),
      'diagnostics':vi.Diagnostics(d,'x','y',title='Supplied residual coordinates'),
      'forest':vi.Forest(i,'label','estimate','lo','hi',title='Supplied intervals'),
      'boxes':vi.Boxes(i,'label','lo','q1','estimate','q3','hi',title='Supplied five-number summaries'),
      'heatmap':vi.Heatmap(grid,'x','y','z',title='Supplied heat field'),
      'candles':vi.Candles(candle,'quarter',title='Supplied OHLC'),
      'pie':vi.Pie(i,'label','estimate',title='Supplied composition'),
      'sankey':vi.Sankey(e,'source','target','weight',title='Supplied acyclic flows'),
      'network':vi.Network(n,e,value='weight',title='Supplied weighted network'),
      'transitions':vi.Transitions(n,e,value='weight',title='Supplied transitions'),
      'scene':vi.Scene(n,e,title='Supplied process'),
      'surface':vi.Surface3D(grid,'x','y','z',title='Supplied surface'),
      'points3d':vi.Points3D(d,'x','y','z',title='Supplied 3D points'),
      'path3d':vi.Path3D(d,'x','y','z',title='Supplied 3D path'),
      'vectors3d':vi.Vectors3D(v,'x','y','z','xe','ye','ze',title='Supplied vector segments')}
    for name,c in examples.items():c.export(p/name)
    vi.Sections(examples['bars'],examples['forest'],titles=['Ordinary','Scientific']).export(p/'sections')
    return examples

if __name__=='__main__':
    import sys
    build(sys.argv[1] if len(sys.argv)>1 else 'gallery')
