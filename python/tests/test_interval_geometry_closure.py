# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.data_only import data_only_option as _engine_data_only_option
import math
import polars as pl

def test_interval_domain_uses_valid_segments_without_an_estimate_and_is_straight():
 for lower,estimate,upper in [(1.,2.,3.),(1.,None,3.),(-1e300,None,1e300),(1.,4.,3.),(3.,None,1.),(-0.,0.,1.)]:
  data=pl.DataFrame({'row':['A'],'lower':[lower],'estimate':pl.Series([estimate],dtype=pl.Float64),'upper':[upper]});before=data.clone()
  o=_engine_data_only_option(data,label='row',lower='lower',estimate='estimate',upper='upper')
  assert data.equals(before)
  assert o['series'][0]['data'][0]['coords']==[[lower,'A'],[upper,'A']]
  assert o['series'][0]['lineStyle']['curveness']==0
  values=[lower,upper]+([] if estimate is None else [estimate]);assert o['xAxis'][0]['min']==min(values);assert o['xAxis'][0]['max']==max(values)
  if lower==0:assert math.copysign(1.,o['series'][0]['data'][0]['coords'][0][0])==math.copysign(1.,lower)
def test_incomplete_pair_not_drawn_reference_and_outside_estimate_stay_supplied():
 d=pl.DataFrame({'row':['A'],'lo':pl.Series([None],dtype=pl.Float64),'hi':[100.],'est':[2.]})
 o=_engine_data_only_option(d,label='row',lower='lo',upper='hi',estimate='est',reference=-1.)
 assert o['series'][0]['data']==[];assert o['xAxis'][0]['min']==-1.;assert o['xAxis'][0]['max']==2.
 assert o['series'][1]['data']==[[2.,'A']];assert [s['id'] for s in o['series']]==['vi:supplied-interval','vi:supplied-estimate','vi:supplied-reference']
