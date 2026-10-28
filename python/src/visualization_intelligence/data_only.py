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


def _unit_interval(value: int | float, what: str) -> None:
    if value < 0 or value > 1:
        raise VIError(f"VI_DATA_ONLY: {what} coordinates must be inside 0 to 1")


def data_only_option(data: Any, *, kind: str = "interval", label: str | None = None,
                     estimate: str | None = None, lower: str | None = None, upper: str | None = None,
                     x: str | None = None, y: str | None = None, reference: int | float | None = None,
                     title: str | None = None) -> dict:
    """Return one native option. No formatter and no renderItem are added.

    ``interval`` draws each supplied lower-to-upper segment and the supplied
    estimate. A null endpoint omits the entire segment, never a partial-bound glyph.
    A null estimate omits only that point. Endpoints are drawn in supplied order
    without sorting or inferring their statistical interpretation. All rendered
    endpoints, estimates and supplied reference participate in the x-axis domain.
    ``residuals``, ``calibration``, and ``roc`` draw the supplied coordinate
    pairs in the supplied order. Calibration and ROC coordinates must be inside
    0 to 1. ``reference``, when supplied, is an interval line at that number.
    """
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
            if kind in ("calibration", "roc"):
                _unit_interval(vx, kind)
                _unit_interval(vy, kind)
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
