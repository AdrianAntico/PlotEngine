from pathlib import Path
import sys
import polars as pl
import plotengine as vi
out=Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=False)
d=pl.DataFrame({'t':[0,0,2,2,7,7],'id':['A','B']*3,'x':[-0.,1.+2**-52]*3,'y':[1.,2.,3.,4.,5.,6.]})
player=vi.Points(d.head(2),'x','y',native={'animation':False}).evolve(d,time='t',keys='id',interval=700)
player.save(out/'original.vi')
opened=vi.open_chart(out/'original.vi').customize(title='Revised supplied states',palette=['#123456','#abcdef'])
changed=d.with_columns(pl.when((pl.col('t')==7)&(pl.col('id')=='B')).then(pl.lit(6.9)).otherwise(pl.col('y')).alias('y'))
edited=opened.evolve(changed,interval=250,index=3)
board=vi.Display(vi.Lines(d.head(2),'x','y',TitleParams=vi.TitleParams(text='Static context')),edited)
board=board.evolve(loop=True,autoplay=False)
board.save(out/'edited.vi');again=vi.open_chart(out/'edited.vi');assert again.to_spec()==board.to_spec()
again.export(out/'edited.html')
assert d['y'].to_list()==[1.,2.,3.,4.,5.,6.]
