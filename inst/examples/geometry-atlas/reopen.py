"""Fresh process: reopen the Studio forest and apply Aurora."""
from pathlib import Path
import math
import sys
import visualization_intelligence as vi

src = Path(sys.argv[1])
out = Path(sys.argv[2])
out.mkdir(parents=True, exist_ok=True)
chart = vi.open_chart(src / "forest-sparse-studio.vi")
before = next(item for item in chart.option["series"] if item.get("id") == "vi:interval")["data"]
edited = chart.customize(theme="aurora")
after = next(item for item in edited.option["series"] if item.get("id") == "vi:interval")["data"]
assert after == before
assert math.copysign(1.0, after[1][0]) == -1.0
assert edited.option["series"][0]["itemStyle"]["color"].lower() == "#57f2cf"
assert "#57f2cf" in str(next(item for item in edited.option["series"] if item.get("id") == "vi:interval")["renderItem"]).lower()
reference = next(item for item in edited.option["series"] if item.get("id") == "vi:reference")
assert reference["markLine"]["data"] == [{"xAxis": 0}]
path = out / "forest-reopened.vi"
edited.save(path)
again = vi.open_chart(path)
assert next(item for item in again.option["series"] if item.get("id") == "vi:interval")["data"] == before
again.export(out / "forest-reopened.html")
minimal = vi.open_chart(src / "forest-minimal.vi")
before_minimal = next(item for item in minimal.option["series"] if item.get("id") == "vi:interval")["data"]
recolored = minimal.customize(theme="ink")
after_minimal = next(item for item in recolored.option["series"] if item.get("id") == "vi:interval")["data"]
assert after_minimal == before_minimal
assert recolored.option["title"]["subtext"] == "supplied interval; level unspecified"
assert all(item.get("id") != "vi:reference" for item in recolored.option["series"])
assert recolored.option["series"][0]["itemStyle"]["color"].lower() == vi.designs().get("ink")["colors"][0].lower()
recolored.save(out / "forest-minimal-reopened.vi")
vi.open_chart(out / "forest-minimal-reopened.vi").export(out / "forest-minimal-reopened.html")
print("reopened python forest on aurora")
