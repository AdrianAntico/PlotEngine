# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.native_families import Tree as _engine_Tree
import polars as pl


def test_horizontal_tree_label_reading_preserves_topology_and_overrides():
    d=pl.DataFrame(dict(id=['root','leaf'],parent=[None,'root'],label=['Supplied regional network','Eastern observations']))
    for theme in ['nocturne','studio','editorial','journal']:
        for orient in ['LR','RL']:
            c=_engine_Tree(d,label='label',theme=theme,orient=orient);s=c.option['series'][0]
            assert s['label']['width']==84 and s['label']['overflow']=='break'
            assert s['label']['align']=='center'
            assert s['leaves']['label']['align']=='center'
            assert s['data'][0]['id']=='root' and s['data'][0]['children'][0]['id']=='leaf'
    c=_engine_Tree(d,label='label',native={'series':[{'label':{'width':180,'overflow':'truncate','align':'center'}}]})
    assert c.option['series'][0]['label']['width']==180
    assert c.option['series'][0]['label']['overflow']=='truncate'
    assert c.option['series'][0]['label']['align']=='center'

def test_dense_parallel_caption_fits_320px_without_dropping_axes():
    from plotengine.remaining import _parallel_dense_media
    media=_parallel_dense_media([f'Dimension {i}' for i in range(10)],True,None)
    assert media[0]['option']['title']['subtextStyle']['width']==256
    assert len(media[0]['option']['parallelAxis'])==10
