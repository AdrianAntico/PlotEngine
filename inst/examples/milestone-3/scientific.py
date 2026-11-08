"""Layout-only fixtures; coordinates/endpoints are explicit, not estimates."""
from pathlib import Path
import sys
import polars as pl
import plotengine as vi
out=Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=True)
mesh=pl.DataFrame({'x':[-1.,-1.,-1.,0.,0.,0.,1.,1.,1.],
                  'y':[-1.,0.,1.,-1.,0.,1.,-1.,0.,1.],
                  'z':[0.,1.,0.,1.,2.,1.,0.,1.,0.]})
supplied=pl.DataFrame({'label':['A','B','C','D','E','F','G','H','I','J','K','L'],
 'estimate':[-.5,.1,.4,-.2,.3,.5,.0,-.4,.2,.6,-.1,.4],
 'lo':[-.8,-.1,.2,-.5,.1,.2,-.2,-.7,.0,.4,-.4,.2],
 'hi':[-.2,.3,.6,.1,.5,.8,.2,-.1,.4,.8,.2,.6]})
surface=vi.Surface3D(mesh,'x','y','z',TitleParams=vi.TitleParams(text='Supplied nine-cell surface'),design='nocturne')
intervals=vi.Forest(supplied,'label','estimate','lo','hi',TitleParams=vi.TitleParams(text='Supplied interval endpoints — fixture'),design='nocturne')
context=vi.Points(mesh,'x','z',TitleParams=vi.TitleParams(text='Supplied surface coordinates'),theme='nocturne')
board=vi.Display(surface=surface,intervals=intervals,context=context,
 layout=['surface surface intervals','context context intervals'],
 breakpoints={1000:['surface surface','context intervals']})
board.export(out/'scientific.html');board.save(out/'scientific.vi')
assert vi.open_chart(out/'scientific.vi').charts[0].data().equals(mesh)
# Generic square placement proves viewport proportions without inventing a ternary family.
vi.Display(phase=context,intervals=intervals,aspects={'phase':1}).export(out/'aspect.html')
