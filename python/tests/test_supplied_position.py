# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.experience import Display as _engine_Display
from plotengine.charts import Lines as _engine_Lines
from plotengine._data import VIError as _engine_VIError
from plotengine import World as _public_World
from plotengine.core import open_chart as _engine_open_chart
import math
import polars as pl
import pytest


def chart():
    d=pl.DataFrame({'t':[0.,1.,2.,3.],'id':['A']*4,'x':[-0.,1.+2**-52,2.,3.],'y':[4.,5.,6.,7.]})
    return _public_World(d,_engine_Lines(d.head(1),'x','y'),time='t',keys='id').charts[0]._evolve(index=3)

@pytest.mark.parametrize('entry',['update','evolve','display_data','display_refs','edit_view'])
def test_removed_earlier_frame_preserves_exact_supplied_position(entry,tmp_path):
    c=chart();c._selection_keys=('retained:A',);old=c.to_spec();d=c.data().filter(pl.col('t')!=0.)
    w=_engine_Display(c,c._customize(title='Peer'))
    if entry=='update':r=c._replace_data(d)
    elif entry=='evolve':r=c._evolve(d)
    elif entry=='display_data':r=w._replace_data(d).charts[0]
    elif entry=='edit_view':r=w._edit_view(0,data=d).charts[0]
    else:
        ref=w.to_spec()['children'][0]['data'];r=w._replace_data(data_refs={ref:d}).charts[0]
    assert r.inspect()['position']['coordinate']=={'t':2.} and r.inspect()['position']['index']==2
    assert r.inspect()['view_state']['selection']==['retained:A'] and c.to_spec()==old
    opened=_engine_open_chart(r.save(tmp_path/'same.vi'));assert opened.inspect()==r.inspect()

@pytest.mark.parametrize('entry',['update','evolve','display_refs'])
def test_absent_selected_state_refuses_without_mutation(entry):
    c=chart();old=c.to_spec();d=c.data().filter(pl.col('t')!=2.)
    with pytest.raises(_engine_VIError,match='VI_UPDATE_POSITION'):
        if entry=='update':c._replace_data(d)
        elif entry=='evolve':c._evolve(d)
        else:
            w=_engine_Display(c);w._replace_data(data_refs={w.to_spec()['children'][0]['data']:d})
    assert c.to_spec()==old

def test_explicit_index_is_an_explicit_new_supplied_position():
    c=chart();d=c.data().filter(pl.col('t')!=2.);r=c._evolve(d,index=3)
    assert r.inspect()['position']['coordinate']=={'t':3.}

def test_registry_input_reordering_and_restore_preserve_coordinate_and_values():
    c=chart()._evolve(index=2,frame_order='supplied');d=c.data().reverse();r=c._replace_data(d)
    assert r.inspect()['position']['coordinate']=={'t':1.} and r.inspect()['position']['index']==3
    assert r.data()['x'].to_list()==d['x'].to_list()
    restored=r._replace_data(c.data());assert restored.inspect()['position']['index']==2
    assert restored.data()['x'][1]==1.+2**-52 and math.copysign(1,restored.data()['x'][0])==-1


def test_equal_numeric_coordinate_with_new_type_does_not_silently_reidentify():
    c=chart();d=c.data().with_columns(pl.col('t').cast(pl.Int64))
    with pytest.raises(_engine_VIError,match='VI_UPDATE_POSITION'):c._replace_data(d)
