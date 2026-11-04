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
    assert {r["python_qualified"] for r in row["python_bindings"]}=={"Chart.save","open_chart"}
    chart=_engine_Lines(pl.DataFrame({"x":[1.,2.],"y":[-0.,1.2345678901234567]}),"x","y")
    with tempfile.TemporaryDirectory() as d:
        path=chart.save(Path(d)/"editable.vi")
        restored=_engine_open_chart(path)
        assert restored.option==chart.option
        assert restored._customize(title="Restored").option["title"]["text"]=="Restored"
        assert restored.option==chart.option
