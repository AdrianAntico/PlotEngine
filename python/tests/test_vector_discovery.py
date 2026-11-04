import plotengine as vi
"""Public discovery must expose complete implemented routes of an existing capability."""
# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.discovery import capabilities as _engine_capabilities
from plotengine.spec import from_spec as _engine_from_spec
from plotengine.core import open_chart as _engine_open_chart
import math
import polars as pl



def test_vectors_are_found_by_public_name_and_existing_family(tmp_path):
    by_name=_engine_capabilities('Vectors3D')
    row=next(r for r in by_name if r['id']=='echarts.line3D')
    same=next(r for r in _engine_capabilities('line3D') if r['id']=='echarts.line3D')
    assert row==same
    assert row['python_constructors']==['Path3D','Vectors3D']
    binding=next(b for b in row['python_bindings'] if b['python']=='Vectors3D')
    assert binding['shared_constructor']=='vi_vectors_3d'
    assert 'xend:' in binding['signature'] and 'zend:' in binding['signature']
    data=pl.DataFrame({'id':['left','right'],'x':[-0.,1.+2**-52], 'y':[1e-9,2.], 'z':[3.,4.],
                       'xe':[1.,2.], 'ye':[2.,3.], 'ze':[4.,5.]})
    before=data.clone()
    chart=getattr(vi,binding['python'])(data,x='x',y='y',z='z',xend='xe',yend='ye',zend='ze',id='id')
    chart.save(tmp_path/'vectors.vi')
    opened=_engine_open_chart(tmp_path/'vectors.vi')
    compiled=_engine_from_spec(opened.to_spec(),{'data':data})
    modified=opened._replace_data(data.with_columns((pl.col('ze')+1).alias('ze')))
    assert [s['id'] for s in chart.option['series']]==['vector:left','vector:right','supplied-vector-ends','supplied-vector-origins']
    assert opened.option==compiled.option==chart.option
    assert modified.option['series'][0]['data'][1][2]==5.
    assert opened.option['series'][0]['data'][1][2]==4.
    assert math.copysign(1,opened.option['series'][0]['data'][0][0])==-1
    assert opened.option['series'][1]['data'][0][0]==1.+2**-52
    assert data.equals(before)


def test_discovery_is_read_only_and_does_not_advertise_missing_exports():
    first=_engine_capabilities('line3D')
    next(r for r in first if r['id']=='echarts.line3D')['python_bindings'].clear()
    again=next(r for r in _engine_capabilities('line3D') if r['id']=='echarts.line3D')
    assert 'Vectors3D' in again['python_constructors']
    all_rows=_engine_capabilities()
    for row in all_rows:
        for binding in row['python_public_bindings']:
            target=vi
            # Existing catalog routes include Chart.save, an instance method,
            # as well as root exports. Resolve the advertised qualified path.
            for component in binding['python'].split('.'):
                target=getattr(target,component)
            assert callable(target)
        assert len({b['shared_constructor'] for b in row['python_bindings']})==len(row['python_bindings'])
    assert not any(b['shared_constructor']=='vi_contour_geometry' for r in all_rows for b in r['python_bindings'])
    playback=next(r for r in all_rows if r['id']=='interaction.frame_controls')
    assert playback['python_bindings'][0]['route']=='direct_call'
