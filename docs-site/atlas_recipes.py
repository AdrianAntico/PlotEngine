"""Generate executable R and Python authoring calls from the same prepared marks."""

import json
from pathlib import Path
import inspect
import plotengine as pe


def plots():
    from fieldnotes import VIEWS, annotated, corridors
    from cards import CARDS
    from power import power
    from showcase_data import epicenters

    for airport in ("NYC", "JFK", "EWR", "LGA"):
        for minimum in (100, 250, 500, 1000):
            yield (
                f"corridors-{airport}-{minimum}",
                annotated(corridors, airport, minimum),
            )
    for fn in VIEWS:
        if fn != corridors:
            yield fn.__name__, annotated(fn)
    yield "power", power()
    yield "epicenters", epicenters()
    for name, fn, *_ in CARDS:
        yield "card-" + name.lower(), fn()


def author(key, plot, r):
    spec = plot.to_spec()
    opts = spec["native"]
    host = "" if r else "pe."
    path = key + ".json"

    def emit(cls, items, level=0):
        fields = inspect.signature(getattr(pe, cls)).parameters
        params = []
        for k, v in items.items() if level == 0 else sorted(items.items()):
            name = k[0].upper() + k[1:] + "Params"
            if name in fields and (
                isinstance(v, dict)
                or isinstance(v, list)
                and v
                and isinstance(v[0], dict)
                and k != "data"
            ):
                if isinstance(v, list):
                    val = (
                        host
                        + "ComponentsParams("
                        + ", ".join(emit(name, x, level + 1) for x in v)
                        + ")"
                    )
                else:
                    val = emit(name, v, level + 1)
                k = name
            elif isinstance(v, Raw):
                val = str(v)
            elif isinstance(v, list) and r:
                val = (
                    "list("
                    + ", ".join(json.dumps(x, ensure_ascii=False) for x in v)
                    + ")"
                )
            elif r:
                val = (
                    "NULL"
                    if v is None
                    else str(v).upper()
                    if isinstance(v, bool)
                    else json.dumps(v, ensure_ascii=True)
                )
            else:
                val = repr(v)
            params.append(k + "=" + val)
        indent = "    " * (level + 1)
        glue = ",\n" + indent if level == 0 or sum(map(len, params)) > 85 else ", "
        return (
            host
            + cls
            + "("
            + ("\n" + indent if "\n" in glue else "")
            + glue.join(params)
            + ")"
        )

    class Raw(str):
        pass

    inputs = {}
    args = dict(width=plot.width, height=plot.height, theme=spec["design"])
    for k, v in sorted(opts.items()):
        if k in (
            "series",
            "graphic",
            "visualMap",
            "title",
            "xAxis",
            "yAxis",
            "xAxis3D",
            "yAxis3D",
            "zAxis3D",
            "calendar",
        ):
            if k in ("xAxis", "yAxis") and isinstance(v, list) and len(v) == 1:
                v = v[0]
            many = isinstance(v, list)
            items = v if many else [v]
            # Group repeated mark shapes and keep the data in a separate file.
            if len(items) > 5 or k == "graphic":
                inputs[k] = items
                name = k[0].upper() + k[1:] + "Params"
                args[name] = Raw(
                    f"layers({name}, marks${k})"
                    if r
                    else f'layers(pe.{name}, marks["{k}"])'
                )
                continue
            for i, item in enumerate(items):
                if "data" in item:
                    ref = k + str(i + 1)
                    inputs[ref] = item["data"]
                    item["data"] = Raw("marks$" + ref if r else 'marks["' + ref + '"]')
                for sub in ("links", "nodes", "edges"):
                    if sub in item:
                        ref = sub + str(i + 1)
                        inputs[ref] = item.pop(sub)
                        name = sub.capitalize() + "Params"
                        item[name] = Raw(
                            f"layers({name}, marks${ref})"
                            if r
                            else f'layers(pe.{name}, marks["{ref}"])'
                        )
        args[k] = v
    args = (
        {"SeriesParams": args.pop("SeriesParams"), **args}
        if "SeriesParams" in args
        else {"series": args.pop("series"), **args}
    )
    family = spec["family"]
    if family == "Surface3D":
        inputs["columns"] = plot.data().to_dict(as_series=False)
        args["media"] = args["media"][0]
        # Both runtimes supply geometry identity and layout metadata.
        args["series"][0].pop("id")
        args["series"][0].pop("viHeaderAuto", None)
        scene = emit("Grid3DParams", args.pop("grid3D"))
        args["Grid3DParams"] = Raw("scene")
        args["media"]["option"] = {"Grid3DParams": Raw("scene")}
        args = {"data": Raw("delays"), **spec["mapping"], **args}
    call = emit("NativeChart" if family == "native" else family, args)
    # Emit only the nested settings these repeated marks actually use.
    nested = sorted(
        {
            k
            for name, rows in inputs.items()
            if name in {"graphic", "series", "links1", "nodes1", "edges1"}
            for row in rows
            for k, v in row.items()
            if isinstance(v, dict)
        }
    )
    if r:
        head = f'library(PlotEngine)\nmarks <- jsonlite::read_json("{path}", simplifyVector = FALSE)\n'
        helper = "\nlayers <- function(make, rows) {\n    build <- function(x) {\n"
        for k in nested:
            param = k[0].upper() + k[1:] + "Params"
            helper += f"        if (!is.null(x${k})) {{\n            x${param} <- do.call({param}, x${k})\n            x${k} <- NULL\n        }}\n"
        helper += "        do.call(make, x)\n    }\n    do.call(ComponentsParams, lapply(rows, build))\n}\n"
        code = (
            head
            + (helper if "layers(" in call else "")
            + "\nchart <- "
            + call
            + f'\nExport(chart, "{key}-r")'
        )
    else:
        head = f'import json\nimport plotengine as pe\n\nwith open("{path}", encoding="utf-8") as f:\n    marks = json.load(f)\n'
        helper = "\ndef layers(make, rows):\n    def build(**x):\n"
        for k in nested:
            param = k[0].upper() + k[1:] + "Params"
            helper += f'        if "{k}" in x:\n            x["{param}"] = pe.{param}(**x.pop("{k}"))\n'
        helper += "        return make(**x)\n    return pe.ComponentsParams(*(build(**row) for row in rows))\n"
        code = (
            head
            + (helper if "layers(" in call else "")
            + "\nchart = "
            + call
            + f'\npe.Export(chart, "{key}-python")'
        )
    if family == "Surface3D":
        if r:
            code = code.replace("chart <- ", "scene <- " + scene + "\ndelays <- data.table::as.data.table(lapply(marks$columns, unlist))\nchart <- ")
        else:
            code = "import polars as pl\n" + code.replace("chart = ", 'scene = ' + scene + '\ndelays = pl.DataFrame(marks["columns"])\nchart = ')
    return code, inputs


def generate(folder):
    folder.mkdir(exist_ok=True, parents=True)
    for key, plot in plots():
        for r in [True, False]:
            code, inputs = author(key, plot, r)
            (folder / (key + (".R" if r else ".py"))).write_text(code, "utf8")
            (folder / (key + ".json")).write_text(
                json.dumps(inputs, ensure_ascii=False, separators=(",", ":")), "utf8"
            )


if __name__ == "__main__":
    import sys

    generate(Path(sys.argv[1]))
