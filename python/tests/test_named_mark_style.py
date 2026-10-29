import math
import polars as pl
import pytest
import visualization_intelligence as vi

def data():return pl.DataFrame(dict(t=[0,0,1,1],id=['a','b','a','b'],x=[-0.,1.,0.,1.],y=[1.0000000000000002,2.,3.,4.]))

def test_named_edits_persist_replay_and_preserve_native_override(tmp_path):
 d=data();c=vi.Lines(d,'x','y');o=c.customize(symbol_size=17,show_symbol=False,line_width=5)
 assert o.option['series'][0]['symbolSize']==17 and o.option['series'][0]['showSymbol'] is False
 assert o.option['series'][0]['lineStyle']['width']==5
 assert c.option!=o.option and o.data().equals(d)
 p=tmp_path/'style.vi';o.save(p);r=vi.open_chart(p);assert r.option==o.option
 assert r.update(d.with_columns(pl.col('y')+1)).option['series'][0]['symbolSize']==17
 assert c.customize(symbol_size=17,native={'series':[{'symbolSize':23}]}).option['series'][0]['symbolSize']==23
 assert vi.Bars(d,'id','y',layers=[vi.layer('y',type='line')]).customize(symbol_size=12,line_width=4).option['series'][0]['type']=='bar'

def test_frame_overlay_preserves_supplied_position_and_tables(tmp_path):
 d=data();c=vi.Points(d,'x','y',keys='id',selection_scope='entity').evolve(time='t',keys='id',index=2)
 o=c.customize(symbol_size=19);assert o.data().equals(d) and o.inspect()['position']==c.inspect()['position']
 for i in [1,2]:assert o.evolve(index=i).option['series'][0]['symbolSize']==19
 assert math.copysign(1,o.evolve(index=1).option['dataset'][0]['source']['x'][0])==-1

@pytest.mark.parametrize('settings',[dict(symbol_size=True),dict(symbol_size=float('nan')),dict(symbol_size=-1),dict(symbol_size=None),dict(show_symbol=1),dict(show_symbol=None),dict(line_width=-1)])
def test_bad_edits_refuse(settings):
 with pytest.raises(ValueError,match='VI_STYLE'):vi.Lines(data(),'x','y').customize(**settings)

def test_unsupported_series_refuse_before_touching_recipe():
 c=vi.Bars(data(),'id','y')
 with pytest.raises(ValueError,match='VI_STYLE'):c.customize(symbol_size=17)
