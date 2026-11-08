"""Installed VI: guided.py NEW_OUTPUT [OWNER_FRONTIERS_JSON]. No estimator in VI."""
from pathlib import Path
import json, sys
import polars as pl
import plotengine as vi

GUIDE=dict(heading='chapter',text='explanation')
MOTION=dict(animation=True,animationDurationUpdate=420,animationEasingUpdate='cubicInOut')

def build(source, frontiers=None):
    phase=pl.read_csv(source/'phase.csv',schema_overrides={'frequency':pl.String}).with_columns(
        pl.when(pl.col('shift')==0).then(pl.lit('1 / Start with the supplied signal')).when(pl.col('shift')<16).then(pl.lit('2 / Follow a frequency identity')).otherwise(pl.lit('3 / Reverse and compare')).alias('chapter'),
        pl.lit('Compare rotation in the complex plane with the same real and imaginary components. Select a frequency to follow it.').alias('explanation'))
    fft=vi.World(phase,
        vi.Points(phase.head(3),'real','imag',group='frequency',TitleParams=vi.TitleParams(text='A shift becomes phase'),x_label='Real',y_label='Imaginary',symbol_size=18,legend='bottom',xlim=[-1.2,1.2],ylim=[-1.2,1.2],native={**MOTION,'grid':{'containLabel':False,'outerBoundsMode':'none','left':65,'top':150,'width':260,'height':260},'media':[{'query':{'maxWidth':440},'option':{'grid':{'width':210,'height':210}}}]}),
        vi.Bars(phase.head(3),'frequency',['real','imag'],TitleParams=vi.TitleParams(text='The same supplied coefficients'),legend='bottom',native=MOTION),
        time='shift',scenario='direction',keys='frequency',guide=GUIDE,interval=850,height=700,
        caption='MathI FFT; shift is NOT elapsed time; confidence not established.')
    d=pl.read_csv(source/'probability.csv').with_columns(
        pl.when(pl.col('location')<0).then(pl.lit('1 / Locate the mass')).when(pl.col('location')==0).then(pl.lit('2 / Read density and cumulative mass together')).otherwise(pl.lit('3 / Change perspective, then rewind')).alias('chapter'),
        pl.lit('A vertical value on the cumulative curve is supplied probability mass. Changing location changes the assumed law, not elapsed time.').alias('explanation'),
        pl.col('quantile').min().over(['spread','location']).alias('view_min'),pl.col('quantile').max().over(['spread','location']).alias('view_max'))
    laws=vi.World(d,
        vi.Lines(d.head(99),'quantile','density',TitleParams=vi.TitleParams(text='Where probability lives'),x_label='Value',y_label='Density',native=MOTION),
        vi.Lines(d.head(99),'quantile','cumulative',TitleParams=vi.TitleParams(text='How mass accumulates'),x_label='Value',y_label='Cumulative probability',ylim=[0,1],native=MOTION),
        time='location',scenario='spread',keys='level',guide={**GUIDE,'xlim':['view_min','view_max']},interval=850,height=700,
        caption='PE assumed normal laws. Distribution mass is NOT a confidence interval.')
    views=[fft,laws];titles=['Fourier motion','Probability evolution']
    if frontiers is not None:
        supplied=json.loads(Path(frontiers).read_text());parts=[]
        for branch in supplied['branches']:
            numeric={'resource':pl.Float64,'outcome':pl.Float64,'marginal':pl.Float64}
            states=pl.DataFrame(branch['states'],schema_overrides=numeric);units=pl.DataFrame(branch['units'],schema_overrides={**numeric,'control':pl.Float64})
            units=units.join(states.select('state_id','step'),on='state_id',how='left',validate='m:1')
            parts.append(units.with_columns(pl.lit(branch['scenario']).alias('scenario'),pl.lit('Explore a returned allocation').alias('chapter'),pl.lit('Select a persistent unit. Compare its resource, outcome and owner-returned marginal across supplied constraint branches.').alias('explanation')))
        units=pl.concat(parts,how='diagonal_relaxed')
        decision=vi.World(units,
            vi.Points(units.head(3),'resource','outcome',TitleParams=vi.TitleParams(text='Returned allocations and outcomes'),symbol_size=18,native=MOTION),
            vi.Bars(units.head(3),'unit_id','resource',TitleParams=vi.TitleParams(text='Allocation by persistent unit'),native=MOTION),
            vi.Points(units.head(3),'resource','marginal',TitleParams=vi.TitleParams(text='Owner-returned marginal'),native=MOTION),
            time='step',scenario='scenario',keys='unit_id',guide=GUIDE,interval=850,height=700,
            caption='Qualified deterministic DI fixture. Traversal is NOT calendar time. Uncertainty UNAVAILABLE.')
        views.append(decision);titles.append('Decision branches')
    return vi.Tabs(*views,titles=titles,height=620,label='Explore the supplied mathematics')

if __name__=='__main__':
    out=Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=False)
    w=build(Path(__file__).parent,sys.argv[2] if len(sys.argv)>2 else None)
    w.save(out/'experience.vi');w.export(out/'experience.html')
    o=vi.open_chart(out/'experience.vi');o.evolve(interval=1000).save(out/'slower.vi')
    (out/'SCOPE.json').write_text(json.dumps(dict(engine='Existing VI/ECharts',science='Owner outputs unchanged; authored text and viewport bounds only.',motion='Visual transitions between supplied states are not extra scientific states.',decision='Dated trajectories and uncertainty remain unavailable.'),indent=2))
    print(out/'experience.html')
