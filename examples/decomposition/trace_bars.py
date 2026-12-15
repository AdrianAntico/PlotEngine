"""Measure selector construction independently of publication and browser work."""
import json
from pathlib import Path
import sys
from time import perf_counter
from unittest.mock import patch

import polars as pl
import plotengine as pe
from plotengine import _api_runtime as compiler
from plotengine.design import DesignRegistry

source = Path(sys.argv[1]).read_text(encoding="utf8")
boards = json.loads(source.split('id="data" type="application/json">')[1].split("<")[0])["boards"]
frames = []
for board in boards:
    for chart in board[1]["charts"]:
        dataset, = chart["value"]["option"]["dataset"]
        frames.append((pl.DataFrame(dataset["source"]), *dataset["dimensions"]))
assert len(frames) == 90


def build():
    return [
        pe.Bars(frame, x, y, animation=False, LabelParams=pe.LabelParams(show=False),
                TitleParams=pe.TitleParams(show=False), ToolboxParams=pe.ToolboxParams(show=False),
                DataZoomParams=pe.DataZoomParams(SliderZoomParams=pe.SliderZoomParams(show=False)))
        for frame, x, y in frames
    ]


def records(charts):
    return [pe.Mount(chart)["json"] for chart in charts]


# Diagnostics only. Never hand a borrowed registry record to application code.
inspect = DesignRegistry.inspect
def borrowed(registry, name=None):
    return inspect(registry) if name is None else registry._records[name]


reference = records(build())
times = {"ordinary": [], "borrow_design": []}
for mode in list(times) * 3:
    with patch.object(DesignRegistry, "inspect", inspect if mode == "ordinary" else borrowed):
        start = perf_counter()
        result = build()
        times[mode].append(round((perf_counter()-start)*1000, 1))
        assert records(result) == reference

# Keep counting separate from timing. Older wheels have no template cache.
if hasattr(compiler, "_bar_local"):
    compiler._bar_local.layouts = {}
    with patch.object(compiler, "_bar_from_layout", wraps=compiler._bar_from_layout) as reuse:
        assert records(build()) == reference
        times.update(compiled=len(frames)-reuse.call_count, reused=reuse.call_count)
        assert reuse.call_count == 66
print(json.dumps(times))
