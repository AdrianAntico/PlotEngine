import plotengine as vi
# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.charts import Lines as _engine_Lines
from plotengine.core import open_chart as _engine_open_chart
import polars as pl

import pytest

@pytest.mark.parametrize('rows',[120,480])
@pytest.mark.parametrize('family',['Lines','Areas','Bars'])
def test_off_retires_generated_navigation(tmp_path,rows,family):
 d=pl.DataFrame({'x':range(rows),'a':[-0.,1.0000000000000002]+[float(i%17)for i in range(rows-2)]})
 c=getattr(vi,family)(data=d,x='x',y='a',theme='nocturne')
 q=c._customize(zoom=False);q.save(tmp_path/'quiet.vi');r=_engine_open_chart(tmp_path/'quiet.vi')
 assert q._datasets is c._datasets
 assert q.option['series']==c.option['series'] and q.option['dataset']==c.option['dataset']
 assert q.option['grid']['bottom']==r.option['grid']['bottom']
 assert not q.option['toolbox']['feature']['dataZoom'].get('show',True)
 assert not q.option.get('dataZoom')
 assert all(not (b.get('option') or {}).get('dataZoom') for b in q.option.get('media') or [])
 for k in ('top','bottom'):assert q.option['legend'].get(k)==r.option['legend'].get(k)
 assert r.data().equals(d)

@pytest.mark.parametrize('position',['left','right','bottom','top','none','auto'])
def test_off_preserves_named_legend(tmp_path,position):
 d=pl.DataFrame({'x':range(480),'a':range(480),'b':range(480)})
 q=_engine_Lines(data=d,x='x',y=['a','b'])._customize(legend=position)._customize(zoom=False)
 q.save(tmp_path/'named.vi');r=_engine_open_chart(tmp_path/'named.vi')
 for k in ('top','bottom','left','right','orient','show'):
  assert q.option['legend'].get(k,'horizontal'if k=='orient'else None)==r.option['legend'].get(k,'horizontal'if k=='orient'else None)

def test_off_keeps_padding_and_authored_native():
 d=pl.DataFrame({'x':range(480),'a':range(480)})
 c=_engine_Lines(data=d,x='x',y='a',padding={'bottom':131},native={'toolbox':{'feature':{'dataZoom':{'show':True}}},'grid':{'bottom':147},'media':[{'query':{'maxWidth':500},'option':{'grid':{'bottom':173},'dataZoom':None}}]})
 q=c._customize(zoom=False)
 assert q.option['grid']['bottom']==147 and q.option['media'][0]['option']['grid']['bottom']==173
 assert q.option['media'][0]['option']['dataZoom'] is None
 assert q.option['toolbox']['feature']['dataZoom']['show'] is True
 c=_engine_Lines(data=d,x='x',y='a')._customize(padding={'bottom':131});q=c._customize(zoom=False)
 assert q.option['grid']['bottom']==131

def test_off_then_on_restores_existing_range_tool():
 d=pl.DataFrame({'x':range(480),'a':range(480)})
 c=_engine_Lines(data=d,x='x',y='a');q=c._customize(zoom=False)._customize(zoom=True)
 assert q._datasets is c._datasets and len(q.option['dataZoom'])==2
 assert q.option['toolbox']['feature']['dataZoom']['show'] is True
 q=_engine_Lines(data=d,x='x',y='a',native={'toolbox':{'feature':{'dataZoom':{'show':False}}}})._customize(zoom=False)._customize(zoom=True)
 assert q.option['toolbox']['feature']['dataZoom']['show'] is False

def test_live_highlevel_retirement_is_data_free_and_explicit():
 from concurrent.futures import ThreadPoolExecutor
 from test_live_ordering import command,ack
 d=pl.DataFrame({'x':range(240),'a':range(240)})
 c=_engine_Lines(data=d,x='x',y='a')
 with c.serve() as live,ThreadPoolExecutor(max_workers=1) as pool:
  request=pool.submit(live._customize,zoom=False)
  packet=command(live)
  assert packet['op']=='style' and packet['option']['dataZoom']==[]
  # An unchanged theme-only media branch is omitted from the minimal style delta.
  assert all('dataZoom' not in b.get('option',{}) for b in packet['option'].get('media',[]))
  assert packet['settings']=={'replaceMerge':['dataZoom']}
  assert not {'chart','charts','dataset','series'}&set(packet)
  assert not {'dataset','series'}&set(packet['option'])
  ack(live,packet);request.result(timeout=3)
  assert live.snapshot().data().equals(d)
  assert all('dataZoom' not in b.get('option',{}) for b in live.snapshot().option.get('media',[]))

def test_live_retirement_does_not_remove_explicit_native_navigator():
 from concurrent.futures import ThreadPoolExecutor
 from test_live_ordering import command,ack
 c=_engine_Lines(data=pl.DataFrame({'x':range(240),'a':range(240)}),x='x',y='a',native={'dataZoom':[{'type':'inside','start':20,'end':80}]})
 with c.serve() as live,ThreadPoolExecutor(max_workers=1) as pool:
  request=pool.submit(live._customize,zoom=False)
  packet=command(live)
  assert 'settings' not in packet or 'dataZoom' not in packet['settings'].get('replaceMerge',[])
  ack(live,packet);request.result(timeout=3)
  assert live.snapshot().option['dataZoom']
