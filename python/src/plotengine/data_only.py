"""Native options whose series data are the supplied numbers.

``Forest`` draws an interval with a custom ``renderItem`` painter. A consumer
that refuses executable JavaScript cannot read that option. This builder puts
the supplied endpoints, or the supplied diagnostic coordinates, on ordinary
series data. It does not estimate an interval, a residual, or a reference line.
"""
from __future__ import annotations
import math
from typing import Any
from ._data import VIError, frame, transport

_KINDS = ("interval", "residuals", "calibration", "roc")


def _number(value: Any, what: str) -> int | float | None:
    if value is None:
        return None
    if isinstance(value, bool) or not isinstance(value, (int, float)):
        raise VIError(f"VI_DATA_ONLY: {what} must be a number or null")
    if isinstance(value, float) and not math.isfinite(value):
        raise VIError("VI_NONFINITE: NaN/Infinity cannot be transported losslessly; supply explicit nulls")
    return value


def _label(value: Any) -> str:
    if value is None or isinstance(value, bool):
        raise VIError("VI_DATA_ONLY: each interval needs a text or numeric label")
    if isinstance(value, float) and not math.isfinite(value):
        raise VIError("VI_NONFINITE: NaN/Infinity cannot be transported losslessly; supply explicit nulls")
    return str(value)


def _chart_option(chart: Any) -> dict:
    # An explicit export profile, never the option used by VI's interactive runtime.
    from .core import JS
    family = (chart._recipe or {}).get("family")
    if family not in {"Bars", "Lines", "Areas", "Points", "Surface3D", "Sankey", "vi_sankey", "Forest"}:
        raise VIError("VI_DATA_ONLY: this retained chart family has no data-only export contract")
    option = chart.option

    def clean(value: Any, path: tuple = ()) -> Any:
        if isinstance(value, JS):
            raise VIError("VI_DATA_ONLY: executable content at " + ".".join(map(str, path)))
        if isinstance(value, dict):
            out = {}
            for key, item in value.items():
                here = path + (key,)
                if key in ("formatter", "valueFormatter"):
                    if isinstance(item, JS):
                        if getattr(item, "_origin", None) != "library" or "tooltip" not in path:
                            raise VIError("VI_DATA_ONLY: caller or non-tooltip callback cannot be discarded")
                    elif item is not None and not isinstance(item, str):
                        raise VIError("VI_DATA_ONLY: unsupported formatter value")
                    elif isinstance(item, str) and any(s in item.lower() for s in ("function", "javascript:", "<script")):
                        raise VIError("VI_DATA_ONLY: executable formatter text cannot be discarded")
                    # The consumer profile uses native unformatted tooltips/labels.
                    continue
                if key == "renderItem":
                    if family != "Forest" or not isinstance(item, JS) or getattr(item, "_origin", None) != "library":
                        raise VIError("VI_DATA_ONLY: unsupported custom geometry cannot be discarded")
                    continue
                out[key] = clean(item, here)
            return out
        if isinstance(value, list):
            return [clean(item, path + (i,)) for i, item in enumerate(value)]
        if isinstance(value, str) and (value.strip().startswith("function") or any(s in value.lower() for s in ("javascript:", "<script"))):
            raise VIError("VI_DATA_ONLY: executable text is not data")
        return value

    cleaned = clean(option)
    if family != "Forest":
        return cleaned
    series = option.get("series", [])
    intervals = [s for s in series if s.get("id") == "vi:interval" and s.get("type") == "custom"]
    guides = [s for s in series if s.get("id") == "vi:reference" and s.get("type") == "line"]
    if len(intervals) != 1 or len(guides) > 1 or len(series) != len(intervals) + len(guides):
        raise VIError("VI_DATA_ONLY: unsupported Forest layers; export explicit prepared intervals")
    mapping = chart._recipe["mapping"]
    table = chart.data()
    columns = [mapping[n] for n in ("estimate", "label", "lower", "upper")]
    supplied, _ = transport(table, columns)
    expected = [list(row) for row in zip(*(supplied[n] for n in columns))]
    actual = [row.get("value") if isinstance(row, dict) else row for row in intervals[0].get("data", [])]
    if any(row[:4] != wanted for row, wanted in zip(actual, expected)) or len(actual) != len(expected):
        raise VIError("VI_DATA_ONLY: native Forest data differ from retained inputs; export explicit prepared intervals")
    reference = None
    if guides:
        marks = (guides[0].get("markLine") or {}).get("data", [])
        if len(marks) != 1 or "xAxis" not in marks[0]:
            raise VIError("VI_DATA_ONLY: unsupported Forest reference geometry")
        reference = marks[0]["xAxis"]
    out = data_only_option(table, label=mapping["label"], estimate=mapping["estimate"],
                           lower=mapping["lower"], upper=mapping["upper"], reference=reference)
    if "title" in cleaned:
        out["title"] = cleaned["title"]
    return clean(out)


def data_only_option(data: Any, *, kind: str = "interval", label: str | None = None,
                     estimate: str | None = None, lower: str | None = None, upper: str | None = None,
                     x: str | None = None, y: str | None = None, reference: int | float | None = None,
                     title: str | None = None) -> dict:
    """Return one native option. No formatter and no renderItem are added.

    A retained Chart may be supplied instead of a table. Supported Cartesian,
    Surface3D and Sankey options retain their native data/mappings. Forest uses
    the existing native lines/scatter interval representation and current
    supplied reference. This explicit consumer profile omits package tooltip
    callbacks and declarative text formatters; caller callbacks refuse. It does
    not modify the ordinary interactive chart or promise identical appearance.

    ``interval`` draws each supplied lower-to-upper segment and the supplied
    estimate. A null endpoint omits the entire segment, never a partial-bound glyph.
    A null estimate omits only that point. Endpoints are drawn in supplied order
    without sorting or inferring their statistical interpretation. All rendered
    endpoints, estimates and supplied reference participate in the x-axis domain.
    ``residuals``, ``calibration``, and ``roc`` draw the supplied coordinate
    pairs in the supplied order. Calibration and ROC coordinates are not
    forced into 0 to 1. ``reference``, when supplied, is an interval line at that number.
    """
    from .core import Chart
    if isinstance(data, Chart):
        if kind != "interval" or any(v is not None for v in (label, estimate, lower, upper, x, y, reference, title)):
            raise VIError("VI_DATA_ONLY: chart export takes its retained mappings; do not supply table-role arguments")
        return _chart_option(data)
    if kind not in _KINDS:
        raise VIError("VI_DATA_ONLY: kind must be interval, residuals, calibration, or roc")
    if kind != "interval" and reference is not None:
        raise VIError("VI_DATA_ONLY: a reference is only drawn for a supplied interval")
    if reference is not None:
        numbered = _number(reference, "reference")
        if numbered is None:
            raise VIError("VI_DATA_ONLY: reference must be a number")
        reference = numbered
    if title is not None and not isinstance(title, str):
        raise VIError("VI_DATA_ONLY: title must be text")
    table = frame(data)
    if kind == "interval":
        if not all(isinstance(name, str) and name for name in (label, estimate, lower, upper)):
            raise VIError("VI_DATA_ONLY: interval requires label, estimate, lower, and upper")
        source, _schema = transport(table, [label, estimate, lower, upper])
        labels = [_label(value) for value in source[label]]
        if len(set(labels)) != len(labels):
            raise VIError("VI_DATA_ONLY: duplicate labels would stack distinct intervals")
        segments = []
        points = []
        extent = []
        for name, est, lo, hi in zip(labels, source[estimate], source[lower], source[upper]):
            lo = _number(lo, "lower")
            hi = _number(hi, "upper")
            est = _number(est, "estimate")
            if lo is not None and hi is not None:
                segments.append(dict(coords=[[lo, name], [hi, name]]))
                extent.extend((lo, hi))
            if est is not None:
                points.append([est, name])
                extent.append(est)
        if reference is not None:
            extent.append(reference)
        axis = dict(type="value")
        if extent:
            # Native lines-series coordinates do not contribute an axis extent.
            # Supply the represented domain without changing any data coordinate.
            axis.update(min=min(extent), max=max(extent))
        option = dict(
            grid=dict(left=100, right=40, bottom=48, top=72, containLabel=True),
            legend=dict(show=True, top=32),
            xAxis=[axis],
            yAxis=[dict(type="category", data=labels)],
            tooltip=dict(trigger="item"),
            series=[
                dict(id="vi:supplied-interval", name="Supplied interval", type="lines",
                     coordinateSystem="cartesian2d", symbol="none", polyline=False,
                     data=segments, lineStyle=dict(width=2, color="#2563eb", curveness=0)),
                dict(id="vi:supplied-estimate", name="Supplied estimate", type="scatter",
                     data=points, symbolSize=8, itemStyle=dict(color="#2563eb")),
            ],
        )
        if reference is not None:
            option["series"].append(dict(
                id="vi:supplied-reference", name="Supplied reference", type="line", data=[],
                markLine=dict(silent=True, symbol="none", label=dict(show=False),
                              data=[dict(xAxis=reference)], lineStyle=dict(type="dashed", color="#64748b")),
            ))
    else:
        if not all(isinstance(name, str) and name for name in (x, y)):
            raise VIError("VI_DATA_ONLY: diagnostic requires x and y")
        source, _schema = transport(table, [x, y])
        pairs = []
        for vx, vy in zip(source[x], source[y]):
            vx = _number(vx, "x")
            vy = _number(vy, "y")
            if vx is None or vy is None:
                raise VIError("VI_DATA_ONLY: diagnostic coordinates must both be numbers")
            pairs.append([vx, vy])
        option = dict(
            grid=dict(left=70, right=40, bottom=48, top=72, containLabel=True),
            legend=dict(show=True, top=32),
            xAxis=[dict(type="value")],
            yAxis=[dict(type="value")],
            tooltip=dict(trigger="item"),
            series=[dict(id="vi:supplied-diagnostic", name=f"Supplied {kind}", type="scatter",
                         data=pairs, symbolSize=8, itemStyle=dict(color="#2563eb"))],
        )
    if title:
        option["title"] = dict(text=title)
    return option
