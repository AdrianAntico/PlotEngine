"""Structural boundaries and lossless transport. No analytical validation."""
from __future__ import annotations
import base64
from datetime import date, datetime
from decimal import Decimal
from io import BytesIO
import math
from typing import Any
import polars as pl

class VIError(ValueError):
    """Unsupported structure or transport; supplied estimates are not assessed."""

def materialize(data: pl.LazyFrame) -> pl.DataFrame:
    """Explicitly execute a lazy plan, once, using Polars' normal collect semantics."""
    if not isinstance(data, pl.LazyFrame):
        raise TypeError("materialize requires a Polars LazyFrame")
    return data.collect()

def frame(data: Any) -> pl.DataFrame:
    if isinstance(data, pl.LazyFrame):
        raise VIError("VI_LAZY: A lazy query has no rows yet. Pass lazy_frame.collect() to the chart.")
    if isinstance(data, pl.DataFrame):
        return data.clone()  # Shared immutable buffers; caller owns its frame.
    if type(data).__module__.split('.')[0] == 'pandas':
        try:
            return pl.from_pandas(data, include_index=False, nan_to_null=False)
        except Exception as e:
            raise VIError("VI_PANDAS: lossless boundary conversion failed; convert to a Polars DataFrame with pl.from_pandas(data) and install pyarrow if needed") from e
    raise TypeError("VI_DATA: supply a Polars DataFrame or optional Pandas DataFrame")

def columns(data: pl.DataFrame, names: list[str]) -> None:
    missing = set(names) - set(data.columns)
    if missing:
        available = ", ".join(data.columns[:12]) or "(none)"
        raise VIError(f"VI_MAPPING: missing columns {sorted(missing)}. "
                      f"Check spelling and case against data.columns. Available columns: {available}")

def scalar(value: Any, *, text: bool = False) -> Any:
    if value is None or isinstance(value, (str, bool)):
        return value
    if isinstance(value, int):
        if not text and abs(value) > 2**53 - 1:
            raise VIError("VI_INTEGER: value exceeds JavaScript safe integers; use an explicit string identity/category")
        return str(value) if text else value
    if isinstance(value, float):
        # Nonfinite observations are not interchangeable with intentional gaps.
        if not math.isfinite(value):raise VIError("VI_NONFINITE: NaN/Inf cannot be rendered; supply None for an intentional missing observation or prepare a finite value upstream")
        return value
    if isinstance(value, Decimal):
        if text:
            return str(value)
        out = float(value)
        if not math.isfinite(out) or Decimal.from_float(out) != value:
            raise VIError("VI_DECIMAL: not exactly representable as binary64; supply an explicit string category or upstream numeric conversion")
        return out
    if isinstance(value, (date, datetime)):
        return value.isoformat()
    raise VIError(f"VI_TYPE: unsupported transport type {type(value).__name__}")

def _wire_datetimes(series: pl.Series) -> list:
    """ISO-8601 text for transmission. The series itself is not rewritten.

    Timezone-aware values are spelled in UTC with a Z suffix, keeping every
    fractional digit Polars stored. Naive values keep their wall time and gain
    no zone. R POSIXct uses the same T/Z spelling at microsecond resolution
    because that is the stored type.
    """
    zone = getattr(series.dtype, "time_zone", None)
    shown = series.dt.convert_time_zone("UTC") if zone else series
    out = []
    for item in shown.cast(pl.String).to_list():
        if item is None:
            out.append(None)
            continue
        text = item.replace(" ", "T", 1)
        if zone:
            for token in ("+00:00", "+0000", "Z"):
                if text.endswith(token):
                    text = text[: -len(token)]
                    break
            out.append(text + "Z")
        else:
            out.append(text)
    return out


def transport(data: pl.DataFrame, names: list[str], text: set[str] | None = None) -> tuple[dict, dict]:
    """Serialize mapped columns only, exactly once; column arrays, never row objects."""
    names = list(dict.fromkeys(names)); columns(data, names); text = text or set()
    source, schema = {}, {}
    for n in names:
        s = data[n]; schema[n] = str(s.dtype)
        if isinstance(s.dtype, (pl.Datetime, pl.Duration)):
            if isinstance(s.dtype, pl.Duration):
                raise VIError("VI_DURATION: map an explicit supplied numeric or string duration")
            source[n] = _wire_datetimes(s)
        else:
            source[n] = [scalar(v, text=n in text) for v in s.to_list()]
    return source, schema

def identity(data: pl.DataFrame, names: list[str], kind: str = 'node') -> list[str]:
    """Existing R length-prefixed identity contract, portable primitive subset.

    Int32 maps to R integer; safe Int64/Float64 map to R double/numeric.
    Strings/categories and booleans match their existing R primitive encodings.
    Temporal/composite object types require explicit String identities for now.
    """
    columns(data, names)
    if not names:raise VIError('VI_IDENTITY: at least one identity column required')
    fields=[]
    def hexfloat(v):
        value=float(v)
        if not math.isfinite(value):raise VIError('VI_IDENTITY: finite or null numeric identity required')
        if value==0:value=0.0
        mant,exp=value.hex().split('p');mant=mant.rstrip('0').rstrip('.') if '.' in mant else mant
        return mant+'p'+exp
    for n in names:
        s=data[n];dtype=s.dtype
        if dtype==pl.String or isinstance(dtype,(pl.Categorical,pl.Enum)) or dtype==pl.Categorical:
            t='character:character' if dtype==pl.String else 'integer:factor';values=s.cast(pl.String).to_list()
        elif dtype==pl.Boolean:
            t='logical:logical';values=[None if v is None else 'TRUE' if v else 'FALSE' for v in s.to_list()]
        elif dtype.is_integer() or dtype.is_float():
            t='integer:integer' if dtype in (pl.Int8,pl.Int16,pl.Int32,pl.UInt8,pl.UInt16) else 'double:numeric'
            values=[None if v is None else hexfloat(scalar(v)) for v in s.to_list()]
        else:raise VIError('VI_IDENTITY: unsupported key type; use explicit String identities')
        fields.append([f'{len(t.encode())}:{t}'+f'{len(value.encode())}:{value}' for v in values for value in ['M' if v is None else 'V'+v]])
    return [kind+':' + ''.join(row) for row in zip(*fields)]

def encode_frame(data: pl.DataFrame) -> str:
    b = BytesIO(); data.write_ipc(b, compression='zstd')
    return base64.b64encode(b.getvalue()).decode('ascii')

def decode_frame(value: str) -> pl.DataFrame:
    return pl.read_ipc(BytesIO(base64.b64decode(value, validate=True)))
