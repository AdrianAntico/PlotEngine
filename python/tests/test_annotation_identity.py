from plotengine.charts import Points as _engine_Points
from plotengine.design import designs as _engine_designs
from plotengine.core import open_chart as _engine_open_chart
import polars as pl

def supplied():
    return pl.DataFrame({'t': [0, 1, 2], 'id': ['a'] * 3, 'x': [-0.0, 0.25, 0.5], 'y': [1.0000000000000002, 0.2, 0.4], 'note': ['Exact {c}', None, 'Return'], 'nx': [-0.0, None, 0.5], 'ny': [1.0000000000000002, None, 0.4]})

def test_six_annotation_identities_rewind_and_archive_without_changing_science(tmp_path):
    d = supplied()
    for name in _engine_designs().inspect():
        c = _engine_Points(d, 'x', 'y', theme=name)._evolve(time='t', keys='id', GuideParams=_engine_Points(d, 'x', 'y', theme=name).GuideParams(point=['nx', 'ny', 'note']))
        p = c.option['series'][0]['markPoint']['data'][-1]
        t = c.option['tooltip']
        assert p['label']['backgroundColor'] == t['backgroundColor']
        assert p['label']['color'] == t['textStyle']['color']
        assert p['itemStyle']['color'] == t['borderColor']
        assert p['name'] == 'Exact {c}' and p['coord'] == [-0.0, 1.0000000000000002]
        assert 'markPoint' not in c._evolve(index=2).option['series'][0]
        f = tmp_path / (name + '.vi')
        c.save(f)
        r = _engine_open_chart(f)
        assert r.option['series'][0]['markPoint'] == c.option['series'][0]['markPoint']
        assert r.data().equals(d)

def test_authored_callout_style_and_literal_text_still_win():
    d = supplied()
    native = {'series': [{'markPoint': {'label': {'color': '#123456', 'backgroundColor': '#fff4cc', 'borderColor': '#667788', 'fontFamily': 'Georgia'}, 'itemStyle': {'color': '#abcdef'}}}]}
    c = _engine_Points(d, 'x', 'y', theme='nocturne', native=native)._evolve(time='t', keys='id', GuideParams=_engine_Points(d, 'x', 'y', theme='nocturne', native=native).GuideParams(point=['nx', 'ny', 'note']))
    p = c.option['series'][0]['markPoint']['data'][-1]
    for k, v in native['series'][0]['markPoint']['label'].items():
        assert p['label'][k] == v
    assert p['itemStyle']['color'] == '#abcdef' and p['label']['formatter'] == '{b}'
