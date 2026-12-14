"""Freeze the two optional publishing engines' output for public, offline builds."""

from pathlib import Path
import hashlib
import json
import re
import shutil

BASE = Path(__file__).resolve().parent
CACHE = BASE / "atlas-components"
SOURCES = (
    "atlas_recipes.py",
    "everyday.py",
    "fieldnotes.py",
    "showcase.py",
    "showcase_data.py",
    "power.py",
    "cards.py",
    "atlas_components.py",
)


def fingerprint(payload):
    h = hashlib.sha256()
    for name in SOURCES:
        h.update((BASE / name).read_text("utf8").encode())
    for key, d in payload.items():
        h.update(
            json.dumps([key, d["header"], d["rows"]], separators=(",", ":")).encode()
        )
    return h.hexdigest()


def install(dest, payload):
    if (CACHE / "source.sha256").read_text().strip() != fingerprint(payload):
        raise ValueError(
            "Chart inputs changed. Regenerate with python docs-site/atlas_components.py"
        )
    shutil.copytree(CACHE, dest / "recipes", dirs_exist_ok=True)
    for key, d in payload.items():
        if key != "corridors":
            d["count"] = len(d.pop("rows"))
            d.pop("header")
    return {f.stem: f.read_text("utf8") for f in CACHE.glob("*.fragment")}


def records(payload):
    for key, d in payload.items():
        if key != "corridors":
            yield key, d["header"], d["rows"]
            continue
        for airport in ("NYC", "JFK", "EWR", "LGA"):
            for floor in (100, 250, 500, 1000):
                vals = []
                for o, dest, _, _, n, a, m, b in d["rows"]:
                    if o != airport or min(int(n), int(m)) < floor:
                        continue
                    am, pm = 100 * int(a) / int(n), 100 * int(b) / int(m)
                    vals.append([dest, int(a), int(n), am, int(b), int(m), pm, pm - am])
                vals.sort(key=lambda x: -x[-1])
                yield (
                    f"corridors-{airport}-{floor}",
                    [
                        "To",
                        "Late AM",
                        "AM total",
                        "AM %",
                        "Late PM",
                        "PM total",
                        "PM %",
                        "Gap (pp)",
                    ],
                    vals,
                )


def grid(key, fields, rows, runtimes):
    import polars as pl
    import tableengine as te

    frame = pl.DataFrame(rows, schema=fields, orient="row", infer_schema_length=None)
    for name in fields:
        if frame.schema[name] != pl.String:
            continue
        col = frame[name]
        if all(re.fullmatch(r"-?(?:0|[1-9]\d*)(?:\.\d+)?", x) for x in col):
            frame = frame.with_columns(
                pl.col(name).cast(
                    pl.Float64 if any("." in x for x in col) else pl.Int64
                )
            )
    units = {
        "anomaly_c": "Anomaly (°C)", "tmin_c": "Minimum (°C)", "tmax_c": "Maximum (°C)",
        "yield_percent": "Yield (%)", "kt": "Energy (kt)", "swpc": "Sunspot number",
        "wind_kt": "Wind (kt)", "depth": "Depth (km)", "mag": "Magnitude", "magType": "Magnitude type",
        "life_expectancy": "Life expectancy (years)", "generation_twh": "Generation (TWh)",
        "gdp_per_capita": "GDP per person (PPP)", "radius_earth": "Radius (Earth radii)",
        "distance_parsec": "Distance (pc)", "period_days": "Period (days)",
        "monthly_average": "Monthly mean (ppm)", "deseasonalized": "Seasonally adjusted (ppm)",
        "utc": "Time (UTC)", "iso_time": "Time (UTC)", "dest": "Destination",
        "iso3": "ISO3", "id": "ID", "lat": "Latitude", "lon": "Longitude",
        "am": "AM", "pm": "PM", "late_am": "Late AM", "late_pm": "Late PM",
    }
    headings = {k: units.get(k, k.replace("_", " ").capitalize()) if k.islower() or k in units else k for k in fields}
    digits = {headings[k]: (2 if key.startswith("corridors-") or k in {"anomaly_c", "yield_percent"}
                            else min(6, max(len(str(x).partition(".")[2]) for x in frame[k])))
              for k in fields if frame.schema[k] == pl.Float64}
    frame = frame.rename(headings)
    fields = frame.columns
    alignment = {k: 'right' if t.is_numeric() else 'left' for k, t in frame.schema.items()}
    fmt = {
        "HeaderStyleParams": te.HeaderStyleParams(fields, align=alignment, fontWeight=700),
        "ColumnStyleParams": te.ColumnStyleParams(
            fields,
            align=alignment,
            minWidth=134,
            maxWidth=1000,
            **({"digits": digits} if digits else {}),
        )
    }
    chart = te.Table(
        frame,
        density="compact",
        **fmt,
        InteractionParams=te.InteractionParams(visibleRows=10),
        ChromeParams=te.ChromeParams(
            background="#0a1830",
            surface="#0d1d39",
            foreground="#f5f8ff",
            border="#284468",
        ),
    )
    html = te.Render(chart)
    # Share the two unmodified runtime scripts across every exported grid.
    for i, script in enumerate(re.findall(r"<script>(.*?)</script>", html, re.S)[:2]):
        filename = ("ag-grid-community.min.js", "tableengine.js")[i]
        if runtimes.setdefault(filename, script) != script:
            raise ValueError(filename)
        html = html.replace(
            "<script>" + script + "</script>", f'<script src="{filename}"></script>', 1
        )
    (CACHE / (key + ".html")).write_text(html, "utf8", newline="\n")


def generate():
    from yield_lab import datasets
    from atlas_recipes import generate as scripts
    from playwright.sync_api import sync_playwright
    import tempfile
    import textengine as tx

    payload = datasets()
    scripts(CACHE)
    import everyday
    everyday.generate(CACHE)
    runtimes = {}
    with tempfile.TemporaryDirectory() as folder, sync_playwright() as pw:
        b = pw.chromium.launch()
        page = b.new_page(offline=True)
        temp = Path(folder) / "code.html"
        temp.write_text(
            "<!doctype html><meta charset=utf-8>"
            + str(tx.Assets(AssetParams=tx.AssetParams(fonts="none")))
            + "<main></main>",
            "utf8",
        )
        page.goto(temp.as_uri())
        for key, fields, rows in records(payload):
            grid(key, fields, rows, runtimes)
            hosts = [("R", "r"), ("py", "python")]
            if key in everyday.CASES:
                hosts.extend([("native.R", "r"), ("native.py", "python")])
            for ext, lang in hosts:
                name = key + ("-" if ext.startswith("native.") else ".") + ext
                code = (CACHE / name).read_text("utf8")
                document = tx.Text(
                    tx.Code(code, language=lang, id="source"), id="recipe"
                )
                html = str(tx.Render(document, assets=False))
                page.evaluate(
                    """html=>{
                  const host=document.querySelector('main');
                  host.innerHTML=html;
                  const spec=TextEngineRuntime.parseJSON(host.querySelector('[data-te-value]').textContent);
                  TextEngineRuntime.mount(host.querySelector('[data-te-mount]'),spec)
                }""",
                    html,
                )
                block = page.locator("pre code")
                assert block.text_content() == code, name
                (CACHE / (name + ".fragment")).write_text(
                    block.evaluate("el=>el.outerHTML"), "utf8", newline="\n"
                )
                page.reload()
        b.close()
    for name, source in runtimes.items():
        (CACHE / name).write_text(source, "utf8", newline="\n")
    (CACHE / "source.sha256").write_text(fingerprint(payload) + "\n")


if __name__ == "__main__":
    generate()
