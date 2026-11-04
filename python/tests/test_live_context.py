# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.experience import Display as _engine_Display
from plotengine._data import VIError as _engine_VIError
from concurrent.futures import ThreadPoolExecutor

import pytest

from test_live_ordering import chart, command, ack


@pytest.mark.parametrize("kind", ["chart", "many", "patch", "append"])
@pytest.mark.parametrize("change", [True, False])
def test_style_ack_cannot_certify_old_recipe_over_uncompleted_data_change(kind, change):
    with chart(0).serve() as live, ThreadPoolExecutor(max_workers=1) as pool:
        def data_call():
            if kind == "chart":return live._replace_chart(chart(9), timeout=0)
            if kind == "many":return live._replace_many({0:chart(9)}, timeout=0)
            if kind == "patch":return live._patch_native({"series": []}, timeout=0)
            return live.append_data({"seriesIndex":0,"data":[["B",9]]}, timeout=0)
        with pytest.raises(TimeoutError):data_call()
        data = command(live)
        style = pool.submit(live._customize, **({"title":"New title"} if change else {}))
        edit = command(live)
        ack(live, edit)
        style.result(timeout=2)
        assert live._templates[0] is None
        ack(live, data)
        assert live._templates[0] is None
        with pytest.raises(_engine_VIError, match="VI_LIVE_STYLE"):
            live._customize(title="Must not use obsolete supplied values")
        known = chart(11)
        recovery = pool.submit(live._replace_chart, known)
        ack(live, command(live))
        recovery.result(timeout=2)
        assert live._templates[0] is known


def test_other_output_pending_data_does_not_invalidate_independent_style():
    with _engine_Display(chart(0),chart(0)).serve() as live, ThreadPoolExecutor(max_workers=1) as pool:
        with pytest.raises(TimeoutError):live._replace_chart(chart(9), index=1, timeout=0)
        data = command(live)
        style = pool.submit(live._customize, index=0, title="Independent")
        ack(live, command(live))
        style.result(timeout=2)
        assert live._templates[0] is not None
        ack(live, data)
        assert live._templates[0] is not None


def test_complete_newer_update_remains_known_despite_older_pending_data():
    newest = chart(11)
    with chart(0).serve() as live, ThreadPoolExecutor(max_workers=1) as pool:
        with pytest.raises(TimeoutError):live._replace_chart(chart(9), timeout=0)
        older = command(live)
        update = pool.submit(live._replace_chart, newest)
        ack(live, command(live))
        update.result(timeout=2)
        ack(live, older)
        assert live._templates[0] is newest
