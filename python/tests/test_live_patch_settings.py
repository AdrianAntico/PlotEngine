# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.experience import Display as _engine_Display
from plotengine._data import VIError as _engine_VIError
from concurrent.futures import ThreadPoolExecutor
import pytest

from test_live_ordering import chart,command,ack

@pytest.mark.parametrize('settings', [dict(notMerge=True),dict(notMerge=[]),dict(notMerge={}),dict(replaceMerge='series'),dict(replaceMerge=['dataset']),dict(replaceMerge=['xAxis','series'])])
def test_replacement_settings_invalidate_retained_data(settings):
    with chart(9).serve() as live,ThreadPoolExecutor(max_workers=1) as pool:
        patch=pool.submit(live._patch_native,{'title':{'text':'Native replacement'}},settings=settings)
        cmd=command(live)
        assert cmd['settings']==settings
        assert cmd['option']=={'title':{'text':'Native replacement'}}
        ack(live,cmd);patch.result(timeout=2)
        assert live._templates[0] is None
        with pytest.raises(_engine_VIError,match='VI_LIVE_STYLE'):live._customize(title='Must refuse stale context')

@pytest.mark.parametrize('settings', [{},dict(notMerge=False),dict(notMerge=None),dict(replaceMerge=None),dict(replaceMerge='title'),dict(replaceMerge=['title','legend']),dict(lazyUpdate=True)])
def test_ordinary_native_presentation_preserves_retained_context(settings):
    original=chart(9)
    with original.serve() as live,ThreadPoolExecutor(max_workers=1) as pool:
        patch=pool.submit(live._patch_native,{'title':{'text':'Presentation'}},settings=settings)
        ack(live,command(live));patch.result(timeout=2)
        assert live._templates[0] is original


def test_pending_replacement_blocks_later_style_recipe_and_known_update_recovers():
    with _engine_Display(chart(0),chart(0)).serve() as live,ThreadPoolExecutor(max_workers=1) as pool:
        with pytest.raises(TimeoutError):live._patch_native({'title':{'text':'Replacement'}},index=1,settings={'notMerge':True},timeout=0)
        old=command(live)
        edit=pool.submit(live._customize,index=1,title='Later presentation')
        ack(live,command(live));edit.result(timeout=2)
        assert live._templates[1] is None
        assert live._templates[0] is not None
        known=chart(12);update=pool.submit(live._replace_chart,known,index=1)
        ack(live,command(live));update.result(timeout=2)
        ack(live,old)
        assert live._templates[1] is known
