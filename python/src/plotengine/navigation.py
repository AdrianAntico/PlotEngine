"""Display-only Cartesian navigation on ECharts dataZoom.

filterMode "none" changes the visible window and leaves every supplied row in place.
"""
from __future__ import annotations
import math
from copy import deepcopy
from typing import Any
from ._data import VIError


def zoom_mode(zoom: Any) -> str:
    """Resolve the public zoom switch to x, y, both, or none."""
    if zoom is True or zoom == 'x': return 'x'
    if zoom is False or zoom == 'none': return 'none'
    if zoom == 'y': return 'y'
    if zoom == 'both': return 'both'
    if isinstance(zoom, (list, tuple)) and not isinstance(zoom, str):
        names=set(zoom)
        if names and names <= {'x', 'y'}:
            if names == {'x', 'y'}: return 'both'
            return 'x' if 'x' in names else 'y'
    raise VIError('VI_ZOOM: use True, False, "x", "y", "both", or "none"')


def validate_zoom(zoom: Any) -> None:
    zoom_mode(zoom)


def _hex_alpha(color: str, alpha: float) -> str:
    if not isinstance(color, str) or not color.startswith('#') or len(color) != 7: return '#2458A6'
    try: r, g, b = int(color[1:3], 16), int(color[3:5], 16), int(color[5:7], 16)
    except ValueError: return '#2458A6'
    return f'rgba({r},{g},{b},{alpha:.2f})'


def tone_of(option: dict) -> dict:
    paper=option.get('backgroundColor')
    if not isinstance(paper, str) or not paper: paper='#F5F8FC'
    ink=(option.get('textStyle') or {}).get('color') if isinstance(option.get('textStyle'), dict) else None
    if not isinstance(ink, str) or not ink: ink='#172D4A'
    color=option.get('color') or ['#2458A6']
    accent=color[0] if isinstance(color, list) and color else color
    if isinstance(accent, dict):
        stops=accent.get('colorStops') or []
        accent=stops[0].get('color') if stops else None
    if not isinstance(accent, str) or not accent.startswith('#'): accent='#2458A6'
    return dict(paper=paper, ink=ink, accent=accent)


def paint_one(slider: dict, tone: dict) -> dict:
    if slider.get('type') != 'slider' or slider.get('filterMode') != 'none': return slider
    accent=tone['accent']
    slider=dict(slider)
    slider.update(
        backgroundColor='transparent', borderColor=accent, fillerColor=_hex_alpha(accent, 0.24),
        dataBackground=dict(lineStyle=dict(color=accent, width=1), areaStyle=dict(color=_hex_alpha(accent, 0.12))),
        selectedDataBackground=dict(lineStyle=dict(color=accent, width=1.5), areaStyle=dict(color=_hex_alpha(accent, 0.22))),
        handleStyle=dict(color=tone['paper'], borderColor=accent, borderWidth=1),
        moveHandleStyle=dict(color=accent), textStyle=dict(color=tone['ink'], fontSize=11), brushSelect=False)
    return slider


def paint_sliders(option: dict) -> dict:
    """Restyle generated sliders from the current theme. Native overlay still wins."""
    tone=tone_of(option)
    def walk(zooms):
        if not isinstance(zooms, list): return zooms
        return [paint_one(z, tone) if isinstance(z, dict) else z for z in zooms]
    if isinstance(option.get('dataZoom'), list): option['dataZoom']=walk(option['dataZoom'])
    for branch in option.get('media') or []:
        opt=branch.get('option') if isinstance(branch, dict) else None
        if isinstance(opt, dict) and isinstance(opt.get('dataZoom'), list): opt['dataZoom']=walk(opt['dataZoom'])
    return option


def nav_pair(axis: str, *, start: float = 0, end: float = 100, ident: str | None = None, tone: dict | None = None) -> list:
    """One inside zoom and one external slider for a single axis. No data filter."""
    index=axis+'AxisIndex'
    inside=dict(type='inside', filterMode='none', start=start, end=end)
    slider=dict(type='slider', filterMode='none', start=start, end=end)
    inside[index]=0
    slider[index]=0
    if axis == 'x': slider.update(height=22, bottom=12)
    else: slider.update(width=22, right=8, top=72, bottom=36, orient='vertical')
    if ident:
        inside['id']=ident+'-inside'
        slider['id']=ident+'-slider'
    if tone: slider=paint_one(slider, tone)
    return [inside, slider]


def category_zoom(zoom: Any, option: dict | None, recipe: dict | None) -> Any:
    """True follows the category axis. A literal ``x`` stays on the x axis."""
    if zoom is not True:
        return zoom
    if ((recipe or {}).get("args") or {}).get("orientation") == "horizontal":
        return "y"
    y_axis = (option or {}).get("yAxis")
    x_axis = (option or {}).get("xAxis")
    if isinstance(y_axis, list):
        y_axis = y_axis[0] if y_axis else None
    if isinstance(x_axis, list):
        x_axis = x_axis[0] if x_axis else None
    if isinstance(y_axis, dict) and y_axis.get("type") == "category" and isinstance(x_axis, dict) and x_axis.get("type") == "value":
        return "y"
    return zoom


def explicit_datazoom(zoom: Any) -> list:
    """Public zoom switch. True and "x" keep the existing horizontal pair, without new ids."""
    mode=zoom_mode(zoom)
    if mode == 'none': return []
    parts=[]
    if mode in ('x', 'both'):
        parts += [dict(type='inside', filterMode='none', xAxisIndex=0),
                  dict(type='slider', filterMode='none', xAxisIndex=0, height=22, bottom=12)]
    if mode in ('y', 'both'):
        parts += nav_pair('y', ident='vi-nav-y')
    return parts


def targets(component: dict, axis: str) -> bool:
    if not isinstance(component, dict): return False
    key=axis+'AxisIndex'
    other='yAxisIndex' if axis == 'x' else 'xAxisIndex'
    if key not in component: return False
    return component.get(other) in (None, 'none')


def value_band(values) -> dict:
    """Whether a value axis is a thin band worth opening on the first call."""
    nums=[]
    for value in values:
        if isinstance(value, bool) or not isinstance(value, (int, float)) or not math.isfinite(value): continue
        nums.append(float(value))
    if len(nums) < 8: return dict(on=False, reason='fewer than 8 finite observations')
    lo, hi = min(nums), max(nums)
    span=hi-lo
    if span == 0: return dict(on=False, reason='value axis has no range to explore')
    if lo < 0 < hi:
        smaller=min(abs(lo), abs(hi))
        if smaller / span < 0.10: return dict(on=True, reason='one sign is a thin tail of a wide range')
        return dict(on=False, reason='mixed signs fill both sides of zero')
    if lo == 0 or hi == 0: return dict(on=False, reason='range includes zero')
    peak=max(abs(lo), abs(hi))
    if peak <= 0: return dict(on=False, reason='value axis has no range to explore')
    if span / peak < 0.25: return dict(on=True, reason='values occupy a thin band')
    return dict(on=False, reason='value range fills the axis')


def hold_slider_room(option: dict, native: dict | None) -> dict:
    """Keep a shown horizontal slider from covering the plot. Theme colors stay put."""
    if not isinstance(option, dict): return option
    zooms=option.get('dataZoom') or []
    shown=any(
        isinstance(z, dict) and z.get('type')=='slider' and z.get('filterMode')=='none'
        and z.get('show') is not False and z.get('disabled') is not True
        and z.get('xAxisIndex') is not None and z.get('yAxisIndex') in (None, 'none')
        for z in zooms)
    if not shown: return option
    native=native or {}
    native_grid=native.get('grid') if isinstance(native.get('grid'), dict) else {}
    grid=option.get('grid')
    if 'bottom' not in native_grid and isinstance(grid, dict):
        bottom=grid.get('bottom')
        if isinstance(bottom, (int, float)) and not isinstance(bottom, bool) and bottom < 96:
            grid['bottom']=96
    if 'media' not in native:
        for branch in option.get('media') or []:
            opt=branch.get('option') if isinstance(branch, dict) else None
            media_grid=opt.get('grid') if isinstance(opt, dict) else None
            if not isinstance(media_grid, dict) or 'bottom' in native_grid: continue
            bottom=media_grid.get('bottom')
            if isinstance(bottom, (int, float)) and not isinstance(bottom, bool) and bottom < 96:
                media_grid['bottom']=96
    return option


def reserve_slider(option: dict, axis: str, native: dict | None) -> None:
    grid=option.get('grid')
    if not isinstance(grid, dict): return
    native_grid=(native or {}).get('grid') if isinstance((native or {}).get('grid'), dict) else {}
    if axis == 'y':
        if 'right' in native_grid: return
        current=grid.get('right')
        if isinstance(current, bool) or not isinstance(current, (int, float)) or current < 56: grid['right']=56
    else:
        if 'bottom' in native_grid: return
        current=grid.get('bottom')
        if isinstance(current, bool) or not isinstance(current, (int, float)) or current < 96: grid['bottom']=96


def candle_window(option: dict, native: dict | None, settings: dict | None, selected: dict | None) -> dict:
    """Horizontal navigator for a dense candle series, then a thin value band.

    Spacing is 18. Lines stay at 4 and bars stay at 24 in their own path.
    The window does not drop rows or invent periods.
    """
    native=native or {}
    settings=settings or {}
    if (selected or {}).get('interaction')=='quiet': return option
    if native.get('dataZoom') is not None or native.get('media') is not None: return option
    if settings.get('zoom') is not None: return option
    series=[s for s in option.get('series') or [] if isinstance(s, dict) and s.get('type')=='candlestick']
    if not series: return option
    rows=max((len(s.get('data') or []) for s in series), default=0)
    spacing=18
    threshold=rows*spacing+140
    if threshold>280+spacing:
        axis='xAxisIndex'
        zoom=[dict(id='vi-adaptive-inside', type='inside', filterMode='none', disabled=True, **{axis:0}),
              dict(id='vi-adaptive-slider', type='slider', filterMode='none', disabled=True, show=False, height=22, bottom=12, **{axis:0})]
        option=dict(option)
        option['dataZoom']=list(option.get('dataZoom') or [])+zoom
        media=[]
        base_grid=option.get('grid') if isinstance(option.get('grid'), dict) else {}
        native_grid=native.get('grid') if isinstance(native.get('grid'), dict) else {}
        x_axis=option.get('xAxis') if isinstance(option.get('xAxis'), dict) else {}
        rotate=(x_axis.get('axisLabel') or {}).get('rotate') if isinstance(x_axis.get('axisLabel'), dict) else None
        rotated=isinstance(rotate, (int, float)) and not isinstance(rotate, bool) and rotate != 0
        for active, query in ((True, dict(maxWidth=threshold)), (False, dict(minWidth=threshold+1))):
            patch=dict(dataZoom=[dict(z, disabled=False if z.get('type')=='inside' else not active, **({'show': active} if z.get('type')=='slider' else {})) for z in zoom])
            if 'bottom' not in native_grid:
                if active:
                    patch['grid']=dict(bottom=120 if rotated else 96)
                else:
                    rest=base_grid.get('bottom', 56)
                    if rotated and isinstance(rest, (int, float)) and not isinstance(rest, bool) and rest < 108:
                        rest=108
                    patch['grid']=dict(bottom=rest)
            if 'dataZoom' not in ((native.get('toolbox') or {}).get('feature') or {}):
                patch['toolbox']=dict(feature=dict(dataZoom=dict(show=active, title=dict(zoom='Select range', back='Previous range'), filterMode='none', yAxisIndex='none')))
            media.append(dict(query=query, option=patch))
        option['media']=list(option.get('media') or [])+media
    if settings.get('ylim') is not None or rows<8: return option
    node=option.get('yAxis')
    if isinstance(node, list): node=node[0] if node else None
    if not isinstance(node, dict) or node.get('type') not in (None, 'value'): return option
    if node.get('min') is not None or node.get('max') is not None: return option
    native_axis=native.get('yAxis')
    if isinstance(native_axis, list): native_axis=native_axis[0] if native_axis else None
    if isinstance(native_axis, dict) and (native_axis.get('min') is not None or native_axis.get('max') is not None): return option
    values=[]
    for item in series:
        for row in item.get('data') or []:
            if isinstance(row, (list, tuple)): values.extend(row)
    band=value_band(values)
    if not band['on']: return option
    return attach_value_navigator(option, 'y', native)


def attach_value_navigator(option: dict, axis: str, native: dict | None) -> dict:
    """Add a value-axis navigator and keep it inside any width query that replaces dataZoom."""
    parts=nav_pair(axis, ident='vi-nav-'+axis, tone=tone_of(option))
    existing={z.get('id') for z in option.get('dataZoom') or [] if isinstance(z, dict)}
    parts=[part for part in parts if part.get('id') not in existing]
    if not parts:
        return option
    option['dataZoom']=list(option.get('dataZoom') or [])+parts
    other_axis='x' if axis == 'y' else 'y'
    shares=any(isinstance(z, dict) and targets(z, other_axis) for z in option['dataZoom'])
    for branch in option.get('media') or []:
        opt=branch.get('option') if isinstance(branch, dict) else None
        dz=opt.get('dataZoom') if isinstance(opt, dict) else None
        if isinstance(dz, list) and any(isinstance(z, dict) and str(z.get('id', '')).startswith('vi-adaptive-') for z in dz):
            opt['dataZoom']=list(dz)+[dict(z) for z in parts]
            grid=opt.get('grid')
            if axis == 'y' and isinstance(grid, dict):
                current=grid.get('right')
                if isinstance(current, bool) or not isinstance(current, (int, float)) or current < 56: grid['right']=56
            feat=((opt.get('toolbox') or {}).get('feature') or {}).get('dataZoom')
            if isinstance(feat, dict) and shares:
                feat.pop('xAxisIndex', None); feat.pop('yAxisIndex', None)
    for branch in option.get('media') or []:
        opt=branch.get('option') if isinstance(branch, dict) else None
        grid=opt.get('grid') if isinstance(opt, dict) else None
        if axis == 'y' and isinstance(grid, dict):
            current=grid.get('right')
            if isinstance(current, (int, float)) and not isinstance(current, bool) and current < 56: grid['right']=56
    reserve_slider(option, axis, native)
    feature=option.setdefault('toolbox', {}).setdefault('feature', {})
    feature.setdefault('restore', dict(title='Reset view'))
    native_feature=((native or {}).get('toolbox') or {}).get('feature') or {}
    if 'dataZoom' not in native_feature:
        brush=feature.get('dataZoom')
        if not isinstance(brush, dict):
            brush=dict(title=dict(zoom='Select range', back='Previous range'), filterMode='none')
        else:
            brush=dict(brush)
        brush.setdefault('filterMode', 'none')
        brush.setdefault('title', dict(zoom='Select range', back='Previous range'))
        if shares:
            brush.pop('xAxisIndex', None); brush.pop('yAxisIndex', None)
        elif 'xAxisIndex' not in brush and 'yAxisIndex' not in brush:
            brush['xAxisIndex' if axis == 'y' else 'yAxisIndex']='none'
        feature['dataZoom']=brush
    return option


def interaction_chrome(option: dict, native: dict | None, *, quiet: bool = False) -> dict:
    """Native toolbox, brush, and crosshair. Theme colors are left untouched."""
    if quiet or not isinstance(option, dict): return option
    native=native or {}
    authored=native.get('toolbox') if isinstance(native.get('toolbox'), dict) else {}
    if authored.get('show') is False: return option
    series=[s for s in option.get('series') or [] if isinstance(s, dict)]
    types=[s.get('type') for s in series]
    if not any(kind in ('line', 'bar', 'scatter', 'candlestick') for kind in types): return option
    box=option.get('toolbox')
    if isinstance(box, dict) and box.get('show') is False: return option
    feature=option.setdefault('toolbox', {}).setdefault('feature', {})
    owned=authored.get('feature') if isinstance(authored.get('feature'), dict) else {}
    if 'dataView' not in owned:
        feature['dataView']=dict(show=True, readOnly=True, title='Data', lang=['Data', 'Close', 'Refresh'])
    if types and len(types)<=8 and all(kind in ('line', 'bar') for kind in types) and 'magicType' not in owned:
        feature['magicType']=dict(show=True, type=['line', 'bar', 'stack'], title=dict(line='Line', bar='Bar', stack='Stack'))
    if 'restore' not in owned and 'restore' not in feature:
        feature['restore']=dict(title='Reset view')
    if 'brush' not in native and len(types)<=8 and any(kind in ('line', 'bar', 'scatter') for kind in types) and 'candlestick' not in types:
        option['brush']=dict(toolbox=['rect', 'polygon', 'lineX', 'lineY', 'keep', 'clear'], xAxisIndex=0, brushLink='all', throttleType='debounce', throttleDelay=80)
    tip=native.get('tooltip') if isinstance(native.get('tooltip'), dict) else {}
    if 'axisPointer' not in tip and any(kind in ('line', 'bar', 'scatter') for kind in types):
        option.setdefault('tooltip', {}).setdefault('axisPointer', dict(type='cross'))
    return option


def _bounds(value, field: str):
    if isinstance(value, bool) or not isinstance(value, (list, tuple)) or len(value) != 2:
        raise VIError('VI_NAVIGATE: '+field+' requires percent bounds with 0 <= start <= end <= 100')
    out=[]
    for item in value:
        if isinstance(item, bool) or not isinstance(item, (int, float)) or not math.isfinite(item):
            raise VIError('VI_NAVIGATE: '+field+' requires percent bounds with 0 <= start <= end <= 100')
        out.append(float(item))
    if not 0 <= out[0] <= out[1] <= 100:
        raise VIError('VI_NAVIGATE: '+field+' requires percent bounds with 0 <= start <= end <= 100')
    return out


def _stamp(zooms, windows: dict, *, unlock: bool) -> list:
    stamped=[]
    for z in zooms:
        if not isinstance(z, dict):
            stamped.append(z); continue
        z=dict(z)
        for axis, bounds in windows.items():
            if bounds is None or not targets(z, axis): continue
            z['start'], z['end']=bounds[0], bounds[1]
            if unlock:
                z['disabled']=False
                if z.get('type') == 'slider': z['show']=True
        stamped.append(z)
    return stamped


def apply_window(option: dict, *, x=None, y=None) -> dict:
    """Write an authored window onto the option. Rows and axis limits are not touched."""
    if 'xAxis' not in option or 'yAxis' not in option:
        raise VIError('VI_NAVIGATE: requires a Cartesian chart')
    windows={}
    if x is not None: windows['x']=_bounds(x, 'x')
    if y is not None: windows['y']=_bounds(y, 'y')
    if not windows: raise VIError('VI_NAVIGATE: supply an x or y percent window')
    option=deepcopy(option)
    tone=tone_of(option)
    zooms=list(option.get('dataZoom') or [])
    for axis, bounds in windows.items():
        if not any(isinstance(z, dict) and targets(z, axis) for z in zooms):
            zooms.extend(nav_pair(axis, start=bounds[0], end=bounds[1], ident='vi-nav-'+axis, tone=tone))
            reserve_slider(option, axis, {})
    option['dataZoom']=_stamp(zooms, windows, unlock=True)
    for branch in option.get('media') or []:
        opt=branch.get('option') if isinstance(branch, dict) else None
        dz=opt.get('dataZoom') if isinstance(opt, dict) else None
        if not isinstance(dz, list): continue
        for axis, bounds in windows.items():
            if not any(isinstance(z, dict) and targets(z, axis) for z in dz):
                dz=list(dz)+nav_pair(axis, start=bounds[0], end=bounds[1], ident='vi-nav-'+axis, tone=tone)
        opt['dataZoom']=_stamp(dz, windows, unlock=True)
        if 'x' in windows and isinstance(opt.get('grid'), dict):
            bottom=opt['grid'].get('bottom')
            if isinstance(bottom, (int, float)) and not isinstance(bottom, bool) and bottom < 96: opt['grid']['bottom']=96
    box=option.get('toolbox')
    if isinstance(box, dict) and box.get('show') is not False:
        box.setdefault('feature', {}).setdefault('restore', dict(title='Reset view'))
    return option


def read_axis(zooms, axis: str) -> dict:
    hits=[z for z in zooms or [] if isinstance(z, dict) and targets(z, axis)]
    sliders=[z for z in hits if z.get('type') == 'slider']
    inside=[z for z in hits if z.get('type') == 'inside']
    pick=sliders[0] if sliders else inside[0] if inside else None
    return dict(enabled=bool(hits), inside=bool(inside), slider=bool(sliders),
                start=pick.get('start', 0) if pick else 0, end=pick.get('end', 100) if pick else 100)


def ensure_restore(option: dict, native: dict | None = None) -> dict:
    """Keep Reset view as the last toolbox icon on a generated navigator."""
    if not isinstance(option, dict) or 'xAxis' not in option or 'yAxis' not in option:
        return option
    box = option.get('toolbox')
    if not isinstance(box, dict) or box.get('show') is False:
        return option
    native_box = native.get('toolbox') if isinstance(native, dict) else None
    if isinstance(native_box, dict):
        return option
    zooms = option.get('dataZoom') or []
    if not isinstance(zooms, list):
        return option
    owned = any(isinstance(z, dict) and z.get('filterMode') == 'none' and z.get('type') in ('inside', 'slider') for z in zooms)
    if not owned:
        return option
    feature = box.setdefault('feature', {})
    if not isinstance(feature, dict):
        return option
    current = feature.pop('restore', None)
    feature['restore'] = current if isinstance(current, dict) else dict(title='Reset view')
    return option


def read_viewport(option: dict) -> dict:
    zooms=option.get('dataZoom') if isinstance(option.get('dataZoom'), list) else []
    return dict(x=read_axis(zooms, 'x'), y=read_axis(zooms, 'y'), filterMode='none', displayOnly=True)
