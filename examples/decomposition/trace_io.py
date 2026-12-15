"""Count file opens and time spent in io.open (includes overlapped worker time)."""
from collections import defaultdict
import io
import json
from pathlib import Path
import runpy
import sys
from time import perf_counter
from unittest.mock import patch

target = Path(sys.argv[1]).resolve()
original = io.open
samples = []


def timed(path, *args, **kwargs):
    start = perf_counter()
    try:
        return original(path, *args, **kwargs)
    finally:
        samples.append((str(path), (perf_counter()-start)*1000))


with patch.object(io, "open", timed):
    runpy.run_path(str(Path(__file__).with_name("build.py")),run_name="__main__")

groups = defaultdict(list)
for path, ms in samples:
    item = Path(path)
    key = ("temporary panel" if item.name == "panel.json" else
           "notices" if "licenses" in item.parts else
           "runtime" if item.suffix == ".js" else
           "metadata" if item.name == "RECORD" else "other")
    groups[key].append(ms)
groups.setdefault("temporary panel", [])
summary = {k: [len(v), round(sum(v),1)] for k,v in groups.items()}
print(summary)
if hasattr(sys.modules["tableengine"], "OpenBytes") and groups["temporary panel"]:
    raise AssertionError("Unexpected panel file round trip")
target.with_suffix(".opens.json").write_text(json.dumps(dict(summary=summary,opens_ms_by_group=groups),indent=2))
