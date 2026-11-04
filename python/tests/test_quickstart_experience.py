# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.charts import Bars as _engine_Bars
from plotengine.design import DesignRegistry as _engine_DesignRegistry
from plotengine.charts import Lines as _engine_Lines
from plotengine.charts import Points as _engine_Points
from plotengine.design import designs as _engine_designs
from plotengine.charts import layer as _engine_layer
from plotengine.core import open_chart as _engine_open_chart
from plotengine.design import option_keys as _engine_option_keys
from plotengine.design import options as _engine_options
import json
from pathlib import Path
import polars as pl
import pytest


def small():return pl.DataFrame({'month':['Jan','Feb','Mar'],'value':[4.,7.,6.],'other':[3.,5.,4.]})
def dense():return pl.DataFrame({'x':list(range(300)),'value':list(range(300))})

def test_curated_themes_are_native_registered_distinct_and_editable(tmp_path):
 registry=_engine_designs();assert {'studio','nocturne','editorial','aurora','copper','ink'}<=set(registry.inspect())
 assert len(registry.inspect())>=30
 backgrounds=set()
 for name in registry.inspect():
  c=_engine_Bars(small(),'month','value',design=name);backgrounds.add(c.option['backgroundColor'])
  assert c._controls['registerTheme']['name']==name and c.data().equals(small())
  p=tmp_path/(name+'.vi');c.save(p);o=_engine_open_chart(p);assert o.option==c.option
 assert len(backgrounds)>=25  # Some distinct design systems share white paper.

def test_snapshot_inheritance_and_native_named_precedence(tmp_path):
 original=_engine_designs();r=original.register('my-lab',extends='aurora',colors=['#FF5500','#223344'],native={'title':{'textStyle':{'fontSize':27}}})
 c=_engine_Bars(small(),'month','value',design='my-lab',registry=r,palette=['#112233'])
 assert c.option['color']==['#112233']
 assert c.option['series'][0]['itemStyle']['color']['colorStops'][-1]['color']=='#112233'
 assert c.option['title']['textStyle']['fontSize']==27 and 'my-lab' not in original.inspect()
 r.export(tmp_path/'styles.json');assert _engine_DesignRegistry.open(tmp_path/'styles.json').get('my-lab')==r.get('my-lab')
 c=_engine_Bars(small(),'month','value',design='aurora',native=_engine_options(**{'backgroundColor':'#FFFFFF','title.textStyle.color':'#000000'}))
 assert c.option['backgroundColor']=='#FFFFFF' and c.option['title']['textStyle']['color']=='#000000'

def test_automatic_density_controls_preserve_authored_choices():
 c=_engine_Lines(dense(),'x','value');assert len(c.option['dataZoom'])==2 and c.option['series'][0]['showSymbol'] is False
 assert not _engine_Bars(small(),'month','value').option.get('dataZoom')
 explicit=_engine_Lines(dense(),'x','value',zoom=False,show_symbol=True,native={'toolbox':{'show':False}})
 assert explicit.option['dataZoom']==[] and explicit.option['series'][0]['showSymbol'] is True and explicit.option['toolbox']['show'] is False
 assert c.data().equals(dense())

def test_native_paths_and_discovery_use_pinned_schema():
 patch=_engine_options(**{'series[1].lineStyle.width':4,'tooltip.confine':True})
 assert patch=={'series':[{}, {'lineStyle':{'width':4}}],'tooltip':{'confine':True}}
 assert 'formatter' in _engine_option_keys('tooltip') and 'smooth' in _engine_option_keys(series_type='line')
 for fields in [{'tooltip':{},'tooltip.show':True},{'__proto__.value':1},{'xAxis[-1].min':0}]:
  with pytest.raises(ValueError):_engine_options(**fields)

def test_themed_frame_motion_keeps_supplied_states_and_edits(tmp_path):
 d=pl.DataFrame({'t':[0,0,1,1],'id':['a','b','a','b'],'x':[0.,1.,0.,1.],'value':[1.,2.,3.,4.]})
 c=_engine_Points(d,'x','value',keys='id',selection_scope='entity',design='aurora')._evolve(time='t',keys='id',index=2)
 p=tmp_path/'world.vi';c.save(p);o=_engine_open_chart(p)._customize(design='editorial',symbol_size=17)
 assert o.data().equals(d) and o.inspect()['position']==c.inspect()['position']
 assert o._evolve(index=1).option['series'][0]['symbolSize']==17


def test_partial_native_components_preserve_supplied_mixed_series_and_axes(tmp_path):
 d=small();c=_engine_Bars(d,'month','value',layers=[_engine_layer('other',axis=1)])
 out=c._customize(native=_engine_options(**{'series[1].lineStyle.width':4,'yAxis[1].axisLabel.color':'#881122'}))
 assert len(out.option['series'])==2 and out.option['series'][0]==c.option['series'][0]
 assert out.option['series'][1]['id']==c.option['series'][1]['id'] and out.option['series'][1]['encode']==c.option['series'][1]['encode']
 assert out.option['series'][1]['lineStyle']['width']==4 and len(out.option['yAxis'])==2
 assert out.option['yAxis'][0]==c.option['yAxis'][0]
 assert out.data().equals(d)
 p=tmp_path/'native.vi';out.save(p);r=_engine_open_chart(p);assert r.option==out.option
 changed=d.with_columns(pl.col('other')+1);assert r._replace_data(changed).data().equals(changed)
 assert c._customize(native={'series':[]}).option['series']==[]


def test_implicit_builtin_default_with_separate_registry_preserves_owner():
 registry=_engine_DesignRegistry().register('my-profile',colors=['#112233'])
 before=registry.to_dict()
 c=_engine_Bars(small(),'month','value',registry=registry)
 assert c.option['color'] and registry.to_dict()==before
 assert 'studio' not in registry.inspect()


def test_flat_profiles_author_explicit_solid_paint_and_small_labels():
 for name in ('editorial','ink'):
  c=_engine_Bars(small(),'month','value',design=name)
  assert c.option['series'][0]['itemStyle']['color']==_engine_designs().get(name)['colors'][0]
  assert c.option['series'][0]['label']['show'] is True
  assert c.option['series'][0]['label']['position']=='outside'
 assert _engine_Bars(small(),'month','value',labels=False).option['series'][0]['label']['show'] is False


def test_many_short_groups_keep_default_two_axis_navigation():
 d=pl.DataFrame({'x':[0,1,2]*100,'group':[str(g) for g in range(100) for _ in range(3)],'y':[1.,2.,3.]*100})
 c=_engine_Lines(d,'x','y',group='group')
 assert not c.option.get('dataZoom')
 assert all(s['showSymbol'] is False for s in c.option['series'])


def test_registered_theme_definitions_are_not_frame_option_paths():
 d=pl.DataFrame({'t':[0,0,1,1],'id':['a','b','a','b'],'x':[0.,1.,0.,1.],'value':[1.,2.,3.,4.]})
 c=_engine_Lines(d,'x','value')._evolve(time='t',keys='id')
 out=c._customize(design='copper')
 assert out._frames is c._frames
 assert 'categoryAxis' not in out.option and 'line' not in out.option
 assert all(op['path'][0] not in ('categoryAxis','valueAxis','line','bar','scatter','pie') for op in out._frame_ops)
 assert out._controls['registerTheme']['theme']['line']
 assert out.data().equals(d)


def test_automatic_bar_label_density_tracks_supplied_frames():
 d=pl.DataFrame({'t':[0]*3+[1]*30,'id':[str(i)for i in range(3)]+[str(i)for i in range(30)],'value':list(range(3))+list(range(30))})
 c=_engine_Bars(d,'id','value')._evolve(time='t',keys='id')
 assert c._frames['frames'][0]['widget']['option']['series'][0]['label']['show'] is True
 assert c._frames['frames'][1]['widget']['option']['series'][0]['label']['show'] is False
 assert c.data().equals(d)
