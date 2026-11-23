"""Save bytes follow the chart, not the clock."""
import time
from pathlib import Path

import polars as pl

from plotengine import Bars, Open


def test_save_bytes_stay_identical_across_a_clock_change(tmp_path):
    frame = pl.DataFrame({"site": ["head", "mouth"], "tonnes": [-0.0, 1.5]})
    chart = Bars(frame, "site", "tonnes")
    first = Path(tmp_path / "first.vi")
    second = Path(tmp_path / "second.vi")
    chart.save(first)
    time.sleep(3)
    chart.save(second)
    assert first.read_bytes() == second.read_bytes()
    opened = Open(first)
    assert opened.option["series"][0]["type"] == chart.option["series"][0]["type"]
