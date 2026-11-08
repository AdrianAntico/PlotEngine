"""world.py NEW_OUTPUT; supplied fixture only, not optimizer results."""
from pathlib import Path
import sys
import polars as pl
import plotengine as vi
out=Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=False)
data=pl.read_csv(Path(__file__).with_name('calendar-allocation.csv'),try_parse_dates=True)
first=data.head(5)
world=vi.World(data,
 vi.Lines(first,'resource','outcome',TitleParams=vi.TitleParams(text='Illustrative nonlinear frontier'),show_symbol=True,symbol_size=10,line_width=3,x_label='Supplied resource',y_label='Supplied outcome',tooltip_fields=['candidate_id','resource_cap','feasibility'],native={'animation':False}),
 vi.Bars(first,'candidate_id',['unit_a','unit_b','unit_c'],stacked=True,TitleParams=vi.TitleParams(text='Competing allocations and authored reversals'),legend='bottom',native={'animation':False}),
 vi.Forest(first,'candidate_id','outcome','lower','upper',TitleParams=vi.TitleParams(text='Illustrative supplied bounds; no coverage claim'),native={'animation':False}),
 description='Illustrative supplied fixture, NOT optimizer output. Bounds have no probability or coverage claim.',caption='Illustrative fixture: NOT optimizer output\nBounds have no probability or coverage claim',time='date',keys='candidate_id',scenario=['cadence','policy'],interval=700,columns=2,height=440)
world.save(out/'world.vi');world.export(out/'world.html')
opened=vi.open_chart(out/'world.vi')
changed=data.with_columns(pl.when((pl.col('cadence')=='monthly')&(pl.col('policy')=='restricted')&(pl.col('date')==pl.date(2028,4,1))&(pl.col('candidate_id')=='choice-3')).then(pl.lit(8.25)).otherwise(pl.col('outcome')).alias('outcome'))
revised=opened.update(changed).customize(background='#f8fafc').evolve(interval=400)
revised=revised.edit_view(0,title='Edited illustrative frontier; supplied values retained')
revised.save(out/'revised.vi');revised.export(out/'revised.html')
changed.write_csv(out/'revised-input.csv')
print(out/'world.html')
