"""Run every displayed program against installed packages in fresh output directories."""

import json
import math
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

from atlas_components import CACHE
from atlas_recipes import plots


def compare(actual, expected, path):
    if isinstance(expected, list):
        assert isinstance(actual, list) and len(actual) == len(expected), path
        for i, item in enumerate(expected):
            compare(actual[i], item, f"{path}[{i}]")
    elif isinstance(expected, dict):
        for k, v in expected.items():
            if v is not None:
                compare(actual[k], v, f"{path}.{k}")
    elif isinstance(expected, (float, int)):
        assert math.isclose(actual, expected, rel_tol=1e-10, abs_tol=1e-10), (
            path,
            actual,
            expected,
        )
    else:
        assert actual == expected, (path, actual, expected)


def verify(rscript):
    with tempfile.TemporaryDirectory() as temp:
        base = Path(temp)
        source = {}
        for name, plot in plots():
            source[name] = plot.to_spec()["native"]
            if name == "card-surface3d":
                assert plot.to_spec()["family"] == "Surface3D"
                series = source[name]["series"][0]
                series["type"] = "surface"
                series["dataShape"] = [12, 16]
                series["data"] = [list(row) for row in plot.data().rows()]
                assert len(series["data"]) == 192
            for ext in ("R", "py", "json"):
                shutil.copyfile(CACHE / (name + "." + ext), base / (name + "." + ext))
        assert len(source) == 42
        assert (
            len(list(CACHE.glob("*.R"))) == len(list(CACHE.glob("*.py"))) == len(source)
        )
        driver = base / "verify.rscript"
        driver.write_text(
            """for(f in list.files(pattern="[.]R$")){
            source(f,encoding="UTF-8")
            jsonlite::write_json(PlotEngine::PlotOption(chart), paste0(f,".out"),
              auto_unbox=TRUE, digits=NA, null="null", force=TRUE)
        }""",
            "utf8",
        )
        subprocess.run([rscript, str(driver)], cwd=base, check=True)
        subprocess.run(
            [
                sys.executable,
                "-c",
                """from pathlib import Path
import json,runpy
for f in Path(".").glob("*.py"):
    chart=runpy.run_path(str(f))["chart"]
    Path(f.name+".out").write_text(json.dumps(chart.option, default=lambda callback: callback.javascript))
""",
            ],
            cwd=base,
            check=True,
        )
        for name, native in source.items():
            for ext, host in [("R", "r"), ("py", "python")]:
                assert (base / (name + "-" + host) / "index.html").is_file()
                result = json.loads(
                    (base / (name + "." + ext + ".out")).read_text("utf8")
                )
                if name == "card-surface3d":
                    native["series"][0]["id"] = "supplied-surface" if host == "r" else "vi:geometry"
                for key in ("series", "graphic"):
                    if key in native:
                        compare(result[key], native[key], name + "." + ext + "." + key)
        print(f"{len(source)} chart configurations × two installed hosts verified")


if __name__ == "__main__":
    verify(sys.argv[1] if len(sys.argv) > 1 else "Rscript")
