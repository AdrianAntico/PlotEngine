"""Curated form and constrained Python authoring over native PlotEngine."""

import ast
import inspect
import json
import math
from dataclasses import dataclass

import plotengine as pe
import polars as pl


ROLES = {
    "Lines": ("x", "y"), "Areas": ("x", "y"), "Bars": ("x", "y"),
    "Points": ("x", "y"), "Heatmap": ("x", "y", "value"),
    "Candles": ("x", "open", "close", "low", "high"),
    "Forest": ("label", "estimate", "lower", "upper"),
}
SETTINGS = {
    "Lines": {"smooth"}, "Areas": {"smooth", "stacked"}, "Bars": {"stacked"},
    "Heatmap": {"domain"}, "Forest": {"reference"}, "Points": set(), "Candles": set(),
}
PARAMS = {
    "TitleParams": {"text", "subtext", "show"},
    "LegendParams": {"show", "orient", "left", "top", "bottom"},
    "XAxisParams": {"name", "show", "type"},
    "YAxisParams": {"name", "show", "type", "min", "max"},
    "LabelParams": {"show", "position"}, "TooltipParams": {"show", "trigger"},
    "ToolboxParams": {"show"},
    "TextStyleParams": {"fontFamily", "fontSize"}, "LineStyleParams": {"width", "type"},
    "ItemStyleParams": {"color", "borderWidth", "borderColor"},
    "VisualMapParams": {"min", "max", "show"},
}
ROWS_LIMIT = 5000
SOURCE_LIMIT = 512 * 1024


class StudioError(ValueError):
    def __init__(self, message, code="invalid_command"):
        super().__init__(message)
        self.code = code


@dataclass(frozen=True)
class Entry:
    chart: object
    source: str | None = None
    dataset_ref: str | None = None


def obj(value, label):
    if not isinstance(value, dict):
        raise StudioError(f"{label} must be an object.")
    return value


def frame(value):
    if isinstance(value, pl.DataFrame):
        return value.clone()
    if not isinstance(value, (list, dict)):
        raise StudioError("Supply a prepared JSON table or Polars DataFrame.", "invalid_data")
    return pl.DataFrame(value, strict=True, infer_schema_length=None)


def decode_data(text):
    def invalid(token):
        raise StudioError(f"Use finite numbers or null, not {token}.", "invalid_data")
    return json.loads(text, parse_constant=invalid)


def typed(options, operation):
    result = {}
    admitted = inspect.signature(operation).parameters
    for name, value in obj(options, "Presentation").items():
        if name == "MarkLineParams" and name in admitted:
            fields = obj(value, name)
            if fields.keys() != {"DataParams"}:
                raise StudioError("Supply one typed reference line.")
            point = obj(fields["DataParams"], "Reference line")
            if point.keys() - {"name", "yAxis"} or type(point.get("yAxis")) not in (int, float) or not math.isfinite(point["yAxis"]):
                raise StudioError("Supply a finite numeric reference.")
            if "name" in point and not isinstance(point["name"], str):
                raise StudioError("Reference label must be text.")
            result[name] = pe.MarkLineParams(DataParams=pe.DataParams(ComponentsParams=pe.ComponentsParams(pe.DataParams(**point))))
        elif name in PARAMS and name in admitted:
            fields = obj(value, name)
            if not fields or fields.keys() - PARAMS[name] or any(
                item is not None and type(item) not in (str, int, float, bool) for item in fields.values()
            ):
                raise StudioError(f"Use the supported scalar fields of {name}.")
            result[name] = getattr(pe, name)(**fields)
        elif name == "theme" and name in admitted and value in pe.Discover()["themes"]:
            result[name] = value
        else:
            raise StudioError(f"{name} is unavailable for this operation.")
    return result


def keywords(values):
    return ", ".join(f"{key}={value!r}" for key, value in values.items())


def option_code(options):
    parts = []
    for name, fields in options.items():
        if name == "MarkLineParams":
            point = keywords(fields["DataParams"])
            value = f"pe.MarkLineParams(DataParams=pe.DataParams(ComponentsParams=pe.ComponentsParams(pe.DataParams({point}))))"
        elif name in PARAMS:
            value = f"pe.{name}({keywords(fields)})"
        else:
            value = repr(fields)
        parts.append(f", {name}={value}")
    return "".join(parts)


def build(family, data, mapping, settings, appearance, ref=None):
    if family not in ROLES:
        raise StudioError("Choose a supported chart family.")
    roles = set(ROLES[family])
    mapping = obj(mapping, "Mapping")
    if roles - mapping.keys() or mapping.keys() - (roles | {"group", "keys"}):
        raise StudioError(f"Required mappings for {family} are {', '.join(ROLES[family])}.")
    for role, value in mapping.items():
        columns = value if role in ("y", "keys") and isinstance(value, list) else [value]
        if not columns or any(not isinstance(column, str) or column not in data.columns for column in columns):
            raise StudioError(f"Choose a prepared column for {role}.")
    if obj(settings, "Family settings").keys() - SETTINGS[family]:
        raise StudioError(f"One or more family settings do not apply to {family}.")
    constructor = getattr(pe, family)
    chart = constructor(data=data, **mapping, **settings, **typed(appearance, constructor))
    source = None
    if data.height * data.width <= ROWS_LIMIT and all(
        kind in (pl.String, pl.Boolean, pl.Int64, pl.Float64, pl.Null) for kind in data.dtypes
    ) and not any(data.select(pl.col(name).is_infinite().any() | pl.col(name).is_nan().any()).item()
                  for name, kind in data.schema.items() if kind == pl.Float64):
        data_literal = data.to_dict(as_series=False)
        args = "".join(f", {name}={value!r}" for name, value in (mapping | settings).items())
        source = (
            "import polars as pl\nimport plotengine as pe\n\n"
            f"data = pl.DataFrame({data_literal!r}, strict=True, infer_schema_length=None)\n"
            f"chart = pe.{family}(data=data{args}{option_code(appearance)})\n"
        )
        if len(source) > SOURCE_LIMIT:
            source = None
    return Entry(chart, source, ref)


def update(entry, options):
    options = obj(options, "Presentation")
    if not options:
        raise StudioError("Choose at least one presentation setting.")
    chart = pe.Update(entry.chart, **typed(options, pe.Update))
    source = entry.source
    if source is not None:
        source = source.rstrip() + f"\nchart = pe.Update(chart{option_code(options)})\n"
    return Entry(chart, source if source and len(source) <= SOURCE_LIMIT else None, entry.dataset_ref)


def call(node, module, member=None):
    if (not isinstance(node, ast.Call) or not isinstance(node.func, ast.Attribute)
        or not isinstance(node.func.value, ast.Name) or node.func.value.id != module
        or (member and node.func.attr != member)):
        raise StudioError("Use the displayed PlotEngine and Polars calls.", "unsupported_source")
    values = {item.arg: item.value for item in node.keywords}
    if None in values or len(values) != len(node.keywords):
        raise StudioError("Use named arguments without unpacking.", "unsupported_source")
    return node.func.attr, values


def assignment(node, name):
    if not (isinstance(node, ast.Assign) and len(node.targets) == 1
            and isinstance(node.targets[0], ast.Name) and node.targets[0].id == name):
        raise StudioError(f"Assign the displayed call to {name}.", "unsupported_source")
    return node.value


def source_values(values):
    result = {}
    for name, node in values.items():
        if name == "MarkLineParams":
            _, fields = call(node, "pe", name)
            if node.args or fields.keys() != {"DataParams"}:
                raise StudioError("Use the native reference line structure shown in Python.", "unsupported_source")
            _, group = call(fields["DataParams"], "pe", "DataParams")
            if fields["DataParams"].args or group.keys() != {"ComponentsParams"}:
                raise StudioError("Supply DataParams(ComponentsParams=ComponentsParams(...)).", "unsupported_source")
            points = group["ComponentsParams"]
            _, point_options = call(points, "pe", "ComponentsParams")
            if point_options or len(points.args) != 1:
                raise StudioError("Use one named reference line.", "unsupported_source")
            _, point = call(points.args[0], "pe", "DataParams")
            if points.args[0].args:
                raise StudioError("Use named reference values.", "unsupported_source")
            result[name] = {"DataParams": {k: ast.literal_eval(v) for k, v in point.items()}}
        elif name in PARAMS:
            _, fields = call(node, "pe", name)
            if node.args:
                raise StudioError("Use named settings inside Params.", "unsupported_source")
            result[name] = {key: ast.literal_eval(value) for key, value in fields.items()}
        else:
            result[name] = ast.literal_eval(node)
    return result


def from_source(text):
    if not isinstance(text, str) or len(text) > SOURCE_LIMIT:
        raise StudioError("Python source exceeds the Studio limit.", "unsupported_source")
    steps = ast.parse(text).body
    if len(steps) < 4 or any(not isinstance(step, ast.Import) or
        [(item.name, item.asname) for item in step.names] != [expected]
        for step, expected in zip(steps[:2], (("polars", "pl"), ("plotengine", "pe")))):
        raise StudioError("Keep the Polars and PlotEngine imports shown in the editor.", "unsupported_source")
    table = assignment(steps[2], "data")
    _, table_options = call(table, "pl", "DataFrame")
    expected = {"strict": True, "infer_schema_length": None}
    if len(table.args) != 1 or table_options.keys() - expected.keys() or any(
        ast.literal_eval(value) != expected[key] for key, value in table_options.items()
    ):
        raise StudioError("Use a strict literal Polars table.", "unsupported_source")
    constructor = assignment(steps[3], "chart")
    family, params = call(constructor, "pe")
    data = params.pop("data", None)
    if family not in ROLES or constructor.args or not isinstance(data, ast.Name) or data.id != "data":
        raise StudioError("Use a supported constructor with data=data.", "unsupported_source")
    fields = source_values(params)
    mapping = {name: fields.pop(name) for name in list(fields) if name in set(ROLES[family]) | {"group", "keys"}}
    settings = {name: fields.pop(name) for name in list(fields) if name in SETTINGS[family]}
    entry = build(family, frame(ast.literal_eval(table.args[0])), mapping, settings, fields)
    for step in steps[4:]:
        edit = assignment(step, "chart")
        _, fields = call(edit, "pe", "Update")
        if len(edit.args) != 1 or not isinstance(edit.args[0], ast.Name) or edit.args[0].id != "chart":
            raise StudioError("Use pe.Update(chart, ...) for additional presentation edits.", "unsupported_source")
        entry = update(entry, source_values(fields))
    return Entry(entry.chart, text)
