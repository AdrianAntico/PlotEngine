"""Execute the README manifest against the installed package."""
# Retained-engine regression: explicit implementation imports; no retired public exports.
# The replacement public contract is covered separately by test_plotengine_*.py.
from plotengine.experience import Display as _engine_Display
from plotengine.charts import Lines as _engine_Lines
from plotengine.advanced import Surface3D as _engine_Surface3D
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]


def test_webgl_library_follows_echarts(tmp_path):
    import polars as pl


    data = pl.DataFrame({"x": [0.0, 1.0, 0.0, 1.0], "y": [0.0, 0.0, 1.0, 1.0], "z": [0.0, 1.0, 1.0, 0.0]})
    chart = _engine_Surface3D(data=data, x="x", y="y", z="z", title="Grid")
    html = chart.to_html()
    assert html.find("registerPostInit") > html.find("zrender")
    dest = tmp_path / "surface.html"
    chart.export(dest, overwrite=True)
    saved = dest.read_text(encoding="utf-8")
    assert saved.find("registerPostInit") > saved.find("zrender")


def test_selection_keys_belong_to_the_chart_that_owns_the_rows():
    import polars as pl


    sales = pl.DataFrame({"month": ["Jan", "Feb"], "amount": [3.0, 5.0]})
    chart = _engine_Lines(data=sales, x="month", y="amount", keys="month")
    tokens = chart.selection_keys()
    assert len(tokens) == 2
    assert tokens[0].startswith("node:")
    assert _engine_Display(chart, columns=1).selection_keys() == []


def test_readme_examples_run_and_match_the_page():
    manifest = json.loads((ROOT / "inst" / "examples" / "readme" / "MANIFEST.json").read_text(encoding="utf-8"))
    readme = (ROOT / "README.md").read_text(encoding="utf-8")
    namespace = {}
    exec("import plotengine as vi\nimport polars as pl\n" + manifest["python_fixtures"], namespace)
    ran = 0
    for example in manifest["examples"]:
        if example["language"] != "python":
            continue
        assert example["code"].strip() in readme
        if example["artifact"]:
            assert (ROOT / example["artifact"]).is_file(), example["artifact"]
        exec(example["code"], dict(namespace))
        ran += 1
    assert ran >= 40
