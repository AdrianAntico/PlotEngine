# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.experience import Display as _engine_Display
from plotengine.advanced import Points3D as _engine_Points3D
from plotengine._data import VIError as _engine_VIError
from plotengine.discovery import capabilities as _engine_capabilities
from plotengine.spec import from_spec as _engine_from_spec
from plotengine.spec import modify_spec as _engine_modify_spec
from plotengine.core import open_chart as _engine_open_chart
from plotengine.spec import spec as _engine_spec
import inspect
import math
import polars as pl
import pytest



@pytest.fixture
def geometry():
    return pl.DataFrame({'x': [-0., 1.+2**-52], 'y': [1e-9, 2.], 'z': [3., 4.],
                         'xe': [1., 2.], 'ye': [2., 3.], 'ze': [4., 5.]})


@pytest.mark.parametrize('family,alias,kind', [
    ('Points3D', 'vi_points_3d', 'scatter3D'),
    ('Path3D', 'vi_path_3d', 'line3D'),
    ('Vectors3D', 'vi_vectors_3d', 'line3D'),
    ('Sankey', 'vi_sankey', 'sankey'),
])
def test_public_scientific_constructor_names_compile(family,alias,kind,geometry):
    mapping=dict(x='x', y='y', z='z')
    if family=='Vectors3D':mapping.update(xend='xe', yend='ye', zend='ze')
    if family=='Sankey':
        geometry=pl.DataFrame({'source':['a'], 'target':['b'], 'value':[1.+2**-52]})
        mapping=dict(source='source',target='target',value='value')
    original=geometry.clone()
    named=_engine_from_spec(_engine_spec(family,'supplied',mapping=mapping),{'supplied':geometry})
    existing=_engine_from_spec(_engine_spec(alias,'supplied',mapping=mapping),{'supplied':geometry})
    assert named.option==existing.option
    assert named.to_spec()['family']==alias
    assert named.option['series'][0]['type']==kind
    assert geometry.equals(original)


@pytest.mark.parametrize('size',[0, 5.5, 31])
def test_point_size_survives_spec_archive_and_data_modification(geometry,tmp_path,size):
    original=geometry.clone()
    c=_engine_Points3D(geometry,'x','y','z',symbol_size=size,title='Supplied geometry')
    compiled=_engine_from_spec(c.to_spec(),{'data':geometry})
    c.save(tmp_path/'points.vi')
    reopened=_engine_open_chart(tmp_path/'points.vi')
    new=geometry.with_columns((pl.col('z')+1).alias('z'))
    modified=reopened._replace_data(new)._customize(title='Modified supplied geometry')
    for chart in (c,compiled,reopened,modified):
        assert chart.option['series'][0]['symbolSize']==size
        assert chart.to_spec()['args']['point_size']==size
        assert 'symbol_size' not in chart.to_spec()['args']
        rows=chart.option['series'][0]['data']
        assert math.copysign(1,rows[0][0])==-1
        assert rows[0][1]==1e-9 and rows[1][0]==1.+2**-52
    assert modified.option['series'][0]['data'][1][2]==5.
    assert reopened.option['series'][0]['data'][1][2]==4.
    assert geometry.equals(original)
    # Composition uses the same retained child specs and external datasets.
    _engine_Display(c,modified).save(tmp_path/'board.vi')
    board=_engine_open_chart(tmp_path/'board.vi')
    assert [x.option['series'][0]['symbolSize'] for x in board.charts]==[size,size]


def test_marker_size_is_discoverable_and_native_override_stays_authoritative(geometry,tmp_path):
    assert inspect.signature(_engine_Points3D).parameters['symbol_size'].default==18
    rows=_engine_capabilities('points3d')
    hit=next(r for r in rows if r['id']=='echarts.scatter3D')
    assert 'symbol_size' in hit['python_bindings'][0]['signature']
    native={'series':[{'id':'vi:geometry','type':'scatter3D','symbolSize':42,'data':[[0,0,1]]}]}
    c=_engine_Points3D(geometry,'x','y','z',symbol_size=31,native=native)
    c.save(tmp_path/'native.vi')
    assert _engine_open_chart(tmp_path/'native.vi').option==c.option


@pytest.mark.parametrize('family',['Points3D','vi_points_3d','echarts.scatter3D'])
def test_existing_shared_point_size_argument_and_conflict(geometry,family):
    shared=_engine_spec(family,'supplied',mapping=dict(x='x',y='y',z='z'),args=dict(point_size=23))
    chart=_engine_from_spec(shared,{'supplied':geometry})
    assert chart.option['series'][0]['symbolSize']==23
    assert chart.to_spec()['args']['point_size']==23
    python_spelling=_engine_modify_spec(shared,args=dict(symbol_size=23))
    exported=_engine_from_spec(python_spelling,{'supplied':geometry}).to_spec()
    assert exported['args']['point_size']==23 and 'symbol_size' not in exported['args']
    assert python_spelling['args']==dict(symbol_size=23)
    shared['args']['symbol_size']=31
    with pytest.raises(_engine_VIError,match='SPEC_ARGUMENT.*not both'):
        _engine_from_spec(shared,{'supplied':geometry})
