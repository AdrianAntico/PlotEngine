"""Run: python experience.py NEW_OUTPUT_DIRECTORY [SUPPLIED_CSV]."""
from pathlib import Path
import sys,json
import polars as pl
import plotengine as vi

out=Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=False)
data=pl.read_csv(sys.argv[2] if len(sys.argv)>2 else Path(__file__).with_name('states.csv'))
initial=data.filter((pl.col('scenario')=='base')&(pl.col('time')==0))
notice='Illustrative supplied states and bounds; no optimizer, estimates or confidence level. Navigation selects exact states; animation is visual only.'
common=dict(keys='id',group='id',selection_group='supplied-system',symbol_size=16,legend='bottom',
            tooltip_fields=['id','scenario','time','cost','outcome','lower','upper','emissions'],
            description=notice,height=460,padding={'top':95,'bottom':90,'left':75,'right':35},
            native={'animation':False,'title':{'subtext':'Supplied readings; no confidence level'}})
frames=dict(time='time',keys='id',scenario='scenario',playback_group='supplied-system',interval=1200)
frontier=vi.Points(initial,'cost','outcome',TitleParams=vi.TitleParams(text='Supplied resource / outcome states'),x_label='Resource units',y_label='Outcome index',**common).evolve(data,**frames)
emissions=vi.Points(initial,'emissions','outcome',TitleParams=vi.TitleParams(text='Supplied emissions / outcome states'),x_label='Emissions index',y_label='Outcome index',**common).evolve(data,**frames)
uncertainty=vi.Forest(initial,'id','outcome','lower','upper',TitleParams=vi.TitleParams(text='Supplied bounds (no confidence level)'),x_label='Outcome index').evolve(data,**frames)
edges=pl.DataFrame({'source':['A','B','C'],'target':['B','C','A']})
network=vi.Network(initial,edges,x='cost',y='emissions',TitleParams=vi.TitleParams(text='Supplied identities and static relationships'),selection_group='supplied-system').evolve(data,**frames)
board=vi.Display(frontier,emissions,uncertainty,network,columns=2,titles=['Resource / outcome','Emissions / outcome','Supplied uncertainty','Relationships'],height=460)
board.save(out/'system.vi');board.export(out/'system.html')
restored=vi.open_chart(out/'system.vi')
# Named edits leave the preloaded observations alone. No browser update is implied.
restored.customize(palette=['#185c74','#d88030','#993e70'],font_size=15).export(out/'restyled.html')
# Explicit references allow a heterogeneous board to update only the two point views.
changed=data.with_columns(pl.when((pl.col('scenario')=='stress')&(pl.col('time')==7)&(pl.col('id')=='B')).then(pl.lit(6.9)).otherwise(pl.col('outcome')).alias('outcome'))
# Obtain external names through the public spec, rather than inspecting datasets.
refs={restored.to_spec()['children'][i]['data']:changed for i in range(3)}
modified=restored.update(data_refs=refs)
modified.save(out/'modified.vi');vi.open_chart(out/'modified.vi').export(out/'modified.html')
(out/'scope.json').write_text(json.dumps({'notice':notice,'rows':data.height,'frames':6,'relationship_scope':'static edges; supplied node positions evolve','selection_scope':'point views and graph nodes; Forest is a supplied interval view, not a linked-selectable series','source_csv':str(Path(sys.argv[2]).name if len(sys.argv)>2 else 'states.csv')},indent=2),encoding='utf8')
print(out/'system.html')
