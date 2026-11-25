"""Gaussian density curves for supplied values.

One curve per group, on a shared grid. The curves are display geometry.
They are not a tested density estimate and they do not drop a finite value.
"""
from __future__ import annotations

import math

import polars as pl

from ._data import VIError


def _finite(value):
    if value is None or isinstance(value, bool):
        return None
    try:
        number = float(value)
    except (TypeError, ValueError):
        return None
    if not math.isfinite(number):
        return None
    return number


def _bandwidth(values):
    count = len(values)
    if count < 2:
        return 1.0
    mean = sum(values) / count
    variance = sum((item - mean) ** 2 for item in values) / (count - 1)
    deviation = math.sqrt(variance) if variance > 0 else 0.0
    ordered = sorted(values)
    quartile_low = ordered[int(0.25 * (count - 1))]
    quartile_high = ordered[int(0.75 * (count - 1))]
    iqr = quartile_high - quartile_low
    scale = min(item for item in (deviation, iqr / 1.34) if item > 0) if any(item > 0 for item in (deviation, iqr / 1.34)) else 0.0
    if scale == 0:
        return 1.0
    return 0.9 * scale * count ** (-0.2)


def density_curves(values, group=None, points: int = 48):
    """Density height on a shared grid. ``group`` stacks one curve per level.

    The grid runs from the lowest supplied value to the highest. A missing
    group is one curve named ``all``.
    """
    if isinstance(points, bool) or not isinstance(points, int) or not 8 <= points <= 128:
        raise VIError("VI_DENSITY: points must be an integer from 8 to 128")
    rows = []
    labels = group if group is not None else [None] * len(list(values))
    for value, label in zip(values, labels):
        number = _finite(value)
        if number is None:
            continue
        rows.append((number, "all" if label is None else str(label)))
    if len(rows) < 2:
        raise VIError("VI_DENSITY: supply at least two finite values")
    low = min(item[0] for item in rows)
    high = max(item[0] for item in rows)
    if high == low:
        high = low + 1.0
    step = (high - low) / (points - 1)
    grid = [low + index * step for index in range(points)]
    levels = []
    for _, label in rows:
        if label not in levels:
            levels.append(label)
    out_x = []
    out_y = []
    out_group = []
    for label in levels:
        sample = [value for value, name in rows if name == label]
        width = _bandwidth(sample)
        scale = 1.0 / (len(sample) * width * math.sqrt(2.0 * math.pi))
        for point in grid:
            height = 0.0
            for value in sample:
                distance = (point - value) / width
                height += math.exp(-0.5 * distance * distance)
            out_x.append(float(point))
            out_y.append(float(scale * height))
            out_group.append(label)
    return pl.DataFrame({"x": out_x, "density": out_y, "group": out_group})
