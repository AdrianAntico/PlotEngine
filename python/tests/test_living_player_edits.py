# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.experience import Display as _engine_Display
from plotengine.charts import Lines as _engine_Lines
from plotengine.charts import Points as _engine_Points
from plotengine.experience import Tabs as _engine_Tabs
from plotengine._data import VIError as _engine_VIError
from plotengine.discovery import capabilities as _engine_capabilities
from plotengine.discovery import discover as _engine_discover
from plotengine.core import open_chart as _engine_open_chart
from pathlib import Path
import tempfile
import polars as pl


def supplied():
    return pl.DataFrame({'t':[0,0,2,2,7,7],'id':['A','B']*3,'x':[-0.,1.+2**-52]*3,'y':[1.,2.,3.,4.,5.,6.]})

def test_reopened_player_inherits_roles_and_keeps_unaffected_values():
    d=supplied();player=_engine_Points(d.head(2),'x','y')._evolve(d,time='t',keys='id',interval=700,loop=True)
    with tempfile.TemporaryDirectory() as tmp:
        opened=_engine_open_chart(player.save(Path(tmp)/'player.vi'))._customize(title='Revised',palette=['#123456'])
        changed=d.with_columns(pl.when((pl.col('t')==7)&(pl.col('id')=='B')).then(pl.lit(6.9)).otherwise(pl.col('y')).alias('y'))
        edited=opened._evolve(changed,interval=250)
        assert edited._frames['frames'][2]['widget']['option']['dataset'][0]['source']['y']==[5.,6.9]
        assert edited._frames['frames'][2]['widget']['option']['title']['text']=='Revised'
        assert edited._frames['interval']==250 and edited._frames['loop'] is True
        assert opened._frames['frames'][2]['widget']['option']['dataset'][0]['source']['y']==[5.,6.]
        again=_engine_open_chart(edited.save(Path(tmp)/'again.vi'))
        assert again.to_spec()==edited.to_spec()
    assert d['y'].to_list()==[1.,2.,3.,4.,5.,6.]

def test_timing_edits_share_payloads_and_preserve_lazy_styles_and_dimensions():
    d=supplied();player=_engine_Points(d.head(2),'x','y',width=700,height=390)._evolve(d,time='t',keys='id')._customize(title='Styled')
    edited=player._evolve(interval=200,loop=True,show_controls=False)
    assert edited._frames['frames'] is player._frames['frames']
    assert edited._frame_ops==player._frame_ops and edited._frame_ops is not player._frame_ops
    assert edited.width==700 and edited.height==390
    assert edited._frames['show_controls'] is False and player._frames['show_controls'] is True
    assert edited._datasets.keys()==player._datasets.keys()
    for k in edited._datasets:assert edited._datasets[k] is player._datasets[k]

def test_timing_composition_keeps_static_panels_and_roundtrips():
    d=supplied();static=_engine_Lines(d.head(2),'x','y');p=_engine_Points(d.head(2),'x','y')._evolve(d,time='t',keys='id')
    board=_engine_Tabs(_engine_Display(static,p),p,titles=['Context','Player'])
    edited=board._evolve(interval=300,autoplay=False)
    assert edited.charts[0].charts[0] is static
    assert edited.charts[0].charts[1]._frames['interval']==300
    assert edited.charts[1]._frames['frames'] is p._frames['frames']
    with tempfile.TemporaryDirectory() as tmp:
        again=_engine_open_chart(edited.save(Path(tmp)/'board.vi'))
        assert again.to_spec()==edited.to_spec()

def test_frame_edit_refusals_are_structural():
    d=supplied();p=_engine_Points(d.head(2),'x','y')._evolve(d,time='t',keys='id')
    for kwargs in ({'interval':float('inf')},{'loop':1},{'show_controls':None},{'index':True},{'playback_group':''}):
        try:p._evolve(**kwargs)
        except _engine_VIError:pass
        else:raise AssertionError(kwargs)
    try:_engine_Points(d,'x','y')._evolve()
    except _engine_VIError as err:assert str(err).startswith('VI_EVOLUTION:')
    else:raise AssertionError('Guessed roles')

def test_start_guide_right_sizes_experiences_without_inferring_science():
    guide=_engine_discover()[0]
    assert [x['kind'] for x in guide['experience_choices']]==['static','interactive','timeline','scenario_comparison','linked_views']
    assert 'supplied' in guide['experience_limits'].lower()
    assert 'live.select' in guide['experience_choices'][1]['python']
    guide['experience_choices'][0]['requires'].clear()
    assert _engine_discover()[0]['experience_choices'][0]['requires']

def test_evolution_discovery_resolves_actual_public_methods():
    rows=_engine_capabilities('Frames and timeline')
    names={b['python_qualified'] for row in rows for b in row['python_bindings']}
    assert {'Chart.evolve','LiveSession.seek','LiveSession.play','LiveSession.pause'}<=names
    cards=_engine_discover('timeline',limit=5)
    routes={r['callable'] for c in cards for r in c['routes']}
    assert {'Chart.evolve','LiveSession.seek','LiveSession.play','LiveSession.pause'}<=routes
