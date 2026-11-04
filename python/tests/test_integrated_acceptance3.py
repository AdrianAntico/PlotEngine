# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.charts import Areas as _engine_Areas
from plotengine.charts import Bars as _engine_Bars
from plotengine.experience import Display as _engine_Display
from plotengine.charts import Lines as _engine_Lines
from plotengine.charts import Points as _engine_Points
from plotengine._data import VIError as _engine_VIError
from plotengine.core import open_chart as _engine_open_chart
import math
import polars as pl
import pytest

from plotengine.core import presentation_patch

@pytest.mark.parametrize('constructor',[_engine_Points,_engine_Lines,_engine_Areas,_engine_Bars])
def test_theme_only_edits_keep_scientific_refs_and_small_native_patches(constructor,tmp_path):
 d=pl.DataFrame({'id':['A','B'],'x':[0.,1.],'y':[-0.,1.0000000000000002]})
 c=constructor(d,'x','y',keys='id')
 for theme in ['editorial','studio','nocturne','editorial']:
  changed=c._customize(theme=theme)
  assert changed._option['dataset'] is c._option['dataset']
  patch=presentation_patch(c._option,changed._option)
  assert 'dataset' not in patch
  assert all('data' not in s for s in patch.get('series',[]))
  assert changed.data().equals(d)
  assert math.copysign(1,changed.data()['y'][0])==-1
  c=changed
 c.save(tmp_path/'chart.vi');assert _engine_open_chart(tmp_path/'chart.vi').data().equals(d)

def test_changed_native_data_still_refuses_lightweight_style_admission():
 d=pl.DataFrame({'x':[0.,1.],'y':[1.,2.]});c=_engine_Lines(d,'x','y')
 changed=dict(c._option,dataset=[{'source':{'x':[0.,1.],'y':[9.,10.]}}])
 with pytest.raises(_engine_VIError,match='VI_LIVE_STYLE'):presentation_patch(c._option,changed)


def test_layout_wait_never_turns_hidden_geometry_into_paint(monkeypatch):
 c=_engine_Lines(pl.DataFrame({'x':[0.,1.],'y':[1.,2.]}),'x','y')
 with _engine_Display(c,c).serve() as live:
  state={'chart_id':'native-0','revision':4,'status':'applied','stage':'render_finished'}
  receipt={'layout_id':'board','outputs':[{'index':0,'state':state,'layout':{'paint':'native-finished'}},{'index':1,'state':dict(state,chart_id='native-1'),'layout':{'paint':'deferred-hidden'}}]}
  calls=[]
  def observed(*,index,timeout):calls.append(index);return state
  monkeypatch.setattr(live,'state',observed)
  with pytest.raises(_engine_VIError,match='VI_LAYOUT_PAINT_PENDING'):live.wait_painted(receipt)
  assert not calls
  assert live.wait_painted(receipt,index=0)==state
  assert calls==[0]
