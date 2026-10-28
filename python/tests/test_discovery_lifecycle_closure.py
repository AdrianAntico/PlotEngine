import tempfile
from pathlib import Path
import polars as pl
import visualization_intelligence as vi

def test_editable_discovery_calls_existing_runtime_lifecycle():
    row=next(r for r in vi.capabilities("save chart as editable file and reopen") if r["id"]=="workflow.editable_archive")
    assert {r["python_qualified"] for r in row["python_bindings"]}=={"Chart.save","open_chart"}
    chart=vi.Lines(pl.DataFrame({"x":[1.,2.],"y":[-0.,1.2345678901234567]}),"x","y")
    with tempfile.TemporaryDirectory() as d:
        path=chart.save(Path(d)/"editable.vi")
        restored=vi.open_chart(path)
        assert restored.option==chart.option
        assert restored.customize(title="Restored").option["title"]["text"]=="Restored"
        assert restored.option==chart.option
