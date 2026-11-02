"""One group column and one display choice. Multi-chart results reuse Display."""
from __future__ import annotations
import re
from typing import Any, Callable
import polars as pl
from ._data import VIError, frame


def _ids(levels: list[str]) -> list[str]:
    if all(re.fullmatch(r'[A-Za-z][A-Za-z0-9_-]*', level) for level in levels) and len(set(levels)) == len(levels):
        return list(levels)
    used: set[str] = set()
    out = []
    for i, level in enumerate(levels):
        stem = re.sub(r'[^A-Za-z0-9_-]', '_', level)
        if not re.match(r'[A-Za-z]', stem):
            stem = 'g_' + stem
        if not stem:
            stem = f'g_{i + 1}'
        candidate = stem
        n = 2
        while candidate in used:
            candidate = f'{stem}_{n}'
            n += 1
        used.add(candidate)
        out.append(candidate)
    return out


def _spec(display: Any) -> dict:
    if isinstance(display, str) and display:
        mode, extra = display, {}
    elif isinstance(display, dict):
        mode = display.get('type', display.get('mode'))
        if not isinstance(mode, str) or not mode:
            raise VIError('VI_DISPLAY: display requires single, grid, tabs, or sections')
        extra = {k: v for k, v in display.items() if k not in ('type', 'mode')}
    else:
        raise VIError('VI_DISPLAY: display requires single, grid, tabs, or sections')
    aliases = {'single': 'single', 'grid': 'grid', 'board': 'grid', 'tabs': 'tabs', 'sections': 'sections'}
    if mode not in aliases:
        raise VIError('VI_DISPLAY: display requires single, grid, tabs, or sections')
    allowed = {'columns', 'layout', 'widths', 'breakpoints', 'ids', 'gap', 'min_column', 'row_height', 'aspects', 'height', 'label'}
    unknown = set(extra) - allowed
    if unknown:
        raise VIError('VI_DISPLAY: unknown layout field ' + ', '.join(sorted(unknown)))
    spatial = {'columns', 'layout', 'widths', 'breakpoints', 'aspects', 'ids', 'min_column', 'row_height', 'gap'}
    if aliases[mode] != 'grid' and spatial & set(extra):
        raise VIError('VI_DISPLAY: spatial layout belongs on display type grid')
    return {'mode': aliases[mode], 'extra': extra}


def compose_groups(build: Callable, data: Any, group: str | None, display: Any, settings: dict) -> Any:
    """Return a composition, or None when the caller keeps one chart."""
    if display is None or display == 'single':
        return None
    spec = _spec(display)
    if spec['mode'] == 'single':
        return None
    if not isinstance(group, str) or not group:
        raise VIError('VI_DISPLAY: name one group column when display partitions charts')
    table = frame(data)
    if group not in table.columns:
        raise VIError('VI_DISPLAY: unknown group column ' + group)
    text = table[group].cast(pl.Utf8, strict=False)
    if table.height == 0 or text.null_count() or text.str.len_chars().min() == 0:
        raise VIError('VI_DISPLAY: group values must be present on every supplied row')
    parts = table.partition_by(group, maintain_order=True)
    if not parts:
        raise VIError('VI_DISPLAY: group has no observed levels')
    levels = [str(part[group][0]) for part in parts]
    extra = spec['extra']
    ids = list(extra['ids']) if extra.get('ids') is not None else _ids(levels)
    supplied = settings.get('title')
    charts = []
    for part, level in zip(parts, levels):
        kw = {k: v for k, v in settings.items() if k != 'group'}
        if isinstance(supplied, str) and supplied and supplied != level:
            kw['title'] = f'{supplied} — {level}'
        else:
            kw['title'] = level
        charts.append(build(part, **kw))
    from .experience import Display, Sections, Tabs
    height = extra.get('height', settings.get('height', 460))
    if spec['mode'] == 'tabs':
        return Tabs(*charts, titles=levels, height=height, label=extra.get('label') or 'Grouped views')
    if spec['mode'] == 'sections':
        return Sections(*charts, titles=levels, height=height, label=extra.get('label') or 'Grouped sections')
    placement = {k: extra[k] for k in ('layout', 'widths', 'breakpoints', 'gap', 'min_column', 'row_height', 'aspects') if k in extra}
    # Display defaults to two columns. Omit that default so an unspecified grid flows.
    placement['columns'] = extra.get('columns')
    return Display(*charts, titles=levels, ids=ids, height=height if extra.get('height') is not None else 'auto', **placement)
