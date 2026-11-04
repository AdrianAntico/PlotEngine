import plotengine as pe
import polars as pl

def test_no_legacy_customization_and_single_update_layout(tmp_path):
    d=pl.DataFrame({'x':[1.,2.],'y':[2.,3.]})
    a=pe.Lines(d,x='x',y='y')
    for name in ('customize','update','evolve','navigate'):
        assert not hasattr(a,name)
    board=pe.Display({'main':a,'side':a},columns=2)
    for name in ('customize','update','edit_view','relayout'):
        assert not hasattr(board,name)
    edited=pe.Update(board,columns=1,gap=12,layout=['main','side'])
    assert edited.columns==1 and edited.charts[0] is a and edited.charts[1] is a
    assert edited._placement_args['gap']==12
    pe.Save(edited,tmp_path/'board.json')
    assert pe.PlotOption(pe.Open(tmp_path/'board.json'))==pe.PlotOption(edited)
    supplied=pe.Update(a,data=d.with_columns(pl.col('y')+1))
    assert supplied.data()['y'].to_list()==[3.,4.]
    funnel=pe.Funnel(pl.DataFrame({'label':['A','B'],'value':[2.,1.]}),label='label',value='value')
    assert pe.PlotOption(pe.Update(funnel,gap=7))['series'][0]['gap']==7
