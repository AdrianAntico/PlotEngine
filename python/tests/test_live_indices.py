# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.experience import Display as _engine_Display
from plotengine._data import VIError as _engine_VIError
from concurrent.futures import ThreadPoolExecutor

import pytest

from test_live_ordering import chart,command,ack


@pytest.mark.parametrize("operation", ["state_bool","update_unknown","customize_list","ready_string","many_string","many_bool","many_mixed","many_empty"])
def test_invalid_public_target_refuses_before_enqueue_or_context_mutation(operation):
    with _engine_Display(chart(0),chart(0)).serve() as live:
        initial=dict(live._templates)
        def call():
            if operation=="state_bool":return live.state(index=True,timeout=0)
            if operation=="update_unknown":return live._replace_chart(chart(9),index=2,timeout=0)
            if operation=="customize_list":return live._customize(index=[],title="No update",timeout=0)
            if operation=="ready_string":return live.wait_ready(index="1",timeout=0)
            if operation=="many_string":return live._replace_many({"1":chart(9)},timeout=0)
            if operation=="many_bool":return live._replace_many({True:chart(9)},timeout=0)
            if operation=="many_mixed":return live._replace_many({0:chart(9),2:chart(11)},timeout=0)
            return live._replace_many({},timeout=0)
        with pytest.raises(_engine_VIError,match="VI_INDEX"):
            call()
        assert live._sequence==0 and live._commands.empty()
        assert not live._inflight and not live._template_pending
        assert live._templates==initial


def test_sparse_valid_integer_target_uses_one_retained_context():
    newest=chart(9)
    with _engine_Display(chart(0),chart(0)).serve() as live, ThreadPoolExecutor(max_workers=1) as pool:
        initial=live._templates[0]
        future=pool.submit(live._replace_many,{1:newest})
        cmd=command(live)
        assert [item["index"] for item in cmd["charts"]]==[1]
        ack(live,cmd);future.result(timeout=2)
        assert live._templates[1] is newest and live._templates[0] is initial
        assert list(live._templates)==[0,1]
