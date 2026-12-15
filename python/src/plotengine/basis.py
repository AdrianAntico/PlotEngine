"""Configuration basis 1.0.0.

The same atomic tables the R package reads. A supplied option is flattened
once, then Polars joins, filters, and compares those rows. Scientific arrays
stay one row. A property absent from the registry is unverified: it is kept
and is not invalid. ``allow_unknown`` does not reject a native omission.
"""
from __future__ import annotations

import math
from functools import lru_cache
from pathlib import Path
from typing import Any

import polars as pl

from ._data import VIError

_VERSION = "1.0.0"
_COLUMNS = (
    "path", "supplied_type", "supplied_value", "expected", "family",
    "status", "reason", "suggestion", "parameter_id",
)


def _root() -> Path:
    """Canonical basis 1.0.0.

    An installed wheel carries the tables beside this module. A source
    checkout reads the same files from the repository ``inst/`` tree.
    """
    here = Path(__file__).resolve()
    packaged = here.parent / "basis" / _VERSION
    if (packaged / "representation.csv").is_file():
        return packaged
    if len(here.parents) > 3:
        checkout = here.parents[3] / "inst" / "config" / "basis" / _VERSION
        if (checkout / "representation.csv").is_file():
            return checkout
    raise VIError("CONFIG_BASIS: the configuration basis is not installed.")


def _read(path: Path) -> pl.DataFrame:
    return pl.read_csv(path, infer_schema_length=0)


@lru_cache(maxsize=1)
def _load() -> dict[str, pl.DataFrame]:
    root = _root()
    parts = []
    for file in sorted(root.glob("*/parameters.csv")):
        table = _read(file).with_columns(pl.lit(file.parent.name).alias("family"))
        parts.append(table)
    if not parts:
        raise VIError("CONFIG_BASIS: parameter tables are missing.")
    parameters = pl.concat(parts, how="diagonal_relaxed")
    types = _read(root / "types.csv")
    flags = types.group_by("parameter_id").agg([
        (pl.col("accepted_type") == "any").any().alias("accepts_any"),
        (pl.col("accepted_type") == "object").any().alias("accepts_object"),
        (pl.col("accepted_type") == "array").any().alias("accepts_array"),
        (pl.col("accepted_type") == "string").any().alias("accepts_string"),
        (pl.col("accepted_type") == "number").any().alias("accepts_number"),
        (pl.col("accepted_type") == "boolean").any().alias("accepts_boolean"),
        (pl.col("accepted_type") == "function").any().alias("accepts_function"),
    ])
    native = (
        parameters.filter(pl.col("default_source") == "native")
        .unique(subset=["property_path"], keep="first")
    )
    return {
        "parameters": parameters,
        "types": types,
        "allowed": _read(root / "allowed_values.csv"),
        "constraints": _read(root / "constraints.csv"),
        "applicability": _read(root / "applicability.csv"),
        "release": _read(root / "release.csv"),
        "flags": flags,
        "native": native,
        "native_validation": native.join(flags, on="parameter_id", how="left"),
    }


def representation_policy() -> pl.DataFrame:
    """Shared scientific representation limits. Cells are text, not observations."""
    return _read(_root() / "representation.csv")


def data_checks() -> pl.DataFrame:
    """Ownership of the data checks. Removed rows stay visible."""
    return _read(_root() / "data_checks.csv")


def config_parameters(family: str | None = None) -> pl.DataFrame:
    """Read-only parameter catalog. Cells are atomic strings."""
    if family is not None and (not isinstance(family, str) or not family):
        raise VIError("CONFIG_BASIS: family must be one chart family name.")
    basis = _load()
    parameters = basis["parameters"]
    if family is None:
        return parameters.sort(["family", "property_path"])
    extra = basis["applicability"].filter(pl.col("family") == family).get_column("parameter_id").to_list()
    return parameters.filter(
        pl.col("family").is_in(["common", "vi", family]) | pl.col("parameter_id").is_in(extra)
    ).sort(["family", "property_path"])


def config_parameter(parameter_id: str) -> dict[str, Any]:
    """One parameter, its types, allowed values, and constraints."""
    if not isinstance(parameter_id, str) or not parameter_id:
        raise VIError("CONFIG_BASIS: id must be one parameter id.")
    basis = _load()
    rows = basis["parameters"].filter(pl.col("parameter_id") == parameter_id)
    if rows.height == 0:
        raise VIError("CONFIG_BASIS: unknown parameter.")
    record = rows.row(0, named=True)
    record["accepted_types"] = basis["types"].filter(
        pl.col("parameter_id") == parameter_id
    ).get_column("accepted_type").to_list()
    rule = record.get("allowed_rule_id") or ""
    record["allowed_values"] = (
        basis["allowed"].filter(pl.col("parameter_id") == rule).get_column("value").to_list()
        if rule else []
    )
    record["constraints"] = basis["constraints"].filter(
        (pl.col("left_parameter_id") == parameter_id) | (pl.col("right_parameter_id") == parameter_id)
    )
    return record


def _empty() -> pl.DataFrame:
    return pl.DataFrame({name: pl.Series(name, [], dtype=pl.Utf8) for name in _COLUMNS})


def _kind(value: Any) -> str | None:
    if isinstance(value, bool):
        return "boolean"
    if isinstance(value, (int, float)):
        return "number"
    if isinstance(value, str):
        return "string"
    name = type(value).__name__
    if name == "JS":
        return "function"
    return None


_DATA_LEAVES = {"series.data", "dataset.source"}


def _is_data_leaf(path: str) -> bool:
    return bool(path) and _property(path) in _DATA_LEAVES


def _finite(value: Any) -> bool | None:
    if isinstance(value, bool):
        return None
    if isinstance(value, (int, float)):
        return math.isfinite(value)
    if isinstance(value, (list, tuple)):
        seen = False
        for item in value:
            flag = _finite(item)
            if flag is None:
                continue
            seen = True
            if not flag:
                return False
        return True if seen else None
    return None


def _hostile(value: Any) -> str:
    if isinstance(value, (pl.DataFrame, pl.Series, complex, bytes, bytearray)):
        return "this value cannot be an ECharts option"
    return ""


def _flatten(value: Any, path: str, rows: list[dict[str, Any]]) -> None:
    if value is None:
        return
    hostile = _hostile(value)
    if hostile:
        rows.append(_row(path, "hostile", "", 0, "", None, None, hostile))
        return
    if _is_data_leaf(path):
        if isinstance(value, dict):
            rows.append(_row(path, "object", "", len(value), "object", None, None, ""))
        elif isinstance(value, (list, tuple)):
            rows.append(_row(path, "array", "any", len(value), f"array({len(value)})", None, None, ""))
        else:
            kind = _kind(value) or "array"
            text = "" if value is None else str(value)
            rows.append(_row(path, kind, kind, 1, text, None, None, ""))
        return
    kind = _kind(value)
    if kind is not None:
        number = float(value) if kind == "number" and not isinstance(value, bool) else None
        text = value if isinstance(value, str) else (str(value).lower() if isinstance(value, bool) else str(value))
        rows.append(_row(path, kind, kind, 1, text, number, _finite(value), ""))
        return
    if isinstance(value, dict):
        rows.append(_row(path, "object", "", len(value), "object", None, None, ""))
        for key, child in value.items():
            if not isinstance(key, str) or not key:
                rows.append(_row(path, "hostile", "", 0, "", None, None, "option names must be nonempty strings"))
                continue
            child_path = f"{path}.{key}" if path else key
            _flatten(child, child_path, rows)
        return
    if isinstance(value, (list, tuple)):
        if value and all(item is None or isinstance(item, dict) for item in value):
            rows.append(_row(path, "array", "object", len(value), f"array({len(value)})", None, None, ""))
            for index, item in enumerate(value):
                _flatten(item, f"{path}[{index}]", rows)
            return
        # number[][] and other nested arrays stay one row. Their cells are not
        # primitive members, and this check does not treat the inner array as an object.
        if any(isinstance(item, (list, tuple)) for item in value):
            sample = next((item for item in value if item is not None), None)
            element = _kind(sample) or "object"
            rows.append(_row(path, "array", element, len(value), f"array({len(value)})", None, _finite(value), ""))
            return
        sample = next((item for item in value if item is not None), None)
        element = _kind(sample) or "object"
        rows.append(_row(
            path, "array", element, len(value), f"array({len(value)})", None, _finite(value), "",
            _member_kinds(value),
        ))
        return
    rows.append(_row(path, "hostile", "", 0, "", None, None, "this value cannot be an ECharts option"))


def _row(path, value_type, element_type, value_length, value_text, value_number, finite, hostile, member_kinds=""):
    return {
        "path": path,
        "property_path": _property(path),
        "index_key": _index_key(path),
        "value_type": value_type,
        "element_type": element_type,
        "value_length": value_length,
        "value_text": "" if value_text is None else str(value_text),
        "value_number": value_number,
        "finite": finite,
        "hostile": hostile,
        "member_kinds": member_kinds,
    }


def _member_kinds(value: list | tuple) -> str:
    """Distinct scalar kinds in one flat array. Nested arrays are not members."""
    kinds: list[str] = []
    for item in value:
        if item is None:
            continue
        kind = _kind(item) or "object"
        if kind not in kinds:
            kinds.append(kind)
    return "|".join(kinds)


def _members_ok(
    kinds: str,
    accepts_any: bool,
    accepts_string: bool,
    accepts_number: bool,
    accepts_boolean: bool,
    accepts_function: bool,
    accepts_object: bool,
) -> bool:
    if accepts_any or not kinds:
        return True
    accepted = {
        "string": accepts_string,
        "number": accepts_number,
        "boolean": accepts_boolean,
        "function": accepts_function,
        "object": accepts_object,
    }
    return all(accepted.get(kind, False) for kind in kinds.split("|"))


def _property(path: str) -> str:
    out = []
    for part in path.split("."):
        bracket = part.find("[")
        out.append(part if bracket < 0 else part[:bracket])
    return ".".join(out)


def _index_key(path: str) -> str:
    if "." not in path:
        return path
    return path.rsplit(".", 1)[0]


def config_diagnose(option: dict | None = None, *, allow_unknown: bool = True) -> pl.DataFrame:
    """Join one supplied option to the basis.

    A path the registry does not list has status ``unverified`` and an empty
    reason. ``allow_unknown`` is retained for callers and does not reject it.
    A flat array is valid when every member kind is one of the accepted
    non-array types. Empty arrays stay valid. Nested arrays are one row.
    """
    if not isinstance(allow_unknown, bool):
        raise VIError("CONFIG_BASIS: allow_unknown must be TRUE or FALSE.")
    flags = _validated_rows(option)
    if flags is None or (flags["reason"].null_count() == flags.height and flags["parameter_id"].null_count() == 0):
        return _empty()
    flags = flags.with_columns(
        pl.when(pl.col("reason") == "non-finite numbers are refused").then(pl.lit("Replace the non-finite number with a finite value."))
        .when(pl.col("reason") == "expected a single value").then(pl.lit("Supply one value."))
        .when(pl.col("reason") == "expected an option object").then(pl.lit("Supply one declared scalar or a named option object."))
        .when(pl.col("reason") == "value does not match the option schema").then(pl.lit("Supply one of the accepted types for this property."))
        .when(pl.col("reason") == "is not an allowed value").then(pl.lit("Use one of the listed allowed values."))
        .when(pl.col("reason").str.starts_with("is below")).then(pl.format("Use a value of at least {}.", pl.col("minimum")))
        .when(pl.col("reason").str.starts_with("is above")).then(pl.format("Use a value of at most {}.", pl.col("maximum")))
        .when(pl.col("parameter_id").is_null() & pl.col("reason").is_null()).then(pl.lit(
            "Unverified native property. It is not in the ECharts 6.1.0 registry and is passed through unchanged."
        ))
        .otherwise(pl.lit(""))
        .alias("suggestion")
    )
    unknown = flags.filter(pl.col("parameter_id").is_null() & pl.col("reason").is_null()).select([
        pl.col("path"),
        pl.col("value_type").alias("supplied_type"),
        pl.col("value_text").alias("supplied_value"),
        pl.lit("").alias("expected"),
        pl.lit("common").alias("family"),
        pl.lit("unverified").alias("status"),
        pl.lit("").alias("reason"),
        pl.col("suggestion"),
        pl.lit(None, dtype=pl.Utf8).alias("parameter_id"),
    ])
    refused = flags.filter(pl.col("reason").is_not_null()).select([
        pl.col("path"),
        pl.col("value_type").alias("supplied_type"),
        pl.col("value_text").alias("supplied_value"),
        pl.when(pl.col("accepted_type").fill_null("") != "").then(pl.col("accepted_type")).otherwise(pl.lit("see types")).alias("expected"),
        pl.col("family").fill_null("common"),
        pl.lit("invalid").alias("status"),
        pl.col("reason"),
        pl.col("suggestion"),
        pl.col("parameter_id"),
    ])
    out = pl.concat([refused, unknown], how="diagonal_relaxed")
    return out if out.height else _empty()


def _validated_rows(option: dict | None) -> pl.DataFrame | None:
    """Evaluate the shared rules before formatting any public diagnostics."""
    if option is None:
        option = {}
    if not isinstance(option, dict):
        raise VIError("CONFIG_BASIS: option must be a named object.")
    rows: list[dict[str, Any]] = []
    for key, value in option.items():
        _flatten(value, key, rows)
    if not rows:
        return None
    # Always inspect the current input, including hostile and non-finite values.
    # Cache only small, immutable rule inputs, never a chart or an identity.
    if len(rows) <= 32 and sum(len(row['value_text']) + len(row['path']) +
                                len(row['member_kinds']) for row in rows) <= 2048:
        key=tuple(tuple(row.items()) for row in rows)
        return _checked_small(key).clone()
    return _check_rows(rows)


@lru_cache(maxsize=32)
def _checked_small(key):
    return _check_rows([dict(pairs) for pairs in key])


def _check_rows(rows):
    basis = _load()
    supplied = pl.DataFrame(rows, schema={
        "path": pl.Utf8,
        "value_type": pl.Utf8,
        "element_type": pl.Utf8,
        "value_length": pl.Int64,
        "value_text": pl.Utf8,
        "value_number": pl.Float64,
        "finite": pl.Boolean,
        "hostile": pl.Utf8,
        "member_kinds": pl.Utf8,
        "property_path": pl.Utf8,
        "index_key": pl.Utf8,
    })
    flags = supplied.join(basis["native_validation"], on="property_path", how="left")
    flag_names = [
        "accepts_any", "accepts_object", "accepts_array", "accepts_string",
        "accepts_number", "accepts_boolean", "accepts_function",
    ]
    flags = flags.with_columns([pl.col(name).fill_null(False) for name in flag_names])
    member_rows = flags.select([
        "member_kinds", "accepts_any", "accepts_string", "accepts_number",
        "accepts_boolean", "accepts_function", "accepts_object",
    ]).iter_rows(named=True)
    flags = flags.with_columns(pl.Series("members_ok", [
        _members_ok(
            row["member_kinds"] or "",
            bool(row["accepts_any"]),
            bool(row["accepts_string"]),
            bool(row["accepts_number"]),
            bool(row["accepts_boolean"]),
            bool(row["accepts_function"]),
            bool(row["accepts_object"]),
        )
        for row in member_rows
    ]))
    flags = flags.with_columns(
        (
            pl.col("accepts_any")
            | ((pl.col("value_type") == "string") & pl.col("accepts_string"))
            | ((pl.col("value_type") == "number") & pl.col("accepts_number"))
            | ((pl.col("value_type") == "boolean") & pl.col("accepts_boolean"))
            | ((pl.col("value_type") == "function") & pl.col("accepts_function"))
            | ((pl.col("value_type") == "object") & pl.col("accepts_object"))
            | ((pl.col("value_type") == "array") & (pl.col("accepts_array") | pl.col("accepts_any")))
        ).alias("type_match")
    )
    minimum = pl.col("minimum").cast(pl.Float64, strict=False)
    maximum = pl.col("maximum").cast(pl.Float64, strict=False)
    known_row = pl.col("parameter_id").is_not_null()
    flags = flags.with_columns(pl.lit(None, dtype=pl.Utf8).alias("reason"))
    # Joined strings and broadcast literals can have different chunk boundaries.
    # Polars 1.35 can panic when masking those strings in a chained when.
    flags = flags.rechunk().with_columns(
        pl.when(pl.col("hostile") != "")
        .then(pl.col("hostile"))
        .when(pl.col("finite").eq(False))
        .then(pl.lit("non-finite numbers are refused"))
        .when(known_row & pl.col("value_type").is_in(["string", "number", "boolean"]) & (pl.col("value_length") > 1) & ~pl.col("accepts_array") & ~pl.col("accepts_any"))
        .then(pl.lit("expected a single value"))
        .when(known_row & (pl.col("value_type") == "array") & (pl.col("element_type") != "object") & ~pl.col("accepts_array") & ~pl.col("accepts_any"))
        .then(pl.lit("expected an option object"))
        .when(known_row & (pl.col("value_type") == "array") & (pl.col("element_type") == "object") & ~pl.col("accepts_array") & ~pl.col("accepts_object") & ~pl.col("accepts_any"))
        .then(pl.lit("expected an option object"))
        .when(known_row & (pl.col("value_type") == "object") & ~pl.col("accepts_object") & ~pl.col("accepts_any"))
        .then(pl.lit("value does not match the option schema"))
        .when(known_row & pl.col("value_type").is_in(["string", "number", "boolean", "function"]) & (pl.col("value_length") <= 1) & ~pl.col("type_match"))
        .then(pl.lit("value does not match the option schema"))
        .when(known_row & (pl.col("value_type") == "array") & ~pl.col("members_ok"))
        .then(pl.lit("value does not match the option schema"))
        .when(known_row & (pl.col("value_type") == "number") & (pl.col("value_length") == 1) & minimum.is_not_null() & (pl.col("value_number") < minimum))
        .then(pl.format("is below {}", pl.col("minimum")))
        .when(known_row & (pl.col("value_type") == "number") & (pl.col("value_length") == 1) & maximum.is_not_null() & (pl.col("value_number") > maximum))
        .then(pl.format("is above {}", pl.col("maximum")))
        .otherwise(pl.col("reason"))
        .alias("reason")
    )
    ruled = flags.filter(
        pl.col("reason").is_null()
        & pl.col("allowed_rule_id").is_not_null()
        & (pl.col("allowed_rule_id") != "")
        & (pl.col("value_type") == "string")
    )
    if ruled.height:
        bad = ruled.join(
            basis["allowed"],
            left_on=["allowed_rule_id", "value_text"],
            right_on=["parameter_id", "value"],
            how="anti",
        )
        if bad.height:
            flagged = bad.get_column("path").to_list()
            flags = flags.with_columns(
                pl.when(pl.col("path").is_in(flagged) & pl.col("reason").is_null())
                .then(pl.lit("is not an allowed value"))
                .otherwise(pl.col("reason"))
                .alias("reason")
            )
    flags = _constraints(flags, basis["constraints"])
    return flags


def _constraints(flags: pl.DataFrame, rules: pl.DataFrame) -> pl.DataFrame:
    if rules.height == 0 or flags.height == 0:
        return flags
    present = flags.filter(pl.col("parameter_id").is_not_null() & pl.col("reason").is_null())
    parameter_ids = set(present["parameter_id"])
    for rule in rules.iter_rows(named=True):
        if rule["left_parameter_id"] not in parameter_ids:
            continue
        left = present.filter(pl.col("parameter_id") == rule["left_parameter_id"])
        if left.height == 0:
            continue
        if rule["operator"] == "count_gte":
            limit = float(rule["right_literal"])
            hit = left.filter(pl.col("value_length") < limit)
        elif rule["operator"] in {"lte", "gte", "lt", "gt"} and rule["right_parameter_id"]:
            right = present.filter(pl.col("parameter_id") == rule["right_parameter_id"]).select([
                "index_key", pl.col("value_number").alias("right_number")
            ])
            compared = left.join(right, on="index_key", how="inner")
            op = rule["operator"]
            if op == "lte":
                hit = compared.filter(pl.col("value_number") > pl.col("right_number"))
            elif op == "lt":
                hit = compared.filter(pl.col("value_number") >= pl.col("right_number"))
            elif op == "gte":
                hit = compared.filter(pl.col("value_number") < pl.col("right_number"))
            else:
                hit = compared.filter(pl.col("value_number") <= pl.col("right_number"))
        else:
            continue
        if hit.height:
            flagged = hit.get_column("path").to_list()
            flags = flags.with_columns(
                pl.when(pl.col("path").is_in(flagged) & pl.col("reason").is_null())
                .then(pl.lit(rule["diagnostic"]))
                .otherwise(pl.col("reason"))
                .alias("reason")
            )
    return flags


def refuse(option: dict | None) -> None:
    """Refuse a supplied native option. Empty input is valid."""
    if not option:
        return
    flags = _validated_rows(option)
    if flags is None or flags["reason"].null_count() == flags.height:
        return
    bad = flags.filter(pl.col("reason") != "")
    if bad.height:
        detail = "; ".join(f"{row['path']} {row['reason']}" for row in bad.iter_rows(named=True))
        raise VIError(f"CONFIG_INVALID: {detail}")


def _summarize(value: Any) -> str:
    if value is None:
        return "null"
    if isinstance(value, dict):
        return "object(" + ", ".join(value) + ")"
    if isinstance(value, (list, tuple)):
        return f"array({len(value)})"
    if isinstance(value, bool):
        return str(value).lower()
    return str(value)


def _at(option: Any, path: str) -> Any:
    node = option
    for part in path.split("."):
        if not isinstance(node, (dict, list)):
            return None
        bracket = part.find("[")
        key = part if bracket < 0 else part[:bracket]
        index = None if bracket < 0 else int(part[bracket + 1:part.find("]")])
        if isinstance(node, dict):
            node = node.get(key)
        else:
            return None
        if index is not None:
            if isinstance(node, dict):
                node = node
            elif isinstance(node, list) and 0 <= index < len(node):
                node = node[index]
            else:
                return None
    return node


def config_inspect(chart: Any, path: str | None = None) -> pl.DataFrame:
    """Resolved fields of an existing chart. Arrays are reported by length."""
    option = getattr(chart, "_option", None)
    if option is None:
        option = chart.option if hasattr(chart, "option") else chart
    if not isinstance(option, dict):
        raise VIError("CONFIG_BASIS: inspect a chart or option object.")
    basis = _load()
    native = basis["native"]
    if path is not None:
        if not isinstance(path, str) or not path:
            raise VIError("CONFIG_BASIS: path must be one option path.")
        property_path = _property(path)
        known = native.filter(pl.col("property_path") == property_path)
        record = known.row(0, named=True) if known.height else {}
        return pl.DataFrame({
            "path": [path],
            "property_path": [property_path],
            "parameter_id": [record.get("parameter_id")],
            "resolved": [_summarize(_at(option, path))],
            "description": [record.get("description")],
        })
    rows = []
    for key, value in option.items():
        known = native.filter(pl.col("property_path") == key)
        record = known.row(0, named=True) if known.height else {}
        rows.append({
            "path": key,
            "property_path": key,
            "parameter_id": record.get("parameter_id"),
            "resolved": _summarize(value),
            "description": record.get("description"),
        })
    return pl.DataFrame(rows) if rows else pl.DataFrame({
        "path": [], "property_path": [], "parameter_id": [], "resolved": [], "description": [],
    })
