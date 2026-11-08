"""Installed VI composition examples. All observations are explicit display fixtures."""
from pathlib import Path
import sys,json,time,statistics
import polars as pl
import plotengine as vi

out=Path(sys.argv[1]);out.mkdir(parents=True,exist_ok=True)
data=pl.DataFrame({'id':['u'+str(i) for i in range(12)],'x':[-0.,1.+2**-52]+[float(i) for i in range(2,12)],
                  'observed':[3.,4.,None,5.,4.,7.,6.,8.,7.,9.,8.,10.],
                  'context':[float(i%4+2) for i in range(12)],'cohort':['A']*6+['B']*6})
data.write_csv(out/'supplied.csv',float_precision=17)
def views(theme):
    interactions={'selection':{'keys':['id'],'mode':'multiple'},'group':'m3-units'}
    # Use existing shared-spec selection contract; no new linking implementation.
    def linked(chart):
        spec=chart.to_spec();spec['interactions']=interactions
        return vi.from_spec(spec,{name:chart.data(name) for name in chart.data_refs})
    trend=linked(vi.Lines(data=data,x='x',y=['observed','context'],theme=theme,TitleParams=vi.TitleParams(text='Supplied trajectories'),height=440))
    relation=linked(vi.Points(data=data,x='x',y='context',theme=theme,TitleParams=vi.TitleParams(text='Unit relationship'),height=340))
    bars=vi.Bars(data=data,x='id',y='context',theme=theme,TitleParams=vi.TitleParams(text='Supplied categories'),height=340)
    intensity=vi.Heatmap(data=pl.DataFrame({'x':['A','B','A','B'],'y':['P','P','Q','Q'],'v':[-1.,0.,None,1.]}),
                         x='x',y='y',value='v',domain=[-1,1],theme=theme,TitleParams=vi.TitleParams(text='Supplied cells'),height=340)
    return trend,relation,bars,intensity
themes=['studio','nocturne','aurora','editorial','copper','ink']
for theme in themes:
    trend,relation,bars,intensity=views(theme)
    support=vi.Display(relationship=relation,categories=bars,columns=1)
    board=vi.Display(main=trend,support=support,cells=intensity,
        layout=['main main support','cells cells support'],
        widths=[1,1,1],
        breakpoints={1000:['main main','cells support']},
        row_height=220)
    board.export(out/(theme+'.html'))
    board.save(out/(theme+'.vi'))
    reopened=vi.open_chart(out/(theme+'.vi'))
    assert reopened.to_spec()==board.to_spec()
    assert reopened.charts[0].data().equals(data)
    edited=reopened.edit_view(('support','relationship'),title='Retained unit relationship')
    assert edited.charts[0] is reopened.charts[0]
    edited.save(out/(theme+'-edited.vi'))
    if theme=='nocturne':
        edited.export(out/'edited.html')
        vi.Display(trend,relation,bars,intensity,columns=2).export(out/'automatic.html')
        vi.Display(primary=trend,detail=vi.Tabs(relation,bars,titles=['Relationship','Categories']),columns=2).export(out/'nested-tabs.html')
        vi.Lines(data=data,x='x',y=['observed','context'],group='cohort',theme=theme,TitleParams=vi.TitleParams(text='Supplied trajectories'),height=440,display={'type':'grid','columns':2}).export(out/'facets.html')
        relocated=board.relayout(layout=['main main cells','support support support'],widths=None)
        assert relocated.charts[0] is trend
        relocated.export(out/'relayout.html')
        timings={}
        for n in (4,16,64):
            charts=[bars]*n
            t=[]
            for _ in range(5):
                start=time.perf_counter();obj=vi.Display(*charts,columns=4);t.append(time.perf_counter()-start)
            rel=[]
            for _ in range(5):
                start=time.perf_counter();obj.relayout(columns=2);rel.append(time.perf_counter()-start)
            timings[str(n)]={'construct_median_seconds':statistics.median(t),'relayout_median_seconds':statistics.median(rel)}
        (out/'timings.json').write_text(json.dumps(timings,indent=2))
(out/'README.txt').write_text('Illustrative supplied observations only. No forecasts, regression, scientific estimates or uncertainty. Native interactions and retained layout are separate from atomic browser capture.')
