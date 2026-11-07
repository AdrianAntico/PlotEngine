# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.charts import Bars as _engine_Bars
from plotengine.core import Chart as _engine_Chart
from plotengine.advanced import Heatmap as _engine_Heatmap
from plotengine.charts import Lines as _engine_Lines
from plotengine.charts import Points as _engine_Points
from plotengine.advanced import Points3D as _engine_Points3D
from plotengine.design import design as _engine_design
from plotengine.core import open_chart as _engine_open_chart
import copy
import polars as pl


def supplied(n=120):return pl.DataFrame({'x':list(range(n)),'y':[float(i%17)for i in range(n)],'other':[float(i%13)for i in range(n)]})

def test_adaptation_is_native_presentation_only_and_reversible_by_width(tmp_path):
 d=supplied();c=_engine_Lines(data=d,x='x',y=['y','other']);before=d.clone()
 assert c.data().equals(before)
 sliders=[z for z in c.option['dataZoom'] if z.get('type')=='slider' and 'xAxisIndex' in z]
 assert sliders and sliders[0].get('show', True) is True
 assert all(z.get('filterMode')=='none' for z in c.option['dataZoom'])
 assert not any(z.get('show') is False for b in c.option['media'] for z in (b.get('option') or {}).get('dataZoom') or [])
 branches=c.option['media']
 assert all('dataset'not in b['option']and all('data'not in s and 'encode'not in s for s in b['option'].get('series',[]))for b in branches)
 p=tmp_path/'nav.vi';c.save(p);o=_engine_open_chart(p);assert o.data().equals(d)and o.option['media']==c.option['media']
 updated=c._replace_data(data=supplied(30))
 assert updated.data().equals(supplied(30))
 assert any(z.get('type')=='slider' and z.get('show', True) is not False for z in updated.option['dataZoom'])
 assert all(z.get('filterMode')=='none' for z in updated.option['dataZoom'])

def test_named_and_native_overrides_remain_explicit():
 d=supplied();c=_engine_Lines(d,'x',['y','other']);old=copy.deepcopy(c.option)
 q=c._customize(zoom=False,show_symbol=True)
 assert all(b['option'].get('dataZoom', [])==[] for b in q.option['media'])
 assert all(s['showSymbol'] for s in q.option['series'])
 assert all(s.get('labelLayout',{}).get('moveOverlap')=='shiftY' for s in q.option['series'])
 assert all('showSymbol' not in s for b in q.option['media'] for s in b.get('option',{}).get('series',[]))
 q=c._customize(series='other',show_symbol=True)
 assert next(s for s in q.option['series']if s['name']=='other')['showSymbol'] is True
 assert c.option==old
 native={'media':[{'query':{'maxWidth':500},'option':{'title':{'text':'Caller branch'}}}]}
 assert _engine_Lines(d,'x','y',native=native).option['media']==native['media']
 explicit=_engine_Lines(d,'x','y',zoom=False,show_symbol=False)
 assert explicit.option.get('dataZoom')==[] and not explicit.option['series'][0]['showSymbol']

def test_native_category_spacing_and_noncartesian_contracts():
 d=supplied().with_columns(pl.col('x').cast(pl.String));c=_engine_Lines(d,'x','y')
 assert c.option['series'][0]['showAllSymbol']=='auto'
 assert all(not b['option'].get('series')for b in c.option.get('media') or [])
 bars=_engine_Bars(d,'x','y');assert any(b['option']['dataZoom'][-1]['show']for b in bars.option['media'])
 scatter=_engine_Points(d,'x','y')
 # Theme-owned narrow typography does not introduce a viewport branch.
 assert all('dataZoom' not in b.get('option',{}) for b in scatter.option.get('media',[]))

def test_advanced_semantic_export_and_native_quiet_choices():
 d=pl.DataFrame({'x':[0.,1.],'y':[0.,1.],'z':[1.,2.]})
 c=_engine_Heatmap(d,'x','y','z');assert 'saveAsImage'in c.option['toolbox']['feature']
 assert _engine_Points3D(d,'x','y','z').option['toolbox']['show'] is False
 assert _engine_Points3D(d,'x','y','z',native={'toolbox':{'show':True}}).option['toolbox']['show'] is True
 assert _engine_Heatmap(d,'x','y','z',native={'toolbox':{'show':False}}).option['toolbox']['show'] is False
 raw=_engine_Chart({'series':[{'type':'pie','data':[1,2]}],'toolbox':{'show':False}})
 assert raw._customize(theme='nocturne').option['toolbox']['show'] is False
 assert _engine_Lines(supplied(),'x','y',design=_engine_design(interaction='quiet')).option['toolbox']['show'] is False
