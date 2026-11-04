# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.advanced import Forest as _engine_Forest
from plotengine.spec import from_spec as _engine_from_spec
from plotengine.core import open_chart as _engine_open_chart
from pathlib import Path
import polars as pl
import pytest


@pytest.mark.parametrize('reference',[None,0.0,-2.5])
def test_forest_reference_survives_public_spec_save_and_data_update(tmp_path,reference):
    data=pl.DataFrame({'label':['owner quantiles'],'point':[2.0],'lo':[1.2160144061839782],'hi':[2.7839855938160216]})
    chart=_engine_Forest(data,'label','point','lo','hi',reference=reference,title='Supplied quantiles')
    path=chart.save(tmp_path/'interval.vi')
    restored=_engine_open_chart(path)
    assert restored.option==chart.option
    rebuilt=_engine_from_spec(chart.to_spec(),{'data':data})
    assert rebuilt.option==chart.option
    updated=restored._replace_data(data.with_columns(pl.lit(2.1).alias('point')))
    refs=[s for s in updated.option['series'] if s['id']=='vi:reference']
    assert [s['markLine']['data'][0]['xAxis'] for s in refs]==([] if reference is None else [reference])
    assert updated.option['series'][0]['data'][0][0]==2.1
