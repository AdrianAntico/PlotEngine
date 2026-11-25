"""Equal-width bin counts for a supplied numeric column.

``Histogram`` draws bins it is given. This function is the binning step.
It does not density-normalize and it does not drop a finite value.
"""
from __future__ import annotations

import math

import polars as pl

from ._data import VIError


def histogram_bins(values, bins: int = 10):
    """Return lower, upper, and count for equal-width bins.

    The last bin includes the maximum. Every other bin is ``[lower, upper)``.
    A single distinct value becomes one bin of width 1.
    """
    if isinstance(bins, bool) or not isinstance(bins, int) or not 1 <= bins <= 200:
        raise VIError("VI_HISTOGRAM: bins must be an integer from 1 to 200")
    finite = []
    for item in values:
        if item is None or isinstance(item, bool):
            continue
        try:
            number = float(item)
        except (TypeError, ValueError):
            continue
        if math.isfinite(number):
            finite.append(number)
    if not finite:
        raise VIError("VI_HISTOGRAM: supply at least one finite value")
    lo = min(finite)
    hi = max(finite)
    if lo == hi:
        return pl.DataFrame({
            "lower": [lo],
            "upper": [lo + 1.0],
            "count": [len(finite)],
            "closure": ["[]"],
        })
    width = (hi - lo) / bins
    lower = [lo + index * width for index in range(bins)]
    upper = [lo + (index + 1) * width for index in range(bins)]
    upper[-1] = hi
    counts = [0] * bins
    for number in finite:
        if number == hi:
            index = bins - 1
        else:
            index = int((number - lo) / width)
            if index < 0:
                index = 0
            elif index >= bins:
                index = bins - 1
        counts[index] += 1
    closure = ["[)" if index < bins - 1 else "[]" for index in range(bins)]
    return pl.DataFrame({"lower": lower, "upper": upper, "count": counts, "closure": closure})
