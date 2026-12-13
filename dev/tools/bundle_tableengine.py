"""Package TableEngine's unmodified browser sources once for both hosts."""

from pathlib import Path
import hashlib
import json
import subprocess
import sys

root = Path(__file__).resolve().parents[2]
owner = Path(sys.argv[1]).resolve()
rev = subprocess.check_output(
    ["git", "-C", owner, "rev-parse", "HEAD"], text=True
).strip()


def source(name):
    data = subprocess.check_output(
        ["git", "-C", owner, "show", f"{rev}:inst/assets/{name}"]
    )
    other = subprocess.check_output(
        ["git", "-C", owner, "show", f"{rev}:python/tableengine/assets/{name}"]
    )
    assert data.replace(b"\r\n", b"\n") == other.replace(b"\r\n", b"\n"), name
    return data.decode().replace("\r\n", "\n")


license_text = source("ag-grid-community.LICENSE.txt")
credit = f"""TableEngine 2.0.0 (Apache-2.0), Copyright 2026 Adrian Antico
https://github.com/AdrianAntico/TableEngine/commit/{rev}
The grid runtime is wrapped for isolated, on-demand initialization.
AG Grid Community 36.3.0
{license_text}"""
# Do not install a second AG Grid or a TableEngine singleton on the host window.
bundle = (
    """/* """
    + credit
    + """ */
(function (root) {
  let grid;
  root.PlotEngineTable = function () {
    if (!grid) {
      const scope = Object.create(null);
      (function(module, exports, define) {
"""
    + source("ag-grid-community.min.js")
    + """
        scope.agGrid = module.exports;
      })({}, {}, undefined);
      (function(globalThis) {
"""
    + source("tableengine-grid.js")
    + """
      })(scope);
      grid = scope.TableEngineGrid;
    }
    return grid;
  };
})(window);
"""
)
assets = root / "python/src/plotengine/assets"
manifest = assets / "shared-assets.json"
spec = json.loads(manifest.read_text())
scripts = root / "inst/htmlwidgets"
(scripts / "lib/vi-live/vi-table.js").write_bytes(bundle.encode())
for f in (scripts / "lib/vi-live/vi-table.js", scripts / "plotengine.js"):
    raw = f.read_bytes()
    (assets / f.name).write_bytes(raw)
    digest = hashlib.sha256(raw).hexdigest()
    spec["files"][f.name] = dict(
        source=f.relative_to(root).as_posix(),
        sha256=digest,
        source_sha256=digest,
        source_normalization="none",
    )
manifest.write_bytes((json.dumps(spec, indent=2) + "\n").encode())
for file in (
    root / "THIRD_PARTY_NOTICES",
    root / "python/THIRD_PARTY_NOTICES",
    root / "inst/COPYRIGHTS",
):
    marker = "\nPlotEngine Data View components\n"
    text = file.read_bytes().decode().split(marker)[0]
    file.write_bytes((text + marker + credit.rstrip() + "\n").encode())
