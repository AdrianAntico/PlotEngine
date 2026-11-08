from pathlib import Path
import polars as pl
import plotengine as vi

def build(directory: str | Path) -> dict[str, vi.Chart]:
    vi.configure(trust=True)
    out=Path(directory);out.mkdir(parents=True,exist_ok=True)
    data=pl.DataFrame({'quarter':['Q1','Q2','Q3'],'actual':[42.,53.,68.],'planned':[40.,55.,65.],'id':['a','b','c']})
    registry=vi.DesignRegistry().register('research',mode='dark',colors=['#38bdf8','#f59e0b'],font_family='Georgia')
    ordinary=vi.Bars(data,'quarter','actual',layers=[vi.layer('planned','line',axis=1)],secondary_label='Plan',TitleParams=vi.TitleParams(text='Actual and planned'),design='research',registry=registry,keys='id',selection_group='linked',on_click=vi.JS("function(p){window.viClicked=p.name;}"))
    supplied=pl.DataFrame({'t':[0,3,11],'id':['a']*3,'value':[42.,45.,53.]})
    player=vi.Evolution(supplied,'id','value',time='t',keys='id',type='bar',title='Supplied irregular states',playback_group='time')
    geometry=pl.DataFrame({'x':[0.,0.,1.,1.],'y':[0.,1.,0.,1.],'z':[0.,1.,1.,2.]})
    surface=vi.Surface3D(geometry,'x','y','z',TitleParams=vi.TitleParams(text='Supplied surface'))
    intervals=pl.DataFrame({'term':['A','B'],'estimate':[1.5,2.],'lower':[1.,1.5],'upper':[2.,3.]})
    forest=vi.Forest(intervals,'term','estimate','lower','upper',TitleParams=vi.TitleParams(text='Supplied uncertainty'))
    nodes=pl.DataFrame({'id':['input','model','review'],'label':['Prepared data','Supplied model','Review']})
    edges=pl.DataFrame({'source':['input','model','review','model'],'target':['model','review','model','model']})
    process=vi.Scene(nodes,edges,TitleParams=vi.TitleParams(text='Supplied process with feedback'))
    report=vi.Tabs(vi.Display(ordinary,player),surface,forest,process,titles=['Overview','Geometry','Uncertainty','Process'])
    report.save(out/'editable.vi',overwrite=True)
    reopened=vi.open_chart(out/'editable.vi')
    reopened.export(out/'report');ordinary.export(out/'ordinary');player.customize(title='Restyled future states').export(out/'player');surface.export(out/'surface');forest.export(out/'forest');process.export(out/'process')
    return dict(ordinary=ordinary,player=player,surface=surface,forest=forest,process=process,report=reopened)

if __name__=='__main__':
    import sys
    build(sys.argv[1] if len(sys.argv)>1 else 'my-analysis')
