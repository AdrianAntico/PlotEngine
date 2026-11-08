"""Supplied frontier branches: frontiers.py PRODUCER_JSON NEW_OUTPUT."""
from pathlib import Path
import json,sys
import polars as pl
import plotengine as vi
source=Path(sys.argv[1]);out=Path(sys.argv[2]);out.mkdir(parents=True,exist_ok=False)
supplied=json.loads(source.read_text());states=[];units=[]
for branch in supplied['branches']:
    numeric={'resource':pl.Float64,'outcome':pl.Float64,'marginal':pl.Float64}
    s=pl.DataFrame(branch['states'],schema_overrides=numeric).with_columns(pl.lit(branch['scenario']).alias('scenario'),pl.lit(float(branch['resource_cap'])).alias('resource_cap'))
    u=pl.DataFrame(branch['units'],schema_overrides={**numeric,'control':pl.Float64}).join(s.select('state_id','step'),on='state_id',how='left',validate='m:1').with_columns(pl.lit(branch['scenario']).alias('scenario'))
    states.append(s);units.append(u)
states=pl.concat(states);units=pl.concat(units);first=units.filter((pl.col('scenario')=='tight')&(pl.col('step')==1))
style=dict(legend='bottom',font_size=13,native={'animation':False})
curves=[vi.Lines(s,'resource','outcome',TitleParams=vi.TitleParams(text=f"{s['scenario'][0]} resource cap {s['resource_cap'][0]}"),x_label='Resource',y_label='Outcome',keys='state_id',tooltip_fields=['state_id','support_class'],**style) for s in states.partition_by('scenario',maintain_order=True)]
mapping=dict(keys='unit_id',selection_group='units',selection_scope='entity')
def evolve(chart):return chart.evolve(units,time='step',keys='unit_id',scenario='scenario',playback_group='allocation',interval=400,autoplay=False)
points=evolve(vi.Points(first,'resource','outcome',TitleParams=vi.TitleParams(text='Supplied allocations and outcomes'),symbol_size=18,**mapping,**style))
bars=evolve(vi.Bars(first,'unit_id','resource',TitleParams=vi.TitleParams(text='Resource by persistent unit'),**mapping,**style))
marginal=evolve(vi.Points(first,'resource','marginal',TitleParams=vi.TitleParams(text='Owner-returned marginal'),symbol_size=18,**mapping,**style))
display=vi.Tabs(vi.Display(*curves,columns=3),vi.Display(points,bars,marginal,columns=2),titles=['Competing constraints','Explore supplied allocations'])
display.save(out/'frontiers.vi');opened=vi.open_chart(out/'frontiers.vi')
edited=opened.customize(background='#f8fafc').evolve(interval=600,loop=False)
edited.save(out/'edited.vi');vi.open_chart(out/'edited.vi').export(out/'frontiers.html')
states.write_csv(out/'supplied-states.csv');units.write_csv(out/'supplied-units.csv')
(out/'SCOPE.json').write_text(json.dumps(dict(producer=supplied['producer'],scope=supplied['scope'],uncertainty=[b['uncertainty'] for b in supplied['branches']],states=states.height,unit_states=units.height,playback='Manual supplied navigation. Automatic playback coordinate defect remains renderer-owner handoff6482464084; not qualified.',calendar='No monthly/quarterly/annual trajectory supplied. Traversal steps are not time.',identity='Persistent supplied unit_id. state_id is local to each frontier; scope it by scenario.'),indent=2))
print(out/'frontiers.html')
