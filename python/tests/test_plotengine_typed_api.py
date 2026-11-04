import inspect
import polars as pl
import plotengine as pe

def supplied():return pl.DataFrame({'Month':['Jan','Feb','Mar'],'Revenue':[-0.0,1.0000000000000002,3.0],'Forecast':[1.,2.,4.],'Volume':[5.,6.,7.]})

def test_signatures_and_keywords():
    for fn in [pe.Lines,pe.LineStyle,pe.AxisStyle,pe.SeriesStyle,pe.BarLayer,pe.Update]:
        s=inspect.signature(fn)
        assert not any(p.kind in (p.VAR_POSITIONAL,p.VAR_KEYWORD) for p in s.parameters.values())
    assert 'LineStyle' in inspect.signature(pe.Lines).parameters
    assert 'axisLabel' in inspect.signature(pe.AxisStyle).parameters
    assert 'global_' in inspect.signature(pe.LinearGradientObjectStyle).parameters
    assert pe.LinearGradientObjectStyle(global_=True).native()['global'] is True
    assert not any(n.startswith('vi_') for n in pe.__all__)

def test_multi_y_axes_series_layers_and_update(tmp_path):
    d=supplied()
    c=pe.Lines(d,x='Month',y=['Revenue','Forecast'],y_axis=[0,1],TitleStyle=pe.TitleStyle(text='Revenue Performance',fontSize=22),LineStyle=pe.LineStyle(width=3),AxisStyle=[pe.AxisStyle(axis='y',index=0,name='Revenue'),pe.AxisStyle(axis='y',index=1,name='Rate')],SeriesStyle=pe.SeriesStyle(series='Forecast',LineStyle=pe.LineStyle(width=2,type='dashed')),layers=[pe.BarLayer(y='Volume',axis=1,id='volume',ItemStyle=pe.ItemStyle(opacity=.65))])
    o=pe.PlotOption(c)
    assert [x['yAxisIndex'] for x in o['series']]==[0,1,1]
    assert o['title']['textStyle']['fontSize']==22
    assert o['series'][0]['lineStyle']['width']==3
    assert o['series'][1]['lineStyle']['width']==2
    assert o['series'][1]['lineStyle']['type']=='dashed'
    assert o['series'][2]['id']=='volume'
    assert o['yAxis'][1]['name']=='Rate'
    original=[(s['id'],s.get('encode')) for s in o['series']]
    changed=pe.Update(c,SeriesStyle=pe.SeriesStyle(series='Forecast',LineStyle=pe.LineStyle(width=5)))
    assert pe.PlotOption(changed)['series'][1]['lineStyle']['width']==5
    assert pe.PlotOption(changed)['series'][0]==o['series'][0]
    assert [(s['id'],s.get('encode')) for s in pe.PlotOption(changed)['series']]==original
    assert changed.data().equals(d)
    f=tmp_path/'saved.pe';pe.Save(changed,f);r=pe.Open(f)
    assert pe.PlotOption(r)==pe.PlotOption(changed)
    assert r.data().equals(d)

def test_invalid_and_omission():
    import pytest
    with pytest.raises(TypeError):pe.LineStyle(width='wide')
    with pytest.raises(ValueError):pe.LineStyle(opacity=2)
    with pytest.raises(TypeError):pe.AxisStyle(axisLabel={'rotate':30})
    assert pe.LineStyle().native()=={}
    assert pe.LineStyle(color=None).native()=={'color':None}
