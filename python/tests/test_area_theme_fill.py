# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.charts import Areas as _engine_Areas
from plotengine.charts import Lines as _engine_Lines
from plotengine.charts import layer as _engine_layer
from plotengine.core import open_chart as _engine_open_chart
from plotengine.design import options as _engine_options
import polars as pl


def test_area_theme_gradient_restyle_archive_and_native_precedence(tmp_path):
 d=pl.DataFrame({'x':[0.,1.,2.],'y':[-0.,1.0000000000000002,3.],'other':[2.,3.,4.]})
 c=_engine_Areas(dt=d,XVar='x',YVar='y')
 assert c.option['series'][0]['areaStyle']['color']['type']=='linear'
 assert c.data().equals(d)
 flat=c._customize(design='ink');assert isinstance(flat.option['series'][0]['areaStyle']['color'],str)
 grad=flat._customize(design='nocturne');assert grad.option['series'][0]['areaStyle']['color']['type']=='linear'
 p=tmp_path/'area.vi';grad.save(p);assert _engine_open_chart(p).option==grad.option
 explicit=_engine_Areas(dt=d,XVar='x',YVar='y',native=_engine_options(**{'series[0].areaStyle.color':'#B01133'}))._customize(design='nocturne')
 assert explicit.option['series'][0]['areaStyle']['color']=='#B01133'
 layered=_engine_Lines(dt=d,XVar='x',YVar='y',layers=[_engine_layer(y='other',type='area',native={'areaStyle':{'color':'#B01133'}})])._customize(design='copper')
 assert layered.option['series'][1]['areaStyle']['color']=='#B01133'
 assert layered.data().equals(d)
