import inspect
import math
import polars as pl
import pytest
import visualization_intelligence as vi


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
    named=vi.from_spec(vi.spec(family,'supplied',mapping=mapping),{'supplied':geometry})
    existing=vi.from_spec(vi.spec(alias,'supplied',mapping=mapping),{'supplied':geometry})
    assert named.option==existing.option
    assert named.option['series'][0]['type']==kind
    assert geometry.equals(original)


@pytest.mark.parametrize('size',[0, 5.5, 31])
def test_point_size_survives_spec_archive_and_data_modification(geometry,tmp_path,size):
    original=geometry.clone()
    c=vi.Points3D(geometry,'x','y','z',symbol_size=size,title='Supplied geometry')
    compiled=vi.from_spec(c.to_spec(),{'data':geometry})
    c.save(tmp_path/'points.vi')
    reopened=vi.open_chart(tmp_path/'points.vi')
    new=geometry.with_columns((pl.col('z')+1).alias('z'))
    modified=reopened.update(new).customize(title='Modified supplied geometry')
    for chart in (c,compiled,reopened,modified):
        assert chart.option['series'][0]['symbolSize']==size
        assert chart.to_spec()['args']['symbol_size']==size
        rows=chart.option['series'][0]['data']
        assert math.copysign(1,rows[0][0])==-1
        assert rows[0][1]==1e-9 and rows[1][0]==1.+2**-52
    assert modified.option['series'][0]['data'][1][2]==5.
    assert reopened.option['series'][0]['data'][1][2]==4.
    assert geometry.equals(original)
    # Composition uses the same retained child specs and external datasets.
    vi.Display(c,modified).save(tmp_path/'board.vi')
    board=vi.open_chart(tmp_path/'board.vi')
    assert [x.option['series'][0]['symbolSize'] for x in board.charts]==[size,size]


def test_marker_size_is_discoverable_and_native_override_stays_authoritative(geometry,tmp_path):
    assert inspect.signature(vi.Points3D).parameters['symbol_size'].default==18
    rows=vi.capabilities('points3d')
    hit=next(r for r in rows if r['id']=='echarts.scatter3D')
    assert 'symbol_size' in hit['python_bindings'][0]['signature']
    native={'series':[{'id':'vi:geometry','type':'scatter3D','symbolSize':42,'data':[[0,0,1]]}]}
    c=vi.Points3D(geometry,'x','y','z',symbol_size=31,native=native)
    c.save(tmp_path/'native.vi')
    assert vi.open_chart(tmp_path/'native.vi').option==c.option
