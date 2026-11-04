# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.core import JS as _engine_JS
from plotengine._data import VIError as _engine_VIError
from plotengine.core import configure as _engine_configure
import math
import pytest

from test_live_ordering import chart,command,ack


def test_post_admission_option_and_settings_mutation_cannot_rewrite_command():
    option={'title':{'text':'admitted'}};settings={'notMerge':False}
    with chart(9).serve() as live:
        with pytest.raises(TimeoutError):live._patch_native(option,settings=settings,timeout=0)
        option['title']['text']='mutated';option['series']=[];settings['notMerge']=True
        cmd=command(live)
        assert cmd['option']=={'title':{'text':'admitted'}}
        assert cmd['settings']=={'notMerge':False}
        ack(live,cmd)
        assert live._templates[0] is not None
        assert live.receipt(cmd['sequence'])['late'] is True


def test_queued_scientific_values_and_callback_paths_stay_owned():
    with _engine_configure(trust=True):callback=_engine_JS('function(){return "owned";}')
    option={'series':[{'type':'scatter','data':[[0,-0.0],[1,1+2**-52]]}],'tooltip':{'formatter':callback}}
    with chart(9).serve() as live:
        with pytest.raises(TimeoutError):live._patch_native(option,timeout=0)
        option['series'][0]['data'][0][1]=99
        option['tooltip']['formatter']='replaced after admission'
        cmd=command(live)
        values=cmd['option']['series'][0]['data']
        assert math.copysign(1,values[0][1])<0 and values[1][1]==1+2**-52
        assert cmd['option']['tooltip']['formatter']==dict(javascript='function(){return "owned";}',trust='host')
        assert ['option','tooltip','formatter'] in cmd['evals']


@pytest.mark.parametrize('bad', [float('nan'),object()])
@pytest.mark.parametrize('field',['title','series'])
def test_serialization_refusal_has_no_pending_or_admitted_command(bad,field):
    with chart(9).serve() as live:
        with pytest.raises((TypeError,ValueError)):
            live._patch_native({field:{'text':bad}},timeout=0)
        assert live._sequence==0
        assert live._commands.empty() and not live._inflight and not live._waiters and not live._template_pending
        with pytest.raises(TimeoutError):live._patch_native({'title':{'text':'valid recovery'}},timeout=0)
        cmd=command(live);ack(live,cmd)
        assert cmd['sequence']==1 and live._templates[0] is not None


def test_unsafe_integer_refusal_does_not_consume_admission():
    with chart(9).serve() as live:
        with pytest.raises(_engine_VIError,match='VI_INTEGER'):live._patch_native({'series':[{'data':[2**60]}]},timeout=0)
        assert live._sequence==0 and live._commands.empty() and not live._template_pending
