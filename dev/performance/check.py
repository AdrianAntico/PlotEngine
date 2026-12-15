"""Score the installed, offline, two-host extension of PRF. No partial passes."""
import argparse
from hashlib import sha256
from importlib.metadata import version
import json
from math import ceil, isfinite
from pathlib import Path
import platform
from statistics import median
import subprocess
import sys


def require(condition, message):
    if not condition:
        raise ValueError(message)


def p95(values):
    return sorted(values)[ceil(.95 * len(values)) - 1]


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("root", type=Path)
    parser.add_argument("--baseline", type=Path)
    args = parser.parse_args()
    root = args.root
    if (root / "result.json").exists():
        raise FileExistsError("Preserve the existing result. Use a fresh directory.")
    here = Path(__file__).parent
    packages = ["PlotEngine", "TableEngine", "TextEngine", "DiagramEngine"]
    versions = subprocess.check_output([
        "Rscript", "-e", 'cat(as.character(getRversion()),sapply(c("PlotEngine","TableEngine","TextEngine","DiagramEngine","data.table"),function(x) as.character(packageVersion(x))))'
    ], text=True).split()
    require(len(versions) == 6, "Incomplete R install")
    profile = dict(cpu=platform.processor(), system=platform.platform(), python=sys.version,
                   R=versions[0], source={f: sha256((here / f).read_text().encode()).hexdigest()
                   for f in ("publish.R", "publish.py", "browser.py", "template.html", "lines.py", "line.R", "run.py")})
    if args.baseline:
        require(args.baseline.resolve().parent != root.resolve(), "Use an independent reference")
    previous = json.loads(args.baseline.read_text()) if args.baseline else None
    metrics, limits, failures = {}, {}, []
    mib = 1024**2

    for host in ("py", "r"):
        for kind, sizes in (("volume", (10000, 100000, 1000000)), ("charts", (100, 500, 1000))):
            for index, size in enumerate(sizes):
                case = f"{kind}{size}"
                directory = root / case / host
                n = size if kind == "volume" else 10000

                def read(mode, trial):
                    path = directory / f"{mode}-{trial}.json"
                    obj = json.loads(path.read_text())
                    if mode != "publisher":
                        require(obj["trial"] == trial and obj["mode"] == mode and obj["n"] == n
                                and obj["errors"] == [], str(path))
                        require(obj["browser"] == profile.setdefault("browser", obj["browser"]), str(path))
                        require(len(obj["filters"]) == (103 if mode == "long" else 3), str(path))
                    return obj

                def budget(name, value, limit, relative=True):
                    key = f"{host}/{case}/{name}"
                    require(isfinite(value) and value >= 0, key)
                    if previous and relative:
                        limit = min(limit, previous["metrics"][key] * 1.15)
                    metrics[key] = round(value, 3)
                    limits[key] = round(limit, 3)
                    if value > limit:
                        failures.append(key)

                publishers = [read("publisher", i) for i in range(3)]
                stages = [p["stages"] for p in publishers]
                for t in stages:
                    require(all(t[k] >= 0 for k in ("data", "plot", "table", "text", "diagram", "compose", "export")), case)
                pub = [sum(t.values()) for t in stages]
                mode = "volume" if kind == "volume" else "cache"
                readers = [read(mode, i) for i in range(3)]
                budget("open_ms", median(t["open"] for t in readers),
                       (4000, 6000, 13000)[index] if mode == "volume" else 4000)
                budget("filter_p95_ms", p95([x for t in readers for x in t["filters"]]),
                       (450, 650, 1600)[index] if mode == "volume" else 450)
                elapsed = [p + t["launch"] + t["open"] + sum(t["filters"]) + t.get("traversal", 0)
                           for p, t in zip(pub, readers)]
                if mode == "volume":
                    line = json.loads((root / f"line{n}" / f"{host}.json").read_text())
                    require(line["n"] == n and line["host"] == host and len(line["open"]) == 3
                            and line["browser"] == profile["browser"] and line["publish"] > 0, case)
                    budget("line_open_ms", median(line["open"]), (1400, 2800, 14000)[index])
                    budget("publish_ms", median(pub), (4000, 6000, 19000)[index])
                    budget("task_ms", median(elapsed), (10000, 15000, 38000)[index])
                    budget("retained_bytes", max(max(t["heap"]) for t in readers), 80*mib + n*400)
                    if index == 0:
                        require(all(t["csv"] == 2500 for t in readers), "Wrong export")
                        long = read("long", 0)
                        require(len(long["appearance"]) == 100 and len(long["heap"]) == 11, "Short stress run")
                        budget("appearance_p95_ms", p95(long["appearance"]), 550)
                        budget("stress_filter_p95_ms", p95(long["filters"][3:]), 450)
                        budget("growth_bytes", max(long["heap"][2:]) - long["heap"][2], 8*mib, False)
                    continue
                budget("mount_ms", median(t["charts"] for t in stages), 2000 + 23*size)
                budget("publish_ms", median(pub), 5000 + 23*size)
                budget("task_ms", median(elapsed), 11000 + 45*size)
                direct = [read("direct", i) for i in range(3)]
                visits = 3 * size // 10 - 2
                for t in readers + direct:
                    batches = t["batches"]
                    require(len(batches) == visits and len(t["heap"]) == 4, case)
                    require(batches[-1]["builds"] == (size if t["mode"] == "cache" else visits*10), case)
                    require(all(b["bytes"] <= 16*mib and b["parked"] <= 20 for b in batches), case)
                budget("growth_bytes", max(max(t["heap"][1:]) - t["heap"][1] for t in readers), 12*mib, False)
                budget("traversal_ms", median(t["traversal"] for t in readers),
                       min(70*visits, 1.15*median(t["traversal"] for t in direct)))
                budget("batch_p95_ms", p95([b["ms"] for t in readers for b in t["batches"]]), 125)
    if previous:
        require(previous["passed"] and profile == previous["profile"], "Unqualified or unmatched reference")
    result = dict(dimension="PRF", profile=profile, R=dict(zip(packages+["data.table"], versions[1:])),
                  python={name: version(name) for name in ("plotengine", "tableengine", "textengine-py", "diagramengine", "polars")},
                  comparison=bool(previous), metrics=metrics, limits=limits,
                  failures=failures, passed=not failures)
    (root / "result.json").write_text(json.dumps(result, indent=2))
    print(len(metrics), "budgets checked", failures)
    if failures:
        sys.exit(1)


if __name__ == "__main__":
    main()
