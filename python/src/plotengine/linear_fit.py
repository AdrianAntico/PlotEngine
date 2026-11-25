"""Ordinary least squares through supplied pairs.

The line is the display fit. It is not a model report and it does not
carry a standard error.
"""
from __future__ import annotations

import math

from ._data import VIError


def _pairs(x, y):
    pairs = []
    for left, right in zip(x, y):
        if left is None or right is None or isinstance(left, bool) or isinstance(right, bool):
            continue
        try:
            a = float(left)
            b = float(right)
        except (TypeError, ValueError):
            continue
        if math.isfinite(a) and math.isfinite(b):
            pairs.append((a, b))
    return pairs


def linear_fit(x, y):
    """Endpoints of the least-squares line, named OLS.

    ``x`` and ``y`` are parallel supplied values. The result is the line at
    the minimum and maximum x. The tooltip name is ``OLS``.
    """
    pairs = _pairs(x, y)
    if len(pairs) < 2:
        raise VIError("VI_FIT: supply at least two finite pairs")
    count = len(pairs)
    sum_x = sum(a for a, _ in pairs)
    sum_y = sum(b for _, b in pairs)
    sum_xx = sum(a * a for a, _ in pairs)
    sum_xy = sum(a * b for a, b in pairs)
    denom = count * sum_xx - sum_x * sum_x
    if denom == 0:
        raise VIError("VI_FIT: x has no spread")
    slope = (count * sum_xy - sum_x * sum_y) / denom
    intercept = (sum_y - slope * sum_x) / count
    xs = [a for a, _ in pairs]
    low = min(xs)
    high = max(xs)
    return {
        "name": "OLS",
        "n": count,
        "slope": float(slope),
        "intercept": float(intercept),
        "x": [float(low), float(high)],
        "y": [float(intercept + slope * low), float(intercept + slope * high)],
    }
