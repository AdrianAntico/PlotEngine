# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.charts import Lines as _engine_Lines
from plotengine.discovery import capabilities as _engine_capabilities
from plotengine.core import open_chart as _engine_open_chart
import tempfile
from pathlib import Path
import polars as pl


def test_editable_discovery_calls_existing_runtime_lifecycle():
    row=next(r for r in _engine_capabilities("save chart as editable file and reopen") if r["id"]=="workflow.editable_archive")
    assert {r["python_qualified"] for r in row["python_bindings"]}=={"Save","Open"}
    chart=_engine_Lines(pl.DataFrame({"x":[1.,2.],"y":[-0.,1.2345678901234567]}),"x","y")
    with tempfile.TemporaryDirectory() as d:
        path=chart.save(Path(d)/"editable.vi")
        restored=_engine_open_chart(path)
        assert restored.option==chart.option
        assert restored._customize(title="Restored").option["title"]["text"]=="Restored"
        assert restored.option==chart.option


def test_current_agent_guidance_uses_only_real_public_operations(tmp_path):
    import inspect
    import plotengine as pe
    from plotengine.discovery import discover
    guide=discover()[0]
    assert 'Update(' in guide['workflow'] and 'Save(' in guide['workflow']
    assert '._customize' not in str(guide) and '._evolve' not in str(guide)
    assert 'live.update(' not in str(guide) and 'open_chart(' not in str(guide)
    cards=discover('compare supplied effect intervals',compact=False)
    route=next(r for card in cards for r in card['public_api'] if r['callable']=='Forest')
    assert route['signature']==str(inspect.signature(pe.Forest))
    d=pl.DataFrame({'term':['A'],'estimate':[1.0000000000000002],'lower':[-0.],'upper':[2.]})
    chart=getattr(pe,route['callable'])(d,label='term',estimate='estimate',lower='lower',upper='upper')
    changed=pe.Update(chart,TitleParams=pe.TitleParams(text='Supplied bounds'))
    pe.Save(changed,tmp_path/'discovered.json')
    assert pe.PlotOption(pe.Open(tmp_path/'discovered.json'))==pe.PlotOption(changed)
    for card in cards:
        for r in card['public_api']:assert r['callable'] in pe.__all__
