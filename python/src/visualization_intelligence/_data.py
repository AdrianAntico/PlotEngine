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
        raise VIError("VI_LAZY: call vi.materialize(lazy_frame) explicitly")
    if isinstance(data, pl.DataFrame):
        return data.clone()  # Shared immutable buffers; caller owns its frame.
    if type(data).__module__.split('.')[0] == 'pandas':
        try:
            return pl.from_pandas(data, include_index=False, nan_to_null=False)
        except Exception as e:
            raise VIError("VI_PANDAS: lossless boundary conversion failed; install the pandas extra") from e
    raise TypeError("VI_DATA: supply a Polars DataFrame or optional Pandas DataFrame")

def columns(data: pl.DataFrame, names: list[str]) -> None:
    missing = set(names) - set(data.columns)
    if missing:
        raise VIError(f"VI_MAPPING: missing columns {sorted(missing)}")

def scalar(value: Any, *, text: bool = False) -> Any:
    if value is None or isinstance(value, (str, bool)):
        return value
    if isinstance(value, int):
        if not text and abs(value) > 2**53 - 1:
            raise VIError("VI_INTEGER: value exceeds JavaScript safe integers; use an explicit string identity/category")
        return str(value) if text else value
    if isinstance(value, float):
        if not math.isfinite(value):
            raise VIError("VI_NONFINITE: NaN/Infinity cannot be transported losslessly; supply explicit nulls")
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

def transport(data: pl.DataFrame, names: list[str], text: set[str] | None = None) -> tuple[dict, dict]:
    """Serialize mapped columns only, exactly once; column arrays, never row objects."""
    names = list(dict.fromkeys(names)); columns(data, names); text = text or set()
    source, schema = {}, {}
    for n in names:
        s = data[n]; schema[n] = str(s.dtype)
        if isinstance(s.dtype, (pl.Datetime, pl.Duration)):
            if isinstance(s.dtype, pl.Duration):
                raise VIError("VI_DURATION: map an explicit supplied numeric or string duration")
            # Polars string rendering retains nanoseconds and zone offsets; Python
            # datetime conversion would silently truncate submicrosecond values.
            source[n] = s.cast(pl.String).to_list()
        else:
            source[n] = [scalar(v, text=n in text) for v in s.to_list()]
    return source, schema

def identity(data: pl.DataFrame, names: list[str], kind: str = 'node') -> list[str]:
    """Portable v1 textual identity subset matches R character keys byte for byte.

    Numeric/temporal identities must be explicitly cast to String until a shared
    cross-language numeric identity contract exists. No invented Python key type.
    """
    columns(data, names)
    if not names or any(data[n].dtype not in (pl.String, pl.Categorical, pl.Enum) and not isinstance(data[n].dtype, (pl.Categorical, pl.Enum)) for n in names):
        raise VIError("VI_IDENTITY: use explicit String/categorical identity columns for portable R/Python linking")
    cols = [data[n].cast(pl.String).to_list() for n in names]
    def part(v):
        t = 'character:character'; v = 'M' if v is None else 'V' + v
        return f'{len(t.encode())}:{t}{len(v.encode())}:{v}'
    return [kind + ':' + ''.join(part(v) for v in row) for row in zip(*cols)]

def encode_frame(data: pl.DataFrame) -> str:
    b = BytesIO(); data.write_ipc(b, compression='zstd')
    return base64.b64encode(b.getvalue()).decode('ascii')

def decode_frame(value: str) -> pl.DataFrame:
    return pl.read_ipc(BytesIO(base64.b64decode(value, validate=True)))
