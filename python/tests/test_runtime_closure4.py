# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.charts import Bars as _engine_Bars
from plotengine.experience import Display as _engine_Display
from plotengine.advanced import Forest as _engine_Forest
from plotengine.core import JS as _engine_JS
from plotengine.charts import Lines as _engine_Lines
from plotengine.advanced import Sankey as _engine_Sankey
from plotengine._data import VIError as _engine_VIError
from plotengine.core import configure as _engine_configure
from plotengine.data_only import data_only_option as _engine_data_only_option
import math
import pytest
import polars as pl


@pytest.mark.parametrize("lower,estimate,upper",[(None,2.,4.),(1.,2.,None)])
def test_forest_incomplete_bounds_refuse_without_mutating_source(lower,estimate,upper):
 d=pl.DataFrame({'label':['A'],'lo':pl.Series([lower],dtype=pl.Float64),'hi':pl.Series([upper],dtype=pl.Float64),'est':[estimate]});before=d.clone()
 with pytest.raises(_engine_VIError,match='VI_FOREST_ONE_SIDED'):_engine_Forest(d,'label','est','lo','hi')
 assert d.equals(before)

@pytest.mark.parametrize("lower,estimate,upper",[(1.,None,3.),(1.,4.,3.),(3.,2.,1.),(None,2.,None)])
def test_supplied_interval_meaning_is_not_estimated_or_reordered(lower,estimate,upper):
 d=pl.DataFrame({'label':['A'],'lo':pl.Series([lower],dtype=pl.Float64),'hi':pl.Series([upper],dtype=pl.Float64),'est':pl.Series([estimate],dtype=pl.Float64)})
 c=_engine_Forest(d,'label','est','lo','hi');assert c.data().equals(d)
 assert c.option['series'][0]['data'][0]==[estimate,'A',lower,upper]

def test_retained_safe_options_keep_data_and_refuse_caller_callbacks(tmp_path):
 import json
 d=pl.DataFrame({'x':['a','b'],'y':[-0.,1.0000000000000002]})
 c=_engine_Bars(d,'x','y');o=_engine_data_only_option(c)
 assert o['dataset']==c.option['dataset'];json.dumps(o)
 f=_engine_Forest(pl.DataFrame({'s':['A'],'e':[2.],'lo':[1.],'hi':[3.]}),'s','e','lo','hi',reference=0.)
 out=_engine_data_only_option(f);assert out['series'][0]['data'][0]['coords']==[[1.,'A'],[3.,'A']]
 assert out['series'][1]['data']==[[2.,'A']]
 assert out['series'][2]['markLine']['data']==[{'xAxis':0.}]
 assert 'renderItem' in f.option['series'][0];json.dumps(out)
 with _engine_configure(trust=True):bad=c._customize(tooltip_formatter=_engine_JS('function(p){return p.name;}'))
 with pytest.raises(_engine_VIError,match='caller'):_engine_data_only_option(bad)
 assert c.data().equals(d)

def test_currency_requires_an_explicit_supplied_unit():
 c=_engine_Bars(pl.DataFrame({'x':['a'],'y':[1.]}),'x','y')
 with pytest.raises(_engine_VIError,match='VI_FORMATTER'):c._customize(y_formatter='currency')
 assert c._customize(y_formatter='{value} USD').option['yAxis']['axisLabel']['formatter']=='{value} USD'

def test_aware_temporal_instants_use_time_axis_with_explicit_UTC():
 from datetime import datetime, timezone
 d=pl.DataFrame({'t':[datetime(2026,3,8,6,tzinfo=timezone.utc),datetime(2026,3,8,7,tzinfo=timezone.utc)],'v':[1.,2.]})
 c=_engine_Lines(d,'t','v');assert c.option['xAxis']['type']=='time';assert c.option['useUTC'] is True;assert c.data().equals(d)
 assert _engine_Lines(d,'t','v',native={'useUTC':False}).option['useUTC'] is False
 naive=d.with_columns(pl.col('t').dt.replace_time_zone(None));assert _engine_Lines(naive,'t','v').option['xAxis']['type']=='category'
 with pytest.raises(_engine_VIError,match='VI_LINK'):_engine_Display(c,c,link=True)

def test_public_sankey_safe_export_keeps_supplied_flow_values():
 f=pl.DataFrame({'src':['A','A'],'dst':['B','C'],'v':[1.0000000000000002,-0.]})
 c=_engine_Sankey(f,'src','dst','v');o=_engine_data_only_option(c)
 assert [r['value'] for r in o['series'][0]['links']]==f['v'].to_list()
 assert c.inspect()['family']=='vi_sankey'
