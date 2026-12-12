"""Build the versioned configuration basis from the pinned ECharts schema.

Cells are atomic. Multiple types and allowed values are separate tables.
Scientific observation arrays stay one row; they are not expanded per cell.
"""

from __future__ import annotations

import csv
import json
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
SCHEMA = ROOT / "inst" / "schema" / "echarts-option-6.1.0.json"
OUT = ROOT / "inst" / "config" / "basis" / "1.0.0"
VERSION = "1.0.0"

SERIES_FAMILY = {
    "line": "lines",
    "bar": "bars",
    "scatter": "points",
    "effectScatter": "points",
    "heatmap": "heatmap",
    "candlestick": "candles",
    "custom": "forest",
    "boxplot": "boxes",
    "pie": "pie",
    "funnel": "funnel",
    "gauge": "gauge",
    "parallel": "parallel",
    "sunburst": "sunburst",
    "treemap": "treemap",
    "sankey": "sankey",
    "graph": "network",
    "tree": "hierarchy",
    "lines": "series_lines",
    "map": "map",
    "radar": "radar",
    "themeRiver": "themeriver",
    "pictorialBar": "pictorial_bar",
    "chord": "chord",
}

PARAM_FIELDS = [
    "parameter_id",
    "property_path",
    "accepted_type",
    "applicability",
    "minimum",
    "maximum",
    "allowed_rule_id",
    "nullable",
    "default_source",
    "echarts_path",
    "node_open",
    "description",
    "diagnostic",
    "example",
]

SCALAR = {"string", "number", "boolean", "function"}


def _unique(items):
    out = []
    for item in items:
        if item not in out:
            out.append(item)
    return out


def _refs(spec):
    refs = list(spec.get("refs") or [])
    node = spec.get("node")
    if node:
        refs.append(node)
    return refs


def _function_ref(spec):
    return any("Callback" in name or "Func" in name or name.endswith("Easing") for name in _refs(spec))


def _types_for(nodes, spec, stack):
    kinds = [k for k in (spec.get("kinds") or []) if k != "null"]
    object_like = False
    array = bool(spec.get("array"))
    any_flag = bool(spec.get("any"))
    nested = bool(spec.get("nested"))
    for name in _refs(spec):
        if name in stack:
            object_like = True
            continue
        node = nodes.get(name)
        if not node:
            continue
        for prim in node.get("primitives") or []:
            if prim != "null":
                kinds.append(prim)
        if node.get("keys"):
            object_like = True
        if node.get("array"):
            array = True
    if _function_ref(spec) and "function" not in kinds:
        kinds.append("function")
    kinds = [k for k in _unique(kinds) if k in SCALAR or k == "any"]
    if "any" in kinds:
        any_flag = True
    if any_flag or (not kinds and not object_like):
        return ["any"] if not object_like or any_flag or not kinds else _unique(kinds + ["object"])
    # An empty kind list accepts every atomic. Child rows still carry the object.
    if not kinds and object_like:
        return ["any"]
    types = list(kinds)
    if object_like:
        types.append("object")
    if array or nested:
        types.append("array")
    return _unique(types)


def _canonical_node(nodes, key):
    """Recover a declared option object when the compiled spec kept only ``any``.

    The schema collapses some unions to an open value and drops the child keys.
    The general option node is still in the schema, so those children can be
    registered. A key with no such node stays open for later ECharts options.
    """
    aliases = {
        "textStyle": "GlobalTextStyleOption",
        "nameTextStyle": "AxisNameTextStyleOption",
    }
    name = aliases.get(key)
    if name is None and key and key[0].isalpha():
        name = key[0].upper() + key[1:] + "Option"
    node = nodes.get(name) if name else None
    if not node or not node.get("keys"):
        return None
    return name


def _child_specs(nodes, spec, stack):
    if spec.get("any") and not _refs(spec) and not spec.get("node"):
        return []
    children = {}
    open_node = False
    for name in _refs(spec):
        if name in stack:
            continue
        node = nodes.get(name)
        if not node:
            continue
        if node.get("open"):
            open_node = True
        for key, child in (node.get("keys") or {}).items():
            children.setdefault(key, child)
    return [(key, children[key], open_node) for key in sorted(children)]


def _describe(path, types, array):
    shown = ", ".join(types)
    if path in {"series.data", "dataset.source"}:
        return (
            f"ECharts property {path}. The array is one opaque configuration leaf.",
            "Scientific observations are one value. Cell-by-cell schema checks do not apply. Non-finite numbers are refused at the representation boundary.",
            "",
        )
    if "any" in types:
        return (
            f"ECharts property {path}. Scientific or nested observations are one value, not one rule per cell.",
            "Supply the value the property declares. Non-finite numbers are refused. A child key absent from this registry stays available and is unverified.",
            "",
        )
    example = {"string": "label", "number": "0", "boolean": "true", "function": "", "object": "", "array": ""}.get(types[0], "")
    diagnostic = f"Supply a {shown} value."
    if array and "array" in types:
        diagnostic = f"Supply one {shown.replace(', array', '')} value, or an array of those values."
    return (f"ECharts property {path}. Accepted type: {shown}.", diagnostic, example)


def _add(rows, types_rows, family, path, spec, nodes, stack):
    types = _types_for(nodes, spec, stack)
    array = "array" in types or "any" in types
    description, diagnostic, example = _describe(path, types, array)
    accepted = types[0] if len(types) == 1 else ""
    parameter_id = f"{family}:{path}"
    node_open = "false"
    for name in _refs(spec):
        node = nodes.get(name)
        if node and node.get("open"):
            node_open = "true"
    if spec.get("any") and not _refs(spec):
        node_open = "true"
    applicability = "series" if path == "series" or path.startswith("series.") else ("always" if family == "common" else "family")
    if family != "common":
        applicability = "family"
    rows.append({
        "parameter_id": parameter_id,
        "property_path": path,
        "accepted_type": accepted,
        "applicability": applicability,
        "minimum": "",
        "maximum": "",
        "allowed_rule_id": "",
        "nullable": "true",
        "default_source": "native",
        "echarts_path": path,
        "node_open": node_open,
        "description": description,
        "diagnostic": diagnostic,
        "example": example,
    })
    for kind in types:
        types_rows.append({"parameter_id": parameter_id, "accepted_type": kind})
    return parameter_id


def _walk(rows, types_rows, family, path, spec, nodes, stack, depth):
    _add(rows, types_rows, family, path, spec, nodes, stack)
    # The node stack stops cycles. Depth 32 only guards a malformed schema.
    if depth >= 32:
        return
    next_stack = list(stack)
    for name in _refs(spec):
        if name not in next_stack:
            next_stack.append(name)
    children = _child_specs(nodes, spec, stack)
    if not children and spec.get("any") and not _refs(spec):
        key = path.rsplit(".", 1)[-1]
        canonical = _canonical_node(nodes, key)
        if canonical and canonical not in next_stack:
            next_stack.append(canonical)
            children = [
                (child_key, nodes[canonical]["keys"][child_key], False)
                for child_key in sorted(nodes[canonical]["keys"])
            ]
    for key, child, _open in children:
        _walk(rows, types_rows, family, f"{path}.{key}", child, nodes, next_stack, depth + 1)


def _hand_parameter(family, path, types, description, diagnostic, example, default_source, minimum="", maximum="", allowed="", nullable="true", applicability="always", echarts=""):
    parameter_id = f"{family}:{path}"
    return {
        "parameter_id": parameter_id,
        "property_path": path,
        "accepted_type": types[0] if len(types) == 1 else "",
        "applicability": applicability,
        "minimum": minimum,
        "maximum": maximum,
        "allowed_rule_id": allowed,
        "nullable": nullable,
        "default_source": default_source,
        "echarts_path": echarts,
        "node_open": "false",
        "description": description,
        "diagnostic": diagnostic,
        "example": example,
        "types": types,
    }


def _vi_rows():
    themes = ["report", "midnight", "paper", "presentation"]
    rows = [
        _hand_parameter("vi", "title", ["boolean", "string"], "Chart title. TRUE composes one from the supplied fields. FALSE or NULL clears the main title text.", "Pass TRUE, or one title string.", "TRUE", "adaptive", echarts="title.text"),
        _hand_parameter("vi", "theme", ["string", "object"], "Presentation theme on the configuration object. The names report, midnight, paper, and presentation select a legacy preset, and a theme object is accepted. A short constructor that omits theme applies the design-registry theme nocturne. A registry name belongs on that constructor.", "On this parameter use report, midnight, paper, presentation, or a theme object. Omitting theme on a short constructor applies nocturne.", "report", "theme", allowed="vi:theme", echarts="backgroundColor"),
        _hand_parameter("vi", "palette", ["array"], "Explicit display colors. Heatmaps need at least two when a palette is supplied.", "Pass a character vector of colors such as #1763b1.", "#1763b1", "authored", echarts="color"),
        _hand_parameter("vi", "font_size", ["number"], "Type size in points.", "Use a number from 8 through 72.", "13", "theme", minimum="8", maximum="72", echarts="textStyle.fontSize"),
        _hand_parameter("vi", "background", ["string"], "Explicit background color.", "Pass one color string.", "#ffffff", "authored", echarts="backgroundColor"),
        _hand_parameter("vi", "foreground", ["string"], "Explicit foreground color.", "Pass one color string.", "#18263b", "authored", echarts="textStyle.color"),
        _hand_parameter("vi", "x_axis.label", ["string"], "X axis title.", "Pass one string.", "Week", "authored", echarts="xAxis.name"),
        _hand_parameter("vi", "x_axis.rotate", ["number"], "X tick-label rotation in degrees.", "Pass one finite number.", "0", "authored", echarts="xAxis.axisLabel.rotate"),
        _hand_parameter("vi", "x_axis.grid", ["boolean"], "X split-line visibility.", "Pass TRUE or FALSE.", "true", "authored", echarts="xAxis.splitLine.show"),
        _hand_parameter("vi", "x_axis.min", ["number"], "Explicit X lower limit.", "Pass one finite number.", "0", "authored", echarts="xAxis.min"),
        _hand_parameter("vi", "x_axis.max", ["number"], "Explicit X upper limit.", "Pass one finite number.", "1", "authored", echarts="xAxis.max"),
        _hand_parameter("vi", "x_axis.name_gap", ["number"], "Gap between the X axis name and the axis line.", "Pass one finite number.", "26", "authored", echarts="xAxis.nameGap"),
        _hand_parameter("vi", "y_axis.label", ["string"], "Y axis title.", "Pass one string.", "Value", "authored", echarts="yAxis.name"),
        _hand_parameter("vi", "y_axis.rotate", ["number"], "Y tick-label rotation in degrees.", "Pass one finite number.", "0", "authored", echarts="yAxis.axisLabel.rotate"),
        _hand_parameter("vi", "y_axis.grid", ["boolean"], "Y split-line visibility.", "Pass TRUE or FALSE.", "true", "authored", echarts="yAxis.splitLine.show"),
        _hand_parameter("vi", "y_axis.min", ["number"], "Explicit Y lower limit.", "Pass one finite number. It cannot exceed y_axis.max when both are set.", "0", "authored", echarts="yAxis.min"),
        _hand_parameter("vi", "y_axis.max", ["number"], "Explicit Y upper limit.", "Pass one finite number.", "1", "authored", echarts="yAxis.max"),
        _hand_parameter("vi", "y_axis.name_gap", ["number"], "Gap between the Y axis name and the axis line.", "Pass one finite number.", "64", "authored", echarts="yAxis.nameGap"),
        _hand_parameter("vi", "secondary_axis.label", ["string"], "Secondary Y axis title.", "Pass one string.", "Rate", "authored", echarts="yAxis.name"),
        _hand_parameter("vi", "secondary_axis.min", ["number"], "Secondary Y lower limit.", "Pass one finite number.", "0", "authored", echarts="yAxis.min"),
        _hand_parameter("vi", "secondary_axis.max", ["number"], "Secondary Y upper limit.", "Pass one finite number.", "1", "authored", echarts="yAxis.max"),
        _hand_parameter("vi", "legend.position", ["string"], "Legend placement.", "Use auto, none, top, bottom, left, or right.", "auto", "adaptive", allowed="vi:legend.position", echarts="legend.top"),
        _hand_parameter("vi", "tooltip.show", ["boolean"], "Tooltip visibility.", "Pass TRUE or FALSE.", "true", "vi_default", echarts="tooltip.show"),
        _hand_parameter("vi", "tooltip.trigger", ["string"], "Tooltip trigger.", "Use auto, item, or axis.", "auto", "adaptive", allowed="vi:tooltip.trigger", echarts="tooltip.trigger"),
        _hand_parameter("vi", "tooltip.digits", ["number"], "Maximum fraction digits in the standard tooltip.", "Pass one nonnegative integer.", "2", "authored", minimum="0", maximum="15", echarts="tooltip.valueFormatter"),
        _hand_parameter("vi", "labels.show", ["boolean"], "Series label visibility.", "Pass TRUE or FALSE.", "false", "adaptive", echarts="series.label.show"),
        _hand_parameter("vi", "labels.position", ["string"], "Series label position.", "Pass one position token such as top or outside.", "top", "authored", echarts="series.label.position"),
        _hand_parameter("vi", "labels.color", ["string"], "Series label color.", "Pass one color string.", "#18263b", "authored", echarts="series.label.color"),
        _hand_parameter("vi", "labels.size", ["number"], "Series label size.", "Pass one number from 8 through 72.", "13", "authored", minimum="8", maximum="72", echarts="series.label.fontSize"),
        _hand_parameter("vi", "zoom", ["boolean", "string"], "Navigator. NULL adapts. TRUE or x navigates horizontally. y is vertical. both requests both axes. FALSE or none clears dataZoom.", "Use NULL, TRUE, FALSE, x, y, both, or none.", "x", "adaptive", allowed="vi:zoom", echarts="dataZoom"),
        _hand_parameter("vi", "native", ["object"], "Explicit native ECharts root fields. Arbitrary paths remain supported.", "Pass a named list of ECharts options.", "", "native", echarts=""),
        _hand_parameter("vi", "native_series", ["object"], "Explicit native fields merged onto each series before a named series style.", "Pass a named list of series fields.", "", "native", echarts="series"),
        _hand_parameter("lines", "smooth", ["boolean"], "Line smoothing.", "Pass TRUE or FALSE.", "false", "authored", applicability="family", echarts="series.smooth"),
        _hand_parameter("lines", "show_symbol", ["boolean"], "Line point symbols.", "Pass TRUE or FALSE.", "true", "adaptive", applicability="family", echarts="series.showSymbol"),
        _hand_parameter("lines", "line_width", ["number"], "Line width in pixels.", "Pass a number from 0 through 100.", "2", "authored", minimum="0", maximum="100", applicability="family", echarts="series.lineStyle.width"),
        _hand_parameter("bars", "bar_width", ["number", "string"], "Bar width.", "Pass a number or a percent string.", "40%", "authored", applicability="family", echarts="series.barWidth"),
        _hand_parameter("bars", "stack", ["string"], "Bar stack group.", "Pass one stack name.", "total", "authored", applicability="family", echarts="series.stack"),
        _hand_parameter("bars", "orientation", ["string"], "Bar orientation. Horizontal keeps the R navigator on the value axis.", "Use vertical or horizontal.", "vertical", "authored", allowed="bars:orientation", applicability="family", echarts="xAxis.type"),
        _hand_parameter("points", "symbol", ["string"], "Point symbol.", "Pass one symbol name.", "circle", "authored", applicability="family", echarts="series.symbol"),
        _hand_parameter("points", "symbol_size", ["number"], "Point size.", "Pass a number from 0 through 1000.", "12", "authored", minimum="0", maximum="1000", applicability="family", echarts="series.symbolSize"),
        _hand_parameter("points", "color_by", ["string"], "Column mapped to point color.", "Pass one prepared column name.", "group", "authored", applicability="family", echarts="visualMap"),
        _hand_parameter("points", "size_by", ["string"], "Column mapped to point size.", "Pass one prepared column name.", "weight", "authored", applicability="family", echarts="series.symbolSize"),
        _hand_parameter("areas", "opacity", ["number"], "Area fill opacity.", "Pass a number from 0 through 1.", "0.55", "authored", minimum="0", maximum="1", applicability="family", echarts="series.areaStyle.opacity"),
        _hand_parameter("heatmap", "cell_border_width", ["number"], "Heatmap cell border width.", "Pass a number of at least 0.", "0.5", "authored", minimum="0", applicability="family", echarts="series.itemStyle.borderWidth"),
        _hand_parameter("heatmap", "cell_border_color", ["string"], "Heatmap cell border color.", "Pass one color string.", "#ffffff", "authored", applicability="family", echarts="series.itemStyle.borderColor"),
        _hand_parameter("candles", "open", ["string"], "Open-price column. The column is scientific data and is not stored in this table.", "Pass one column name.", "open", "authored", applicability="family", nullable="false"),
        _hand_parameter("candles", "close", ["string"], "Close-price column.", "Pass one column name.", "close", "authored", applicability="family", nullable="false"),
        _hand_parameter("candles", "low", ["string"], "Low-price column.", "Pass one column name.", "low", "authored", applicability="family", nullable="false"),
        _hand_parameter("candles", "high", ["string"], "High-price column.", "Pass one column name.", "high", "authored", applicability="family", nullable="false"),
        _hand_parameter("forest", "label", ["string"], "Forest row label column.", "Pass one column name.", "study", "authored", applicability="family", nullable="false"),
        _hand_parameter("forest", "estimate", ["string"], "Forest estimate column.", "Pass one column name.", "estimate", "authored", applicability="family", nullable="false"),
        _hand_parameter("forest", "lower", ["string"], "Forest lower-bound column.", "Pass one column name.", "lower", "authored", applicability="family", nullable="false"),
        _hand_parameter("forest", "upper", ["string"], "Forest upper-bound column.", "Pass one column name.", "upper", "authored", applicability="family", nullable="false"),
        _hand_parameter("surface3d", "camera_distance", ["number"], "3D camera distance. This is presentation, not a change to the surface values.", "Pass one finite number.", "180", "authored", applicability="family", echarts="grid3D.viewControl.distance"),
        _hand_parameter("surface3d", "grid3D.viewControl.alpha", ["number"], "3D camera alpha.", "Pass one finite number.", "20", "native", applicability="family", echarts="grid3D.viewControl.alpha"),
        _hand_parameter("surface3d", "grid3D.viewControl.beta", ["number"], "3D camera beta.", "Pass one finite number.", "40", "native", applicability="family", echarts="grid3D.viewControl.beta"),
        _hand_parameter("surface3d", "grid3D.viewControl.distance", ["number"], "Native 3D camera distance.", "Pass one finite number.", "180", "native", applicability="family", echarts="grid3D.viewControl.distance"),
        _hand_parameter("surface3d", "grid3D.boxWidth", ["number"], "3D box width.", "Pass one positive number.", "100", "native", minimum="0", applicability="family", echarts="grid3D.boxWidth"),
        _hand_parameter("surface3d", "grid3D.boxHeight", ["number"], "3D box height.", "Pass one positive number.", "100", "native", minimum="0", applicability="family", echarts="grid3D.boxHeight"),
        _hand_parameter("surface3d", "grid3D.boxDepth", ["number"], "3D box depth.", "Pass one positive number.", "100", "native", minimum="0", applicability="family", echarts="grid3D.boxDepth"),
        _hand_parameter("surface3d", "xAxis3D.type", ["string"], "3D X axis type.", "Use value, category, or time.", "value", "native", allowed="surface3d:xAxis3D.type", applicability="family", echarts="xAxis3D.type"),
        _hand_parameter("surface3d", "yAxis3D.type", ["string"], "3D Y axis type.", "Use value, category, or time.", "value", "native", allowed="surface3d:yAxis3D.type", applicability="family", echarts="yAxis3D.type"),
        _hand_parameter("surface3d", "zAxis3D.type", ["string"], "3D Z axis type.", "Use value, category, or time.", "value", "native", allowed="surface3d:zAxis3D.type", applicability="family", echarts="zAxis3D.type"),
    ]
    allowed = {
        "vi:theme": themes,
        "vi:legend.position": ["auto", "none", "top", "bottom", "left", "right"],
        "vi:tooltip.trigger": ["auto", "item", "axis"],
        "vi:zoom": ["x", "y", "both", "none"],
        "bars:orientation": ["vertical", "horizontal"],
        "surface3d:xAxis3D.type": ["value", "category", "time"],
        "surface3d:yAxis3D.type": ["value", "category", "time"],
        "surface3d:zAxis3D.type": ["value", "category", "time"],
    }
    return rows, allowed


def _constraints():
    return [
        {
            "constraint_id": "common.x_min_lte_max",
            "left_parameter_id": "common:xAxis.min",
            "operator": "lte",
            "right_parameter_id": "common:xAxis.max",
            "right_literal": "",
            "family": "common",
            "diagnostic": "xAxis.min cannot exceed xAxis.max.",
        },
        {
            "constraint_id": "common.y_min_lte_max",
            "left_parameter_id": "common:yAxis.min",
            "operator": "lte",
            "right_parameter_id": "common:yAxis.max",
            "right_literal": "",
            "family": "common",
            "diagnostic": "yAxis.min cannot exceed yAxis.max.",
        },
        {
            "constraint_id": "vi.x_min_lte_max",
            "left_parameter_id": "vi:x_axis.min",
            "operator": "lte",
            "right_parameter_id": "vi:x_axis.max",
            "right_literal": "",
            "family": "common",
            "diagnostic": "x_axis.min cannot exceed x_axis.max.",
        },
        {
            "constraint_id": "vi.y_min_lte_max",
            "left_parameter_id": "vi:y_axis.min",
            "operator": "lte",
            "right_parameter_id": "vi:y_axis.max",
            "right_literal": "",
            "family": "common",
            "diagnostic": "y_axis.min cannot exceed y_axis.max.",
        },
        {
            "constraint_id": "vi.secondary_min_lte_max",
            "left_parameter_id": "vi:secondary_axis.min",
            "operator": "lte",
            "right_parameter_id": "vi:secondary_axis.max",
            "right_literal": "",
            "family": "common",
            "diagnostic": "secondary_axis.min cannot exceed secondary_axis.max.",
        },
        {
            "constraint_id": "heatmap.palette_span",
            "left_parameter_id": "vi:palette",
            "operator": "count_gte",
            "right_parameter_id": "",
            "right_literal": "2",
            "family": "heatmap",
            "diagnostic": "Heatmap color mapping requires at least two colors.",
        },
    ]


def _types_for_id(types_rows, parameter_id):
    return {row["accepted_type"] for row in types_rows if row["parameter_id"] == parameter_id}


def _union_parameters(rows, types_rows, extra_rows, extra_types):
    """Add concrete series paths. An existing path keeps every accepted type."""
    by_path = {row["property_path"]: row for row in rows}
    extra_by_id = {}
    for row in extra_types:
        extra_by_id.setdefault(row["parameter_id"], set()).add(row["accepted_type"])
    for row in extra_rows:
        kinds = set(extra_by_id.get(row["parameter_id"], set()))
        current = by_path.get(row["property_path"])
        if current is None:
            added = dict(row)
            added["parameter_id"] = f"common:{row['property_path']}"
            added["applicability"] = "series" if row["property_path"].startswith("series.") else added["applicability"]
            rows.append(added)
            by_path[added["property_path"]] = added
            for kind in sorted(kinds):
                types_rows.append({"parameter_id": added["parameter_id"], "accepted_type": kind})
            continue
        have = _types_for_id(types_rows, current["parameter_id"])
        for kind in sorted(kinds):
            if kind not in have:
                types_rows.append({"parameter_id": current["parameter_id"], "accepted_type": kind})
                have.add(kind)
        if len(have) == 1:
            current["accepted_type"] = next(iter(have))
        else:
            current["accepted_type"] = ""
        if row.get("node_open") == "true":
            current["node_open"] = "true"


def _write(path, fieldnames, rows):
    path.parent.mkdir(parents=True, exist_ok=True)
    with path.open("w", encoding="utf-8", newline="") as handle:
        writer = csv.DictWriter(handle, fieldnames=fieldnames, lineterminator="\n", extrasaction="ignore")
        writer.writeheader()
        for row in rows:
            writer.writerow({key: row.get(key, "") for key in fieldnames})


def build():
    schema = json.loads(SCHEMA.read_text(encoding="utf-8"))
    nodes = schema["nodes"]
    root = nodes[schema["root"]]
    rows = []
    types_rows = []
    for key in sorted(root["keys"]):
        if key == "series":
            continue
        _walk(rows, types_rows, "common", key, root["keys"][key], nodes, [schema["root"]], 0)
    series_node = schema["series_any"]
    for key in sorted((nodes[series_node].get("keys") or {})):
        _walk(rows, types_rows, "common", f"series.{key}", nodes[series_node]["keys"][key], nodes, [series_node], 1)
    # SeriesAny stores each shared key as an open value. The concrete series
    # nodes still name the nested properties. Union those into the common table
    # so a candlestick border and a line item color are both known, and a type
    # allowed by any series is accepted.
    family_rows = {family: [] for family in sorted(set(SERIES_FAMILY.values()))}
    family_types = []
    for series_type, node_name in sorted(schema["series_types"].items()):
        node = nodes[node_name]
        concrete_rows = []
        concrete_types = []
        for key in sorted((node.get("keys") or {})):
            _walk(concrete_rows, concrete_types, "common", f"series.{key}", node["keys"][key], nodes, [node_name], 1)
        _union_parameters(rows, types_rows, concrete_rows, concrete_types)

    hand, allowed_map = _vi_rows()
    hand_by_family = {}
    for item in hand:
        hand_by_family.setdefault(item["parameter_id"].split(":", 1)[0], []).append(item)
        for kind in item["types"]:
            types_rows.append({"parameter_id": item["parameter_id"], "accepted_type": kind})
            family_types.append({"parameter_id": item["parameter_id"], "accepted_type": kind})

    # Drop a previous tree so removed families do not linger.
    if OUT.exists():
        for old in OUT.rglob("*"):
            if old.is_file() and old.suffix != ".md" and old.name not in {"representation.csv", "data_checks.csv"}:
                old.unlink()
    common = [row for row in rows if row["parameter_id"].startswith("common:")]
    _write(OUT / "common" / "parameters.csv", PARAM_FIELDS, common)
    for family, items in sorted(family_rows.items()):
        if items:
            _write(OUT / family / "parameters.csv", PARAM_FIELDS, items)
    for family, items in sorted(hand_by_family.items()):
        target = OUT / family / "parameters.csv"
        existing = []
        if target.exists():
            with target.open(encoding="utf-8", newline="") as handle:
                existing = list(csv.DictReader(handle))
        _write(target, PARAM_FIELDS, existing + [{key: item.get(key, "") for key in PARAM_FIELDS} for item in items])

    types_rows.extend(family_types)
    # Hand types were appended twice when the family also went through family_types.
    dedup_types = []
    seen_types = set()
    for row in types_rows:
        key = (row["parameter_id"], row["accepted_type"])
        if key in seen_types:
            continue
        seen_types.add(key)
        dedup_types.append(row)
    dedup_types.sort(key=lambda row: (row["parameter_id"], row["accepted_type"]))
    _write(OUT / "types.csv", ["parameter_id", "accepted_type"], dedup_types)

    allowed_rows = []
    for rule_id, values in sorted(allowed_map.items()):
        for value in values:
            allowed_rows.append({"parameter_id": rule_id, "value": value})
    _write(OUT / "allowed_values.csv", ["parameter_id", "value"], allowed_rows)
    _write(
        OUT / "constraints.csv",
        ["constraint_id", "left_parameter_id", "operator", "right_parameter_id", "right_literal", "family", "diagnostic"],
        _constraints(),
    )
    applicability = [
        {"parameter_id": row["parameter_id"], "family": "areas"}
        for row in rows
        if row["parameter_id"].startswith("common:series.")
    ]
    for row in family_rows.get("lines", []):
        applicability.append({"parameter_id": row["parameter_id"], "family": "areas"})
    applicability.sort(key=lambda row: (row["family"], row["parameter_id"]))
    _write(OUT / "applicability.csv", ["parameter_id", "family"], applicability)
    _write(
        OUT / "release.csv",
        ["basis_version", "echarts", "generated_by"],
        [{"basis_version": VERSION, "echarts": schema["echarts"], "generated_by": "dev/tools/build_config_basis.py"}],
    )
    counts = {}
    for path in sorted(OUT.rglob("parameters.csv")):
        with path.open(encoding="utf-8") as handle:
            counts[str(path.relative_to(OUT)).replace("\\", "/")] = sum(1 for _ in handle) - 1
    print(json.dumps({"types": len(dedup_types), "files": counts}, indent=2))


if __name__ == "__main__":
    build()
