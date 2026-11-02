import math
import polars as pl
import pytest
import visualization_intelligence as vi
from visualization_intelligence.core import presentation_patch

@pytest.mark.parametrize('constructor',[vi.Points,vi.Lines,vi.Areas,vi.Bars])
def test_theme_only_edits_keep_scientific_refs_and_small_native_patches(constructor,tmp_path):
 d=pl.DataFrame({'id':['A','B'],'x':[0.,1.],'y':[-0.,1.0000000000000002]})
 c=constructor(d,'x','y',keys='id')
 for theme in ['editorial','studio','nocturne','editorial']:
  changed=c.customize(theme=theme)
  assert changed._option['dataset'] is c._option['dataset']
  patch=presentation_patch(c._option,changed._option)
  assert 'dataset' not in patch
  assert all('data' not in s for s in patch.get('series',[]))
  assert changed.data().equals(d)
  assert math.copysign(1,changed.data()['y'][0])==-1
  c=changed
 c.save(tmp_path/'chart.vi');assert vi.open_chart(tmp_path/'chart.vi').data().equals(d)

def test_changed_native_data_still_refuses_lightweight_style_admission():
 d=pl.DataFrame({'x':[0.,1.],'y':[1.,2.]});c=vi.Lines(d,'x','y')
 changed=dict(c._option,dataset=[{'source':{'x':[0.,1.],'y':[9.,10.]}}])
 with pytest.raises(vi.VIError,match='VI_LIVE_STYLE'):presentation_patch(c._option,changed)


def test_layout_wait_never_turns_hidden_geometry_into_paint(monkeypatch):
 c=vi.Lines(pl.DataFrame({'x':[0.,1.],'y':[1.,2.]}),'x','y')
 with vi.Display(c,c).serve() as live:
  state={'chart_id':'native-0','revision':4,'status':'applied','stage':'render_finished'}
  receipt={'layout_id':'board','outputs':[{'index':0,'state':state,'layout':{'paint':'native-finished'}},{'index':1,'state':dict(state,chart_id='native-1'),'layout':{'paint':'deferred-hidden'}}]}
  calls=[]
  def observed(*,index,timeout):calls.append(index);return state
  monkeypatch.setattr(live,'state',observed)
  with pytest.raises(vi.VIError,match='VI_LAYOUT_PAINT_PENDING'):live.wait_painted(receipt)
  assert not calls
  assert live.wait_painted(receipt,index=0)==state
  assert calls==[0]
