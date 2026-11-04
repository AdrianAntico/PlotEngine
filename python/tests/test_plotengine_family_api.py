import inspect
import polars as pl
import pytest
import plotengine as pe

@pytest.mark.parametrize('family,data,roles,native',[
 ('Heatmap',{'x':['a','b'],'y':['u','v'],'v':[1.0000000000000002,2.]},{'x':'x','y':'y','value':'v'},'heatmap'),
 ('Candles',{'x':['a','b'],'open':[2.,3.],'close':[3.,2.],'low':[1.,1.],'high':[4.,4.]},{'x':'x'},'candlestick'),
 ('Pie',{'label':['a','b'],'v':[1.,2.]},{'label':'label','value':'v'},'pie'),
 ('Parallel',{'a':[1.,2.],'b':[3.,4.]},{'variables':['a','b']},'parallel'),
 ('Funnel',{'label':['a','b'],'v':[1.,2.]},{'label':'label','value':'v'},'funnel'),
 ('Boxes',{'label':['a'],'lo':[1.],'q1':[2.],'mid':[3.],'q3':[4.],'hi':[5.]},{'label':'label','lower':'lo','q1':'q1','median':'mid','q3':'q3','upper':'hi'},'boxplot'),
 ('Histogram',{'lo':[0.,1.],'hi':[1.,2.],'n':[3.,4.]},{'lower':'lo','upper':'hi','count':'n'},'custom'),
 ('Tree',{'id':['a','b'],'parent':[None,'a']},{},'tree'),
 ('Ternary',{'a':[.2,.3],'b':[.3,.3],'c':[.5,.4]},{'a':'a','b':'b','c':'c'},'scatter'),
 ('Points3D',{'x':[1.,2.],'y':[3.,4.],'z':[5.,6.]},{'x':'x','y':'y','z':'z'},'scatter3D'),
])
def test_family(family,data,roles,native,tmp_path):
    frame=pl.DataFrame(data)
    fn=getattr(pe,family)
    assert all(v.kind not in (v.VAR_KEYWORD,v.VAR_POSITIONAL) for v in inspect.signature(fn).parameters.values())
    chart=fn(frame,**roles,TitleStyle=pe.TitleStyle(text=family,fontSize=21))
    option=pe.PlotOption(chart)
    assert any(x['type']==native for x in option['series'])
    assert option['title']['text']=='%s'%family
    changed=pe.Update(chart,TitleStyle=pe.TitleStyle(text=family+' changed'))
    assert pe.PlotOption(changed)['series']==option['series']
    path=tmp_path/(family+'.json')
    pe.Save(changed,path)
    assert pe.PlotOption(pe.Open(path))==pe.PlotOption(changed)
