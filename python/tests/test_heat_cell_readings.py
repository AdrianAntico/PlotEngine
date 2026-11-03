import polars as pl
import visualization_intelligence as vi

def test_heat_readings_preserve_values_overrides_and_archive(tmp_path):
    d=pl.DataFrame({'x':['a','b','c'],'y':['one']*3,'v':[1/3,1e12,None]})
    c=vi.Heatmap(d,'x','y','v')
    supplied=c.option['series'][0]['data']
    assert 'viHeatCell' in c.option['series'][0]['label']['formatter'].javascript
    for theme in ['studio','editorial','nocturne']:
        c=c.customize(theme=theme)
        assert c.option['series'][0]['data']==supplied
    c.save(tmp_path/'heat.vi')
    reopened=vi.open_chart(tmp_path/'heat.vi')
    assert reopened.option['series'][0]['data']==supplied
    reopened.export(tmp_path/'export')
    for text in ['Authored','{@[2]}']:
        own=c.customize(native={'series':[{'label':{'formatter':text,'show':False}}]}).customize(theme='journal')
        assert own.option['series'][0]['label']['formatter']==text
        assert own.option['series'][0]['label']['show'] is False

def test_dense_heat_policy_remains_hidden():
    d=pl.DataFrame({'x':list(range(101)),'y':[0]*101,'v':[1/3]*101})
    assert vi.Heatmap(d,'x','y','v').option['series'][0]['label']['show'] is False
