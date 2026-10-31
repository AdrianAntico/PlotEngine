"""Fresh process. Authored camera and supplied coordinates survive reopen."""
import sys
from pathlib import Path
import polars as pl
import visualization_intelligence as vi

src = Path(sys.argv[1])
out = Path(sys.argv[2])
out.mkdir(parents=True, exist_ok=True)

surface = vi.open_chart(src / "surface-minimal.vi", trust_javascript=True)
before = surface.option["series"][0]["data"]
before_distance = surface.option["grid3D"]["viewControl"]["distance"]
before_alpha = surface.option["grid3D"]["viewControl"]["alpha"]
assert before_distance == 180
assert before_alpha == 24
night = surface.customize(theme="nocturne")
assert night.option["series"][0]["data"] == before
assert night.option["grid3D"]["viewControl"]["distance"] == before_distance
assert night.option["grid3D"]["viewControl"]["alpha"] == before_alpha
assert night.option["grid3D"]["environment"] != surface.option["grid3D"]["environment"]
night.save(out / "surface-reopened.vi")
again = vi.open_chart(out / "surface-reopened.vi", trust_javascript=True)
assert again.option["series"][0]["data"] == before
assert again.option["grid3D"]["viewControl"]["distance"] == 180
(out / "surface-reopened.html").write_text(again.to_html(), encoding="utf-8")

points = vi.open_chart(src / "points-minimal.vi", trust_javascript=True)
point_data = points.option["series"][0]["data"]
edited = surface.customize(title="Edited surface")
assert points.option["series"][0]["data"] == point_data
assert edited.option["series"][0]["data"] == before
bars = vi.Bars(pl.DataFrame({"region": ["N", "S"], "orders": [1.0, 2.0]}), "region", "orders")
bar_source = bars.option["dataset"]
assert surface.customize(theme="ink").option["series"][0]["data"] == before
assert bars.option["dataset"] == bar_source

custom = vi.open_chart(src / "surface-custom.vi", trust_javascript=True)
assert custom.option["grid3D"]["viewControl"]["distance"] == 260
assert custom.option["grid3D"]["viewControl"]["alpha"] == 32
assert custom.option["series"][0]["data"] == before
print("reopen-py ok")
