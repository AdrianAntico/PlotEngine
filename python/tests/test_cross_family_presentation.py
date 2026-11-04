# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.advanced import Boxes as _engine_Boxes
from plotengine.remaining import Parallel as _engine_Parallel
from plotengine.remaining import Treemap as _engine_Treemap
import polars as pl


def test_parallel_scaffold_and_explicit_override():
    d=pl.DataFrame({'a':[1.,2.],'b':[3.,4.]})
    for theme in ['nocturne','journal','aurora']:
        c=_engine_Parallel(d,['a','b'],title='Reading',design=theme)
        o=c.option
        assert o['parallelAxis'][0]['axisLine']['show'] is True
        assert o['parallel']['top']>=144
        assert o['dataset'][0]['source']['a']==[1.,2.]
    c=_engine_Parallel(d,['a','b'],native={'parallelAxis':[{'axisLine':{'show':False}},{'axisLine':{'show':False}}]})
    assert c.option['parallelAxis'][0]['axisLine']['show'] is False


def test_boxes_and_breadcrumb_paint_keep_supplied_values():
    d=pl.DataFrame({'label':['A','B'],'lo':[1,2],'q1':[2,3],'mid':[3,4],'q3':[4,5],'hi':[5,6]})
    b=_engine_Boxes(d,'label','lo','q1','mid','q3','hi')
    assert b.option['xAxis']['axisLabel']['interval']==0
    assert b.option['series'][0]['data']==[[1,2,3,4,5],[2,3,4,5,6]]
    tree=pl.DataFrame({'id':['root','a'],'parent':[None,'root'],'value':[10,10]})
    for design in ['nocturne','journal','aurora']:
        c=_engine_Treemap(tree,roots=['root'],design=design)
        paint=c.option['series'][0]['breadcrumb']['itemStyle']
        assert paint['color']!=paint['textStyle']['color']
