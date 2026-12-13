"""The field-note example must work with the installed public package."""

from pathlib import Path
import runpy

import plotengine as pe


def test_offline_titles_and_monthly_changes(tmp_path):
    recipe = runpy.run_path(
        str(Path(__file__).resolve().parents[2] / "docs-site/counter.py")
    )
    chart = recipe["comparison"](recipe["sales"])
    saved = tmp_path / "shop.json"
    pe.Save(chart, saved)
    reopened = pe.Open(saved)
    target = tmp_path / "shop"
    pe.Export(reopened, target)
    html = (target / "index.html").read_text("utf8")
    titles = reopened.option["title"]
    assert 'aria-label="' + " · ".join(t["text"] for t in titles) + '"' in html
    assert titles[1]["text"] == "636 → 701"
    current, prior, bars = reopened.option["series"]
    assert sum(prior["data"]) == 636 and sum(current["data"]) == 701
    diffs = [a - b for a, b in zip(current["data"], prior["data"])]
    assert diffs == [6, -9, -6, -8, 2, 16, 28, 28, 16, -4, -16, 12]
    assert [bar["value"] for bar in bars["data"]] == diffs
    assert sum(diffs) == 65
