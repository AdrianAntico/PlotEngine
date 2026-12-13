"""Package TableEngine's unmodified browser sources once for both hosts."""

from pathlib import Path
from importlib.metadata import version
import hashlib
import json
import subprocess
import sys
import re
from datetime import date

import polars as pl
import tableengine as te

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


def compile_tables():
    # Capture the actual TableEngine spec, chrome, toolbar and field contracts.
    # The browser only has to project new chart rows onto the compiled columns.
    names = json.loads((root / "inst/designs/theme-catalog.json").read_bytes())
    samples = dict(
        Label=["Sales", "Plan"],
        Day=[date(2026, 1, 1), date(2026, 1, 2)],
        Count=[1234, 2],
    )
    decimals = {f"Fixed{i}": i for i in range(1, 7)}
    for key in decimals:
        samples[key] = [1234.5, 40.0]
    frame = pl.DataFrame(samples)
    numbers = ["Count", *decimals]
    result = {"themes": {}}
    for name in names:
        chart = te.Table(
            frame,
            theme=name,
            ColumnStyleParams=te.ColumnStyleParams(
                numbers, align="right", digits=decimals, grouping=True, maxWidth=1200
            ),
            HeaderStyleParams=te.HeaderStyleParams(
                numbers, align="right", fontWeight=700
            ),
            InteractionParams=te.InteractionParams(
                filtering=False, pinning=False, columnVisibility=False, wrapping=False
            ),
        )
        html = te.Render(chart)
        record = json.loads(
            re.search(r'id="te-grid-payload">(.*?)</script>', html, re.S)[1]
        )
        assert record["theme"] == name and record["text"]["Fixed2"] == [
            "1,234.50",
            "40.00",
        ]
        tokens = dict(
            re.findall(
                r"--te-([\w-]+):\s*([^;]+);", re.search(r":root\s*\{([^}]+)", html)[1]
            )
        )

        # Some published themes have dark chrome without a dark flag.
        # Resolve the browser scheme from the actual TableEngine color pair.
        def brightness(token):
            r, g, b = bytes.fromhex(tokens[token].lstrip("#"))
            return 0.2126 * r + 0.7152 * g + 0.0722 * b

        dark = brightness("surface") < brightness("foreground")
        result["themes"][name] = dict(tokens=tokens, dark=dark)
        if "spec" not in result:
            result["toolbar"] = re.search(
                r'<div class="te-toolbar">.*?</div>', html, re.S
            )[0]
            assert "te-copy" in result["toolbar"] and "te-export" in result["toolbar"]
            result["fields"] = {c["id"]: c for c in record.pop("columns")}
            for field in ["Count", *decimals]:
                sample = record["text"][field][0]
                result["fields"][field]["digits"] = len(sample.partition(".")[2])
                result["fields"][field]["grouping"] = "," in sample
            for key in ("text", "sort", "ids", "theme", "dark", "count", "fullCount"):
                record.pop(key)
            result["spec"] = record
    return json.dumps(result, separators=(",", ":"))


css = source("tableengine-grid.css")
runtime = source("tableengine-grid.js")
if (
    not all(
        x in css
        for x in (
            "scrollbar-color: var(--te-muted)",
            ".ag-body-vertical-scroll-viewport",
            ".te-hscroll-on",
        )
    )
    or "te-hscroll-on" not in runtime
):
    raise SystemExit("TableEngine checkout lacks themed overflow scrollbars")
provenance = json.loads(
    subprocess.check_output(
        ["git", "-C", owner, "show", f"{rev}:inst/assets/PROVENANCE.json"]
    )
)
assert provenance["product"] == "ag-grid-community" and not provenance["enterprise"]
assert (
    hashlib.sha256(source("ag-grid-community.min.js").encode()).hexdigest()
    == provenance["sha256"]
)
# The installed compiler must be from the same checkout as the runtime.
for file in (owner / "python/tableengine").glob("*.py"):
    installed = Path(te.__file__).parent / file.name
    assert installed.read_text("utf8") == subprocess.check_output(
        ["git", "-C", owner, "show", f"{rev}:python/tableengine/{file.name}"]
    ).decode().replace("\r\n", "\n"), file

license_text = source("ag-grid-community.LICENSE.txt")
credit = f"""TableEngine {version("tableengine")} (Apache-2.0), Copyright 2026 Adrian Antico
https://github.com/AdrianAntico/TableEngine/commit/{rev}
The grid runtime is wrapped for isolated, on-demand initialization.
AG Grid Community {provenance["version"]}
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
      const scope = {
        requestAnimationFrame: root.requestAnimationFrame.bind(root),
        setTimeout: root.setTimeout.bind(root),
        ResizeObserver: root.ResizeObserver, MutationObserver: root.MutationObserver
      };
      (function(module, exports, define) {
"""
    + source("ag-grid-community.min.js")
    + """
        scope.agGrid = module.exports;
      })({}, {}, undefined);
      (function(globalThis) {
"""
    + runtime
    + """
      })(scope);
      grid = scope.TableEngineGrid;
      grid.blueprint = """
    + compile_tables()
    + """;
      const css = document.createElement("style");
      css.textContent = """
    + json.dumps(css)
    + """;
      document.head.appendChild(css);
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
