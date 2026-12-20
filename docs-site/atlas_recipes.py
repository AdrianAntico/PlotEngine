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

    preparation = []

    def emit(cls, items, level=0):
        fields = inspect.signature(getattr(pe, cls)).parameters
        params = []
        priority = {"type": 0, "name": 1, "x": 2, "y": 3, "text": 4}
        for k, v in items.items() if level == 0 else sorted(items.items(), key=lambda pair: (priority.get(pair[0], 5), pair[0])):
            name = k[0].upper() + k[1:] + "Params"
            if name in fields and (
                isinstance(v, dict)
                or isinstance(v, list)
                and v
                and isinstance(v[0], dict)
                and k != "data"
            ):
                if isinstance(v, list) and len(v) == 1 and name == "SeriesParams":
                    val = emit(name, v[0], level + 1)
                elif name == "ColorStopsParams" and isinstance(v, list) and all(set(stop) == {"offset", "color"} for stop in v):
                    val = emit(name, {field: [stop[field] for stop in v] for field in ("offset", "color")}, level + 1)
                elif isinstance(v, list):
                    pad = "    " * (level + 2)
                    inner = pad + "    "
                    val = (
                        host
                        + name + "(\n" + pad + "ComponentsParams=" + host + "ComponentsParams(\n"
                        + inner + (",\n" + inner).join(emit(name, x, level + 3) for x in v)
                        + "\n" + pad + ")\n" + "    " * (level + 1) + ")"
                    )
                else:
                    val = emit(name, v, level + 1)
                k = name
            elif isinstance(v, Raw):
                val = str(v)
            elif isinstance(v, list) and r:
                val = "list(" + ", ".join(json.dumps(x, ensure_ascii=False) for x in v) + ")"
            elif r:
                val = (
                    "NULL"
                    if v is None
                    else str(v).upper() if isinstance(v, bool) else json.dumps(v, ensure_ascii=True)
                )
            else:
                val = repr(v)
            params.append(k + "=" + val)
        indent = "    " * (level + 1)
        glue = ",\n" + indent if level == 0 or any("\n" in p for p in params) or sum(map(len, params)) + len(cls) + 4 * level > 72 else ", "
        return host + cls + "(" + ("\n" + indent if "\n" in glue else "") + glue.join(params) + ("\n" + "    " * level if "\n" in glue else "") + ")"

    class Raw(str):
        pass

    def shape(row):
        # Gallery decorations can mix different mark types and optional styles.
        # Keep those explicit rather than filling missing fields with nulls.
        if not isinstance(row, dict):
            return None
        return {field: shape(value) for field, value in row.items()}

    def components(name, key, rows, depth):
        # Generate explicit typed arguments from each mark schema.
        groups = {}
        for row in rows:
            groups.setdefault(row.get("type"), []).append(row)

        columns = {}
        vector = name in ("GraphicParams", "LinksParams", "EdgesParams") and len(groups) == 1
        if name == "SeriesParams" and len(groups) == 1:
            vector = all(shape(row) == shape(rows[0]) for row in rows)

        def typed(group, prefix):
            sample = group[0]
            if any(set(item) != set(sample) for item in group):
                raise ValueError(f"Inconsistent fields in {key}")
            result = {}
            for field, value in sample.items():
                values = [item[field] for item in group]
                access = prefix + ("$" + field if r else f'["{field}"]')
                if isinstance(value, dict):
                    result[field] = typed(values, access)
                elif vector and len(rows) == 1 and field == "x":
                    # Explicit one-element vector preserves the native array shape.
                    literal = json.dumps(value)
                    seq = f"list({literal})" if r else f"[{literal}]"
                    result[field] = Raw(host + f"perTarget(values={seq})")
                elif field != "data" and isinstance(value, (bool, str, int, float, list)) and all(v == value for v in values):
                    result[field] = value
                elif vector:
                    column = field
                    if column in columns:
                        parent = prefix.split("$")[-1] if r else prefix.split('"')[-2]
                        column = parent + field.capitalize()
                    if column in columns:
                        raise ValueError(f"Duplicate column {column} in {key}")
                    columns[column] = values
                    access = prefix_name + ("$" + column if r else f'["{column}"]')
                    if field in ("source", "value", "target", "color", "symbolSize", "data", "width"):
                        access = host + "perTarget(values=" + access + ")"
                    result[field] = Raw(access)
                else:
                    result[field] = Raw(access)
            return result

        if vector:
            prefix_name = "labels" if key == "graphic" else key
            values = typed(rows, "")
            if columns:
                inputs[key] = columns
                preparation.append(f"{prefix_name} <- marks${key}" if r else f'{prefix_name} = marks["{key}"]')
            return Raw(emit(name, values, depth))

        branches = []
        for kind, group in groups.items():
            call = emit(name, typed(group, "row"), 1)
            branches.append((json.dumps(kind), call))
        # Preserve the input order even when a line and its point alternate.
        if r:
            lines = [f"{key} <- lapply(marks${key}, function(row) {{"]
            for kind, call in branches[:-1]:
                lines.append(f"    if (row$type == {kind}) return({call})")
            lines.extend(["    " + branches[-1][1], "})"])
        else:
            lines = [f"{key} = ["]
            for kind, call in branches[:-1]:
                lines.append(f'    {call} if row["type"] == {kind} else')
            lines.extend(["    " + branches[-1][1], f'    for row in marks["{key}"]', "]"])
        preparation.append("\n".join(lines))
        return Raw(emit(name, {"ComponentsParams": Raw(host + f"ComponentsParams(items={key})")}, depth))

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
            repeat = len(items) > 5 and (k != "series" or len({row.get("type") for row in items}) > 1)
            if k == "series" and len(items) > 1 and all(shape(x) == shape(items[0]) and x.get("type") == items[0].get("type") for x in items):
                repeat = True
            if k == "graphic":
                repeat = many and bool(items) and "x" in items[0] and all(shape(x) == shape(items[0]) for x in items)
            if repeat:
                inputs[k] = items
                name = k[0].upper() + k[1:] + "Params"
                args[name] = components(name, k, items, 1)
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
                        item[name] = components(name, ref, inputs[ref], 2)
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
        args["media"]["option"] = {"grid3D": args["grid3D"]}
        args = {"data": Raw("delays"), **spec["mapping"], **args}
    call = emit("NativeChart" if family == "native" else family, args)
    if r:
        head = (
            f'library(PlotEngine)\nmarks <- jsonlite::read_json("{path}", simplifyVector = FALSE)\n'
        )
        if family == "Surface3D":
            head += "delays <- data.table::as.data.table(lapply(marks$columns, unlist))\n"
        if preparation:
            head += "\n" + "\n\n".join(preparation) + "\n"
        code = head + f'\nchart <- {call}\nExport(chart, "{key}-r")'
    else:
        head = f'import json\nimport plotengine as pe\n\nwith open("{path}", encoding="utf-8") as f:\n    marks = json.load(f)\n'
        if family == "Surface3D":
            head = "import polars as pl\n" + head + 'delays = pl.DataFrame(marks["columns"])\n'
        if preparation:
            head += "\n" + "\n\n".join(preparation) + "\n"
        code = head + f'\nchart = {call}\npe.Export(chart, "{key}-python")'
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
