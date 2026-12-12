"""Autocompletable prepared-data constructors and reusable mixed layers."""
from __future__ import annotations
from copy import deepcopy
import math
from typing import Any, Sequence
import polars as pl
from ._data import frame, transport, identity, columns, VIError
from .core import Chart, JS, library_js
from .design import merge, design_option, DesignRegistry, theme_name, designs, _area_paint, _theme_design, point_palette
from .navigation import attach_value_navigator, validate_zoom, value_band, zoom_mode


def _validate_layers(layers: Any) -> None:
    """Check only the reusable layer envelope, never supplied observations."""
    if not isinstance(layers,list):raise VIError('VI_LAYER: supply a list of vi.layer objects; [] removes added layers')
    for i,l in enumerate(layers):
        prefix=f'VI_LAYER: layer {i}: '
        if not isinstance(l,dict):raise VIError(prefix+'requires an object; use vi.layer(y)')
        if not isinstance(l.get('y'),str) or not l['y']:raise VIError(prefix+'requires a nonempty y column name')
        if l.get('type') not in ('bar','line','area','scatter'):raise VIError(prefix+'type is bar, line, area or scatter; use vi.layer(y) for defaults')
        if type(l.get('axis',0)) is not int or l.get('axis',0) not in (0,1):raise VIError(prefix+'axis is integer 0 or 1')
        if 'native' in l and 'options' in l:raise VIError(prefix+'supply native or shared options once')
        for key in ('native','options'):
            if key in l and not isinstance(l[key],dict):raise VIError(prefix+key+' requires an ECharts option object')


def layer(y: str, type: str = 'line', *, axis: int = 0, name: str | None = None,
          stack: str | None = None, color: str | None = None, native: dict | None = None,
          line_width: float | None = None, line_type: str | None = None, symbol_size: float | None = None,
          show_symbol: bool | None = None, opacity: float | None = None) -> dict:
    if type not in ('bar','line','area','scatter'): raise VIError('VI_LAYER: use bar, line, area or scatter')
    if axis not in (0,1):raise VIError('VI_AXIS: axis is 0 or 1')
    value=dict(y=y,type=type,axis=axis,name=name,stack=stack,color=color,native={} if native is None else deepcopy(native))
    for key,v in dict(line_width=line_width,symbol_size=symbol_size,opacity=opacity).items():
        if v is not None and (isinstance(v,bool) or not isinstance(v,(int,float)) or not math.isfinite(v) or v<0 or (key=='opacity' and v>1)):
            raise VIError('VI_LAYER: '+key+' requires a finite nonnegative value'+(' <= 1' if key=='opacity' else ''))
    if line_type is not None and line_type not in ('solid','dashed','dotted'):raise VIError('VI_LAYER: line_type is solid, dashed or dotted')
    if show_symbol is not None and show_symbol.__class__ is not bool:raise VIError('VI_LAYER: show_symbol requires a boolean')
    if type not in ('line','area') and any(v is not None for v in (line_width,line_type,show_symbol)):raise VIError('VI_LAYER: line settings require line or area')
    value.update({k:v for k,v in dict(line_width=line_width,line_type=line_type,symbol_size=symbol_size,show_symbol=show_symbol,opacity=opacity).items() if v is not None})
    _validate_layers([value])
    return value


def _adaptive_media(option, groups, layers, settings, native, selected, horizontal, base):
    """Native viewport navigation using prepared lengths and family mark spacing."""
    native=native or {};ss=option['series']
    if 'media' in native or (selected or {}).get('interaction')=='quiet' or settings.get('zoom') is not None or 'dataZoom' in native:return option
    if not any(s['type'] in ('line','bar') for s in ss):return option
    rows=max((g.height for g in groups),default=0)
    spacing=24 if any(s['type']=='bar' for s in ss) else 4
    threshold=rows*spacing+140
    # No navigator allocation below the maintained 280px composition minimum.
    if threshold<=280+spacing:return option
    axis='yAxisIndex' if horizontal else 'xAxisIndex'
    zoom=[dict(id='vi-adaptive-inside',type='inside',filterMode='none',disabled=True,**{axis:0}),dict(id='vi-adaptive-slider',type='slider',filterMode='none',disabled=True,show=False,height=22,bottom=12,**{axis:0})]
    option['dataZoom']=zoom;media=[]
    for active,query in [(True,dict(maxWidth=threshold)),(False,dict(minWidth=threshold+1))]:
        patch=dict(dataZoom=[dict(z, disabled=False if z['type']=='inside' else not active, **({'show':active} if z['type']=='slider' else {})) for z in zoom])
        if not native.get('grid') or isinstance(native.get('grid'),dict) and 'bottom' not in native['grid']:patch['grid']=dict(bottom=96 if active else base.get('grid',{}).get('bottom',65))
        if 'legend' not in native and ('legend' not in settings or settings.get('legend') in ('auto','bottom')):
            old=base.get('legend',{});bottom=settings.get('legend')=='bottom'
            patch['legend']=dict(bottom=50 if active else 0 if bottom else old.get('bottom',12),top='auto' if active or bottom else old.get('top','auto'))
        if 'dataZoom' not in (native.get('toolbox',{}).get('feature') or {}):patch['toolbox']=dict(feature=dict(dataZoom=dict(show=active,title=dict(zoom='Select range',back='Previous range'),filterMode='none',**{('xAxisIndex' if horizontal else 'yAxisIndex'):'none'})))
        media.append(dict(query=query,option=patch))
    option['media']=list(option.get('media',[]))+media
    native_feature=((native or {}).get('toolbox') or {}).get('feature') or {}
    if 'restore' not in native_feature:
        option.setdefault('toolbox', {}).setdefault('feature', {}).setdefault('restore', dict(title='Reset view'))
    return option


def _channel_number(value):
    if isinstance(value, bool) or not isinstance(value, (int, float)) or not math.isfinite(value): return None
    return float(value)


def _ordered_bounds(value, field, *, nonnegative=False):
    if not isinstance(value, (list, tuple)) or len(value) != 2:
        raise VIError('VI_AESTHETICS: '+field+' requires two ordered finite display bounds')
    out=[]
    for item in value:
        number=_channel_number(item)
        if number is None or (nonnegative and number < 0):
            raise VIError('VI_AESTHETICS: '+field+' requires two ordered finite display bounds')
        out.append(number)
    if out[0] > out[1]: raise VIError('VI_AESTHETICS: '+field+' requires two ordered finite display bounds')
    return out


def _read_channel(values, field, *, categorical=False):
    """Split a supplied column into a numeric extent or ordered categories. Nulls stay null."""
    numbers=[]; labels=[]; numeric=True; rejected=False
    for value in values:
        if value is None: continue
        number=_channel_number(value)
        if number is None:
            numeric=False
            if categorical and (isinstance(value, str) or value.__class__ is bool):
                if value not in labels: labels.append(value)
            else: rejected=True
        else: numbers.append(number)
    if rejected or (not numeric and numbers):
        raise VIError('VI_AESTHETICS: '+('color_by requires numeric, categorical or logical data' if categorical else field+' requires a numeric column'))
    if not numeric: return 'categories', labels
    return 'numeric', numbers


def _channel_extent(numbers, limits, field):
    if limits is not None: return _ordered_bounds(limits, field+' limits')
    if not numbers: return [0.0, 1.0]
    return [min(numbers), max(numbers)]


def _install_point_channels(option, table, *, color_by, size_by, color_limits, size_limits, size_range, color_scale, colors, paper, native):
    """Native visualMap for supplied color and size. Values in the table are not rewritten."""
    if color_by is None and size_by is None: return False
    dimensions=option['dataset'][0]['dimensions']
    def at(name):
        if name not in dimensions: raise VIError('VI_AESTHETICS: transported display dimension missing')
        return dimensions.index(name)
    face=option.get('textStyle') or {}
    text={key: face[key] for key in ('color', 'fontFamily', 'fontSize') if face.get(key) is not None}
    series=option['series']; maps=[]; has_color=False
    if color_by is not None:
        kind, payload=_read_channel(table[color_by].to_list(), 'color_by', categorical=True)
        vm=dict(id='vi-color', dimension=at(color_by), seriesIndex=list(range(len(series))), textStyle=text)
        ramp=list(color_scale) if color_scale is not None else point_palette(colors, paper, 'piecewise' if kind=='categories' else 'continuous')
        if kind=='numeric':
            lo, hi=_channel_extent(payload, color_limits, 'color_by')
            vm.update(type='continuous', min=lo, max=hi, orient='horizontal', left='center', right='auto', top='auto', bottom=16,
                      itemWidth=12, itemHeight=168, calculable=True, inRange=dict(color=ramp))
        else:
            vm.update(type='piecewise', categories=payload, inRange=dict(color=ramp))
            if len(payload)<=8: vm.update(orient='horizontal', left='center', right='auto', top='auto', bottom=12)
            else: vm.update(orient='vertical', right=8, left='auto', top='middle', bottom='auto')
        maps.append(vm); has_color=True
    if size_by is not None:
        scatter=[i for i, item in enumerate(series) if item.get('type')=='scatter']
        if not scatter: raise VIError('VI_AESTHETICS: size_by requires a scatter layer')
        _kind, payload=_read_channel(table[size_by].to_list(), 'size_by')
        bounds=_ordered_bounds((6, 24) if size_range is None else size_range, 'size_range', nonnegative=True)
        lo, hi=_channel_extent(payload, size_limits, 'size_by')
        maps.append(dict(id='vi-size', type='continuous', dimension=at(size_by), seriesIndex=scatter, show=False,
                         min=lo, max=hi, inRange=dict(symbolSize=bounds), textStyle=text))
    option['visualMap']=maps
    if has_color and isinstance(option.get('grid'), dict):
        native_grid=(native or {}).get('grid') if isinstance((native or {}).get('grid'), dict) else {}
        if maps[0].get('orient')=='vertical':
            if 'right' not in native_grid:
                current=option['grid'].get('right')
                option['grid']['right']=max(current, 136) if isinstance(current, (int, float)) and not isinstance(current, bool) else 136
        elif 'bottom' not in native_grid:
            current=option['grid'].get('bottom')
            room=128 if isinstance(option.get('legend'), dict) and option['legend'].get('show') else 112
            option['grid']['bottom']=max(current, room) if isinstance(current, (int, float)) and not isinstance(current, bool) else room
            legend=option.get('legend')
            if isinstance(legend, dict) and legend.get('show') and 'bottom' not in ((native or {}).get('legend') or {}):
                legend['bottom']=52; legend['top']='auto'
    return has_color


def _value_navigator(option, table, ys, settings, native, selected, horizontal):
    """Open a value-axis slider when the supplied range is a thin band."""
    if settings.get('zoom') is not None: return option
    if (native or {}).get('dataZoom') is not None or (native or {}).get('media') is not None: return option
    if (selected or {}).get('interaction') == 'quiet': return option
    if any(s.get('type') == 'bar' for s in option.get('series') or []): return option
    if settings.get('xlim') is not None or settings.get('ylim') is not None: return option
    axis = 'x' if horizontal else 'y'
    node = option.get(axis + 'Axis')
    if isinstance(node, list): node = node[0] if node else None
    if not isinstance(node, dict) or node.get('type') != 'value': return option
    if node.get('min') is not None or node.get('max') is not None: return option
    native_axis = (native or {}).get(axis + 'Axis')
    if isinstance(native_axis, list): native_axis = native_axis[0] if native_axis else None
    if isinstance(native_axis, dict) and (native_axis.get('min') is not None or native_axis.get('max') is not None): return option
    values = []
    for col in ys:
        if col in table.columns: values.extend(table[col].to_list())
    band=value_band(values)
    if not band['on']: return option
    if band['reason']=='values occupy a thin band' and node.get('scale') is None and node.get('min') is None and node.get('max') is None:
        node['scale']=True
    return attach_value_navigator(option, axis, native)


def _native_label_dimensions(value):
    """Declared template metadata only; never traverse supplied observations."""
    import re
    from collections.abc import Mapping
    from ._configuration import Configuration,perTarget
    names=[];positional=False
    def formatter(v):
        nonlocal positional
        if isinstance(v,perTarget):return formatter(v.values)
        if isinstance(v,str):
            for ref in re.findall(r'\{@([^}]+)\}',v):
                if re.fullmatch(r'\[\d+\]',ref):positional=True
                elif ref not in names:names.append(ref)
        elif isinstance(v,Mapping):
            for item in v.values():formatter(item)
        elif isinstance(v,(list,tuple)):
            for item in v:formatter(item)
    def visit(v,label=False):
        if isinstance(v,Configuration):
            if v._name in ('markPoint','markLine','markArea'):return
            label=label or v._name in ('label','endLabel')
            v=v._values
        if isinstance(v,Mapping):
            for key,item in v.items():
                if key=='formatter' and label:formatter(item)
                elif key not in ('data','source','nodes','edges','links','markPoint','markLine','markArea'):visit(item,label or key in ('label','endLabel'))
        elif isinstance(v,(list,tuple)):
            for item in v:visit(item,label)
    visit(value)
    return names,positional


def _cartesian(dt: Any, XVar: str, YVar: str | Sequence[str], *, kind: str,
               layers: list[dict] | None = None, group: str | None = None,
               stacked: bool = False, horizontal: bool = False, keys: str | list[str] | None = None,
               selection_group: str | None = None, selection: str = 'multiple', selection_scope: str = 'row', design: dict | str | None = None,
               registry: DesignRegistry | None = None, native: dict | None = None, theme: Any = None,
               width: str | int = '100%', height: str | int = 460, **settings: Any) -> Chart:
    design,registry=_theme_design(theme,design,registry)
    if design is None:
        design='nocturne'
        if registry is not None and 'nocturne' not in registry.inspect():
            payload=designs().to_dict();payload['entries'].update(registry.to_dict()['entries']);registry=DesignRegistry(payload)
    if isinstance(design,str) and registry is None:registry=designs()
    if layers is not None:_validate_layers(layers)
    label_fields,label_positions=settings.pop('_label_transport',([],False))
    native_fields,native_positions=_native_label_dimensions([native,layers])
    label_fields=list(dict.fromkeys(label_fields+native_fields));label_positions=label_positions or native_positions
    tooltip_fields=settings.pop('tooltip_fields',None)
    if tooltip_fields is not None and (not isinstance(tooltip_fields,(list,tuple)) or not tooltip_fields or any(not isinstance(n,str) or not n for n in tooltip_fields)):
        raise VIError('VI_TOOLTIP: tooltip_fields requires nonempty column names')
    symbol_size=settings.pop('symbol_size',None)
    if symbol_size is not None and (isinstance(symbol_size,bool) or not isinstance(symbol_size,(int,float)) or not math.isfinite(symbol_size) or symbol_size<0):raise VIError('VI_STYLE: symbol_size must be a finite nonnegative number')
    color_by=settings.pop('color_by',None);size_by=settings.pop('size_by',None);label_by=settings.pop('label_by',None)
    color_limits=settings.pop('color_limits',None);size_limits=settings.pop('size_limits',None)
    size_range=settings.pop('size_range',None);color_scale=settings.pop('color_scale',None);symbol=settings.pop('symbol',None)
    if symbol is not None and (not isinstance(symbol,str) or not symbol):raise VIError('VI_STYLE: symbol requires a nonempty name')
    for name,value in (('color_by',color_by),('size_by',size_by),('label_by',label_by)):
        if value is not None and (not isinstance(value,str) or not value):raise VIError('VI_AESTHETICS: '+name+' requires a nonempty column name')
    if group and any(value is not None for value in (color_by,size_by,label_by)):raise VIError('VI_AESTHETICS: color_by, size_by and label_by require one table without a group')
    if color_scale is not None and (not isinstance(color_scale,(list,tuple)) or not color_scale or any(not isinstance(item,str) or not item for item in color_scale)):
        raise VIError('VI_AESTHETICS: color_scale requires colors')
    viewport=settings.pop('viewport', None)
    zoom=settings.get('zoom', None)
    if zoom is not None: validate_zoom(zoom)
    zoom_choice=None if zoom is None else zoom_mode(zoom)
    line_settings={k:settings.pop(k) for k in ('show_symbol','smooth','line_width') if k in settings}
    if kind in ('line','area'):line_settings.setdefault('smooth',False)
    for name in ('show_symbol','smooth'):
        if name in line_settings and type(line_settings[name]) is not bool:raise VIError('VI_STYLE: '+name+' requires a boolean')
    if 'line_width' in line_settings:
        v=line_settings['line_width']
        if type(v) not in (int,float) or not math.isfinite(v) or v<0:raise VIError('VI_STYLE: line_width requires a finite nonnegative number')
    d=frame(dt); ys=[YVar] if isinstance(YVar,str) else list(YVar)
    if not ys: raise VIError('VI_MAPPING: nonempty YVar required')
    # Role-derived reading context is shared by all first-call Cartesian families.
    # Empty strings and authored native labels remain explicit caller choices.
    caption=', '.join(ys)
    settings.setdefault('title',caption[:1].upper()+caption[1:]+' by '+XVar)
    settings.setdefault('x_label',XVar)
    settings.setdefault('y_label',caption)
    ls=[dict(layer(y,kind,stack='total' if stacked else None),**line_settings) for y in ys]+deepcopy(layers or [])
    # Additional typed native-dimensional layers bind supplied columns through
    # the existing layer native encode. Transport those roles on every replay.
    layer_columns=[]
    for l in ls:
        for role in l.get('native',{}).get('encode',{}).values():
            layer_columns.extend([role] if isinstance(role,str) else [v for v in role if isinstance(v,str)] if isinstance(role,(list,tuple)) else [])
    cols=list(dict.fromkeys([XVar]+[l['y'] for l in ls]+layer_columns+label_fields+([group] if group else [])+list(tooltip_fields or [])+[n for n in (color_by,size_by,label_by) if n]))
    # Numeric native dimensions refer to the supplied table's ordered schema,
    # not the smaller x/y transport projection. Preserve that schema whenever
    # an authored visualMap names a numeric dimension (also in media options).
    def numeric_visual_dimension(node):
        if not isinstance(node,dict):return False
        maps=node.get('visualMap',[]);maps=[maps] if isinstance(maps,dict) else maps
        if any(isinstance(v,dict) and isinstance(v.get('dimension'),(int,float)) for v in maps or []):return True
        return any(numeric_visual_dimension(v) for key in ('baseOption','option') for v in [node.get(key)]) or any(numeric_visual_dimension(v) for key in ('media','options') for v in node.get(key,[]) or [])
    if numeric_visual_dimension(native) or label_positions:cols=list(d.columns)
    key_cols=[keys] if isinstance(keys,str) else list(keys or [])
    columns(d,cols+key_cols)
    # A value axis cannot display text. Keep null gaps in observed series.
    for name in dict.fromkeys(item['y'] for item in ls):
        column = d[name]
        if not len(column):
            raise VIError("VI_MAPPING: no rows to plot. Check the data filter.")
        if column.null_count() == len(column):
            raise VIError(f"VI_MAPPING: y column {name!r} has no observed values. Supply numeric observations.")
        if not column.dtype.is_numeric():
            raise VIError(f"VI_MAPPING: y column {name!r} must be numeric, got {column.dtype}.")
    original=d;key_dimension='.vi_selection_key'
    if selection not in ('multiple','single','none') or selection_scope not in ('row','entity'):raise VIError('VI_SELECTION: unsupported mode/scope')
    if key_cols:
        while key_dimension in d.columns:key_dimension+='_'
        encoded=identity(d,key_cols)
        if selection_scope=='row' and len(set(encoded))!=len(encoded):raise VIError("VI_SELECTION: duplicate row identities; use selection_scope='entity' for repeated entities")
        d=d.with_columns(pl.Series(key_dimension,encoded))
    schema={n:str(d.schema[n]) for n in dict.fromkeys(cols)}
    authored_x=(native or {}).get('xAxis')
    authored_type=authored_x.get('type') if isinstance(authored_x,dict) else None
    calendar_day=d[XVar].dtype==pl.Date
    axis_type='category' if kind=='bar' or not d[XVar].dtype.is_numeric() else 'value'
    instant=isinstance(d[XVar].dtype,pl.Datetime) and d[XVar].dtype.time_zone is not None
    # A Date, and a timezone-aware datetime, are elapsed time unless the caller
    # already chose a category or value axis. Bars keep one slot per supplied row.
    if kind!='bar' and authored_type not in ('category','value') and (instant or calendar_day):
        axis_type='time'

    selected=registry.get(design) if isinstance(design,str) and registry else design if isinstance(design,dict) else None
    base=design_option(selected)
    option=merge(dict(tooltip=dict(trigger='axis' if kind!='scatter' else 'item'),legend=dict(show=len(ls)>1 or group is not None),
                         grid=dict(top=75,right=28,bottom=65,left=56,containLabel=True),xAxis=dict(type=axis_type),yAxis=dict(type='value',nameLocation='middle',nameRotate=90,nameGap=42)),base)
    if kind=='bar' and all(l['type']=='bar' for l in ls) and (d.height<=24 or settings.get('labels') is True):
        option['yAxis'].setdefault('boundaryGap',[0,.08])
    if axis_type == 'time':option.setdefault('useUTC',True)
    if calendar_day and axis_type!='value':
        # Exact ISO calendar days. A time axis spaces irregular dates by elapsed
        # time; an explicit category axis keeps the same UTC day labels.
        labels=option['xAxis'].setdefault('axisLabel',{})
        labels.setdefault('formatter',library_js("function(v){var d=new Date(v);if(!isFinite(d.getTime()))return String(v);return d.getUTCDate()+' '+['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'][d.getUTCMonth()]+String.fromCharCode(10)+d.getUTCFullYear();}/*viCalendarDate*/"))
        labels.setdefault('hideOverlap',True)
        labels.setdefault('lineHeight',18)
        option['xAxis']['nameGap']=60
    if kind=='bar' and d[XVar].n_unique()<=8:
        # Short categorical comparisons must name every supplied bar.
        option['xAxis'].setdefault('axisLabel',{}).update(interval=0,hideOverlap=False)
    sources=[];series=[]
    groups=d.partition_by(group,maintain_order=True) if group else [d]
    for gi,sub in enumerate(groups):
        g=sub[group][0] if group and sub.height else None
        group_token=identity(sub.head(1),[group],kind='group')[0] if group and sub.height else None
        src,sch=transport(sub,cols,text={XVar} if axis_type=='category' and (sub[XVar].dtype.is_integer() or isinstance(sub[XVar].dtype,pl.Decimal)) else set())
        if key_cols:
            src[key_dimension]=sub[key_dimension].to_list()
        sources.append(dict(id=f'vi:data:{gi}',dimensions=list(src),source=src))
        for j,l in enumerate(ls):
            s=dict(id=f'vi:{group_token if group else gi}:{j}:{l["y"]}',name=(str(g) if group and j==0 and not l.get('name') else (str(g)+' / ' if group else '')+(l.get('name') or l['y'])),type='line' if l['type']=='area' else l['type'],
                   datasetIndex=gi,encode=dict(x=l['y'] if horizontal else XVar,y=XVar if horizontal else l['y']),
                   yAxisIndex=l.get('axis',0),showSymbol=l['type']=='scatter')
            if tooltip_fields is not None:s['encode']['tooltip']=list(tooltip_fields)
            elif color_by or size_by or label_by:s['encode']['tooltip']=list(dict.fromkeys([XVar,l['y']]+[n for n in (label_by,color_by,size_by) if n]))
            if label_by:s['encode']['label']=label_by
            if symbol:s['symbol']=symbol
            if horizontal: s.pop('yAxisIndex');s['xAxisIndex']=l.get('axis',0)
            if l.get('stack'):s['stack']=l['stack']
            for key in ('smooth','symbol'):
                if key in l:s[key]=l[key]
            if 'show_symbol' in l:s['showSymbol']=l['show_symbol']
            if 'line_width' in l:s['lineStyle']=dict(width=l['line_width'])
            if 'line_type' in l:s.setdefault('lineStyle',{})['type']=l['line_type']
            if 'opacity' in l:s.setdefault('areaStyle' if l['type']=='area' else 'lineStyle' if l['type']=='line' else 'itemStyle',{})['opacity']=l['opacity']
            if symbol_size is not None:s['symbolSize']=symbol_size
            if 'symbol_size' in l:s['symbolSize']=l['symbol_size']
            if 'labels' in l:s['label']=dict(show=l['labels'])
            if l['type']=='area':
                color=l.get('color') or (selected or {}).get('colors',['#2563eb'])[(gi*len(ls)+j)%len((selected or {}).get('colors',['#2563eb']))]
                s.setdefault('areaStyle',{})['color']=_area_paint(color,(selected or {}).get('fill','flat'))
                s.setdefault('itemStyle',{})['color']=color
                s.setdefault('lineStyle',{})['color']=color
            if l['type']=='bar' and selected and selected.get('fill')=='gradient':
                colors=selected['colors'];color=colors[(gi*len(ls)+j)%len(colors)]
                if isinstance(color,str) and len(color)==7 and color.startswith('#'):
                    rgb=[int(color[k:k+2],16) for k in (1,3,5)]
                    light='#'+''.join(f'{round(v+(255-v)*.28):02x}' for v in rgb)
                    s.setdefault('itemStyle',{})['color']=dict(type='linear',x=0,y=0,x2=0,y2=1,colorStops=[dict(offset=0,color=light),dict(offset=1,color=color)])
            if l['type']=='bar' and selected and selected.get('fill')=='flat':
                s.setdefault('itemStyle',{})['color']=selected['colors'][(gi*len(ls)+j)%len(selected['colors'])]
            if l.get('color'):s['itemStyle']=dict(color=l['color'])
            if key_cols:s.update(viKeyDimension=key_dimension,selectedMode=False if selection=='none' else selection)
            entry=merge(s,l.get('native',{}))
            if group and l.get('native',{}).get('id') is not None:
                # One authored layer expands into independent group instances.
                # Use the existing typed identity encoder, never an ordinal or
                # one duplicate native id for every group.
                scoped=sub.select(group).head(1)
                field='__pe_layer_id'
                while field==group:field+='_'
                scoped=scoped.with_columns(pl.lit(str(l['native']['id'])).alias(field))
                entry['id']=identity(scoped,[field,group],kind='series')[0]
            series.append(entry)
    semantic=registry.get(design) if isinstance(design,str) and registry else design if isinstance(design,dict) else {}
    if semantic and semantic.get('labels','auto')!='auto':
        for entry in series:entry['label']=dict(show=semantic['labels']=='all')
    dense=max((sub.height for sub in groups),default=0)>240 and any(s['type']=='line' for s in series)
    defaults=dict(tooltip=dict(confine=True,borderWidth=0,padding=[12,16]),toolbox=dict(show=True,right=20,top=18,itemSize=15,feature=dict(saveAsImage=dict(title='Save image',pixelRatio=2))))
    if dense and zoom_choice in (None, 'x') and not (selected and selected.get('interaction')=='quiet'):
        defaults['dataZoom']=[dict(type='inside',filterMode='none',xAxisIndex=0),dict(type='slider',filterMode='none',xAxisIndex=0,height=22,bottom=12)]
        defaults['grid']=dict(bottom=96)
        defaults['toolbox']['feature']['dataZoom']=dict(title=dict(zoom='Select range',back='Previous range'),yAxisIndex='none',filterMode='none')
    if not (selected and selected.get('interaction')=='quiet'):
        defaults['tooltip']['axisPointer']=dict(type='cross')
        defaults['toolbox'].update(top=74,itemSize=17,itemGap=10)
        defaults.setdefault('grid',{})['top']=126
    option=merge(defaults,option)
    if not (selected and selected.get('interaction')=='quiet') and 'top' not in (base.get('grid') or {}):option.setdefault('grid',{})['top']=126
    if dense and option.get('dataZoom') and 'bottom' not in (base.get('grid') or {}):option.setdefault('grid',{})['bottom']=96
    if dense and option.get('dataZoom'):option.setdefault('legend',{}).update(bottom=50,top='auto')
    paper=option.get('backgroundColor')
    if not isinstance(paper,str):paper='#0f172a' if isinstance(selected,dict) and selected.get('mode')=='dark' else '#ffffff'
    for si,s in enumerate(series):
        declared=ls[si%len(ls)]
        if s['type'] in ('line','scatter'):s['emphasis']=merge(dict(focus='series' if len(series)>1 else 'self'),s.get('emphasis',{}))
        if s['type']=='line':
            authored_symbol='show_symbol' in declared or 'showSymbol' in declared.get('native',{})
            if not authored_symbol:s['showSymbol']=bool(key_cols)
            if axis_type=='category':s.setdefault('showAllSymbol','auto')
            s.setdefault('symbolSize',7);s.setdefault('emphasis',{}).setdefault('lineStyle',{}).setdefault('width',4)
            # Point labels need a symbol graphic. Hidden default markers stay hidden.
            point_label=s.get('label') if isinstance(s.get('label'),dict) else None
            if point_label and point_label.get('show') is True and not authored_symbol and s.get('showSymbol') is not True:
                s['showSymbol']=True
                if 'symbol_size' not in declared and 'symbolSize' not in declared.get('native',{}):s['symbolSize']=0
                point_label.setdefault('position','top')
        if s['type']=='bar':s['label']=merge(dict(show=d.height<=24 and all(l['type']=='bar' for l in ls),position='outside',color=base.get('textStyle',{}).get('color','#14253d')),s.get('label',{}));s.setdefault('labelLayout',dict(hideOverlap=True));s.setdefault('barMaxWidth',96 if len(series)==1 and d.height<=8 else 52);s.setdefault('emphasis',dict(focus='series' if len(series)>1 else 'self',itemStyle=dict(shadowBlur=12,shadowColor='rgba(20,40,70,0.18)')))
        if s['type']=='scatter':
            # A paper-colored rim keeps overlapping supplied marks separable.
            # Opacity yields only after the same 48-row density used for line markers.
            if kind=='scatter' and 'symbolSize' not in s:s['symbolSize']=9 if groups[s['datasetIndex']].height>48 else 12
            s.setdefault('symbol','circle')
            style=s.setdefault('itemStyle',{})
            style.setdefault('borderWidth',1);style.setdefault('borderColor',paper)
            # ECharts paints an unset scatter opacity at 0.8. Small charts stay solid.
            # The row count must not replace the chart height.
            if kind=='scatter' and 'opacity' not in style:style['opacity']=0.8 if groups[s['datasetIndex']].height>48 else 1
            emph=s.setdefault('emphasis',{});emph.setdefault('scale',1.45);emph.setdefault('itemStyle',{}).setdefault('borderWidth',1.5)
            s.setdefault('labelLayout',dict(hideOverlap=True))
            if label_by and s.get('encode',{}).get('label')==label_by:
                choice=settings.get('labels');rows=groups[s['datasetIndex']].height
                s['label']=merge(dict(show=True if choice is True else False if choice is False else rows<=24,position='top'),s.get('label') or {})
    # Series names at the last supplied point. Narrow viewports keep the legend
    # and drop the names so they do not cover the line. Explicit labels and
    # native endLabel still win.
    named=[s for s in series if s['type']=='line' and 'areaStyle' not in s]
    if 2<=len(named)<=6 and settings.get('labels') is not False and not horizontal:
        for s in named:
            if 'endLabel' not in s:
                s['endLabel']=dict(show=True,formatter='{a}',distance=8)
                s.setdefault('labelLayout',dict(moveOverlap='shiftY',hideOverlap=False))
        grid=option.get('grid')
        if isinstance(grid,dict) and 'right' not in ((native or {}).get('grid') or {}):
            current=grid.get('right')
            grid['right']=max(current,120) if isinstance(current,(int,float)) and not isinstance(current,bool) else 120
        # Keep supplied series names readable on phones as well; native label
        # layout shifts crowded endpoints and the reserved gutter contains them.
    # Ordinary responsive heading sizes match the existing R theme breakpoints.
    # Authored title fonts or native media remain entirely caller-owned.
    option.update(dataset=sources,series=series)
    has_color=_install_point_channels(option,d,color_by=color_by,size_by=size_by,color_limits=color_limits,size_limits=size_limits,size_range=size_range,color_scale=color_scale,colors=(selected or {}).get('colors') or ['#2458a6'],paper=paper,native=native) if color_by or size_by else False
    # One ungrouped line owns a Y-value visual channel; no data is resampled.
    if kind=='line' and len(series)==1 and not group and not layers and 'visualMap' not in (native or {}) and 'palette' not in settings:
        values=[v for v in d[ys[0]].to_list() if isinstance(v,(int,float)) and not isinstance(v,bool) and math.isfinite(v)]
        if values:
            ramp=((registry.inspect(design).get('native',{}) if isinstance(design,str) and registry else (selected or {}).get('native',{})).get('visualMap',{}).get('inRange',{}).get('color'))
            if ramp:
                option['visualMap']=dict(id='vi-theme-value',show=False,type='continuous',dimension=cols.index(ys[0]),seriesIndex=0,min=min(values),max=max(values),inRange=dict(color=ramp))
                for style in ('lineStyle','itemStyle'):series[0].get(style,{}).pop('color',None)
    pure=bool(series) and all(item['type']=='scatter' for item in series)
    if pure:
        for axis_name in ('xAxis','yAxis'):
            axis=option.get(axis_name)
            if isinstance(axis,dict) and axis.get('type')=='value' and 'scale' not in axis and 'min' not in axis and 'max' not in axis:axis['scale']=True
        native_tooltip=(native or {}).get('tooltip') if isinstance((native or {}).get('tooltip'),dict) else {}
        if 'axisPointer' not in native_tooltip:option.setdefault('tooltip',{})['axisPointer']=dict(type='cross')
    if not (native or {}).get('media') and settings.get('labels') is not True and (has_color or (label_by and d.height>8)):
        narrow=[]
        hide=False
        for item in series:
            if label_by and item.get('encode',{}).get('label') and d.height>8:
                narrow.append(dict(label=dict(show=False)));hide=True
            else:narrow.append({})
        patch={}
        if hide:patch['series']=narrow
        if has_color and isinstance(option.get('visualMap'),list) and option['visualMap'] and option['visualMap'][0].get('orient')=='horizontal':
            patch['visualMap']=[dict(itemHeight=112) if entry.get('id')=='vi-color' else {} for entry in option['visualMap']]
        if patch:option['media']=list(option.get('media') or [])+[dict(query=dict(maxWidth=420),option=patch)]
    line_family=bool(series) and len(series)<=8 and all(item.get('type')=='line' for item in series)
    quiet_design=(selected or {}).get('interaction')=='quiet'
    first_x=False
    if line_family and zoom_choice is None and not quiet_design and 'dataZoom' not in (native or {}) and 'media' not in (native or {}):
        option['dataZoom']=[
            dict(id='vi-nav-x-inside', type='inside', filterMode='none', xAxisIndex=0),
            dict(id='vi-nav-x-slider', type='slider', filterMode='none', xAxisIndex=0, height=22, bottom=12)]
        if settings.get('padding') is None and not isinstance((native or {}).get('grid'), dict):
            grid=option.setdefault('grid', {})
            if isinstance(grid, dict):
                bottom=grid.get('bottom')
                if isinstance(bottom, bool) or not isinstance(bottom, (int, float)) or bottom<96: grid['bottom']=96
        if 'legend' not in (native or {}) and settings.get('legend') in (None, 'auto', 'bottom', True):
            option.setdefault('legend', {}).update(bottom=50, top='auto')
        feature=option.setdefault('toolbox', {}).setdefault('feature', {})
        authored=((native or {}).get('toolbox') or {}).get('feature') or {}
        if 'dataZoom' not in authored:
            feature['dataZoom']=dict(show=True, title=dict(zoom='Select range', back='Previous range'), yAxisIndex='none', filterMode='none')
        feature.setdefault('restore', dict(title='Reset view'))
        first_x=True
    if not first_x:
        option=_adaptive_media(option,groups,ls,settings,native,selected,horizontal,base)
    if pure and len(series)<=8 and zoom_choice is None and not quiet_design and 'dataZoom' not in (native or {}) and 'media' not in (native or {}) and not option.get('dataZoom'):
        option['dataZoom']=[
            dict(id='vi-nav-x-inside', type='inside', filterMode='none', xAxisIndex=0),
            dict(id='vi-nav-y-inside', type='inside', filterMode='none', yAxisIndex=0)]
        feature=option.setdefault('toolbox', {}).setdefault('feature', {})
        authored=((native or {}).get('toolbox') or {}).get('feature') or {}
        if 'dataZoom' not in authored:
            feature['dataZoom']=dict(show=True, title=dict(zoom='Select range', back='Previous range'), filterMode='none')
        feature.setdefault('restore', dict(title='Reset view'))
    if horizontal:option['xAxis'],option['yAxis']=option['yAxis'],option['xAxis']
    option=_value_navigator(option, original, ys, settings, native, selected, horizontal)
    from .navigation import interaction_chrome
    option=interaction_chrome(option, native, quiet=quiet_design)
    if any(l.get('axis')==1 for l in ls):
        a='xAxis' if horizontal else 'yAxis';option[a]=[option[a],merge(option[a],dict(position='top' if horizontal else 'right'))]
    # Replay authored axis routes against freshly resolved defaults. Additional
    # axes inherit the same geometry and current theme, never a saved theme's ink.
    for key in ('xAxis','yAxis'):
        routes=(native or {}).get(key)
        if isinstance(routes,list) and len(routes)>1 and isinstance(option.get(key),dict):
            option[key]=[deepcopy(option[key]) for _ in routes]
    recipe=dict(contract='plotengine.spec',version='1.0',family=dict(bar='Bars',line='Lines',area='Areas',scatter='Points')[kind],data='data',
                mapping=dict(XVar=XVar,YVar=ys),args=dict(width=width,height=height,**line_settings,**({'group':group} if group else {}),**({'orientation':'horizontal'} if horizontal and kind=='bar' else {}),**({'stack':'total'} if stacked else {}),**({'symbol_size':symbol_size} if symbol_size is not None else {}),**({'symbol':symbol} if symbol else {}),**({'tooltip_fields':list(tooltip_fields)} if tooltip_fields is not None else {}),**{key:value for key,value in dict(color_by=color_by,size_by=size_by,label_by=label_by,color_limits=list(color_limits) if color_limits is not None else None,size_limits=list(size_limits) if size_limits is not None else None,size_range=list(size_range) if size_range is not None else None,color_scale=list(color_scale) if color_scale is not None else None).items() if value is not None}),interactions=dict(**({'group':selection_group} if selection_group else {}),**({'selection':dict(keys=key_cols,mode=selection,scope=selection_scope)} if key_cols else {})),layers=[{('options' if k=='native' else k):v for k,v in l.items()} for l in deepcopy(layers or [])],native=deepcopy(native or {}),style=design if isinstance(design,dict) else {},design=design if isinstance(design,str) else None)
    # Null optional constructor arguments remain explicit and portable.
    controls=dict(renderer='canvas',theme=theme_name(selected.get('mode') if isinstance(selected,dict) else None),update='replace',connect=False)
    if selection_group:controls['group']=selection_group
    if isinstance(design,str) and registry and registry.inspect(design)['kind']=='theme':controls.update(theme=design,registerTheme=dict(name=design,theme=registry.inspect(design).get('native') or {}))
    c=Chart(option,controls=controls,metadata=dict(contract='plotengine.payload',version='0.1.1',roles=dict(x=XVar,y=ys),schema=schema),
            recipe=recipe,datasets={'data':original},width=width,height=height,designs=registry)
    c=c._customize(native=native,**settings)
    if viewport is not None:
        if not isinstance(viewport, dict): raise VIError('VI_NAVIGATE: viewport requires x and y percent windows')
        c=c._navigate(x=viewport.get('x'), y=viewport.get('y'))
    return c


def _finish_cartesian(kind: str, dt: Any, XVar: str, YVar: str | Sequence[str], args: dict) -> Any:
    from .group_display import compose_groups
    display = args.pop('display', None)
    presented = compose_groups(lambda part, **kw: _cartesian(part, XVar, YVar, kind=kind, **kw), dt, args.get('group'), display, args)
    if presented is not None:
        return presented
    return _cartesian(dt, XVar, YVar, kind=kind, **args)


def Bars(dt: Any = None, XVar: str = None, YVar: str | Sequence[str] = None, *,
    data: Any = None, x: str | None = None, y: str | Sequence[str] | None = None, theme: Any = None, title: str | None = None,
    x_label: str | None = None, y_label: str | None = None, secondary_label: str | None = None,
    layers: list[dict] | None = None, group: str | None = None, display: Any = None, stacked: bool = False,
    horizontal: bool = False, keys: str | list[str] | None = None, selection_group: str | None = None,
    selection: str = 'multiple', selection_scope: str = 'row',
    legend: bool | str | None = None, tooltip: bool | None = None, tooltip_fields: list[str] | None = None, labels: bool | None = None, zoom: bool | str | Sequence[str] | None = None,
    palette: list[str] | None = None, font_size: int | None = None, font_family: str | None = None,
    padding: int | dict | None = None, xlim: tuple | None = None, ylim: tuple | None = None,
    x_formatter: str | JS | None = None, y_formatter: str | JS | None = None,
    secondary_formatter: str | JS | None = None, tooltip_formatter: str | JS | None = None, tooltip_digits: int | None = None,
    background: str | None = None, foreground: str | None = None,
    design: dict | str | None = None, registry: DesignRegistry | None = None,
    on_click: JS | None = None, on_hover: JS | None = None, description: str | None = None,
    native: dict | None = None, viewport: dict | None = None, width: str | int = '100%', height: str | int = 460) -> Chart:
    """Plot supplied columns directly; native ECharts options override presentation."""
    args=locals().copy()
    dt,XVar,YVar=_mapping_aliases(dt,XVar,YVar,data,x,y)
    for key in ('dt','XVar','YVar','data','x','y'):args.pop(key)

    # Unspecified optional choices preserve the semantic design defaults.
    args={k:v for k,v in args.items() if v is not None}
    return _finish_cartesian("bar", dt, XVar, YVar, args)


def Lines(dt: Any = None, XVar: str = None, YVar: str | Sequence[str] = None, *,
    data: Any = None, x: str | None = None, y: str | Sequence[str] | None = None, theme: Any = None, title: str | None = None,
    x_label: str | None = None, y_label: str | None = None, secondary_label: str | None = None,
    layers: list[dict] | None = None, group: str | None = None, display: Any = None, stacked: bool = False,
    fill_opacity: float | None = None, area_gradient: bool | None = None,
    show_symbol: bool | None = None, symbol_size: float | None = None, smooth: bool | None = None, line_width: float | None = None,
    horizontal: bool = False, keys: str | list[str] | None = None, selection_group: str | None = None,
    selection: str = 'multiple', selection_scope: str = 'row',
    legend: bool | str | None = None, tooltip: bool | None = None, tooltip_fields: list[str] | None = None, labels: bool | None = None, zoom: bool | str | Sequence[str] | None = None,
    palette: list[str] | None = None, font_size: int | None = None, font_family: str | None = None,
    padding: int | dict | None = None, xlim: tuple | None = None, ylim: tuple | None = None,
    x_formatter: str | JS | None = None, y_formatter: str | JS | None = None,
    secondary_formatter: str | JS | None = None, tooltip_formatter: str | JS | None = None, tooltip_digits: int | None = None,
    background: str | None = None, foreground: str | None = None,
    design: dict | str | None = None, registry: DesignRegistry | None = None,
    on_click: JS | None = None, on_hover: JS | None = None, description: str | None = None,
    native: dict | None = None, viewport: dict | None = None, width: str | int = '100%', height: str | int = 460) -> Chart:
    """Plot supplied columns directly; native ECharts options override presentation."""
    args=locals().copy()
    dt,XVar,YVar=_mapping_aliases(dt,XVar,YVar,data,x,y)
    for key in ('dt','XVar','YVar','data','x','y'):args.pop(key)

    # Unspecified optional choices preserve the semantic design defaults.
    args={k:v for k,v in args.items() if v is not None}
    return _finish_cartesian("line", dt, XVar, YVar, args)


def Areas(dt: Any = None, XVar: str = None, YVar: str | Sequence[str] = None, *,
    data: Any = None, x: str | None = None, y: str | Sequence[str] | None = None, theme: Any = None, title: str | None = None,
    x_label: str | None = None, y_label: str | None = None, secondary_label: str | None = None,
    layers: list[dict] | None = None, group: str | None = None, display: Any = None, stacked: bool = False,
    fill_opacity: float | None = None, area_gradient: bool | None = None,
    show_symbol: bool | None = None, symbol_size: float | None = None, smooth: bool | None = None, line_width: float | None = None,
    horizontal: bool = False, keys: str | list[str] | None = None, selection_group: str | None = None,
    selection: str = 'multiple', selection_scope: str = 'row',
    legend: bool | str | None = None, tooltip: bool | None = None, tooltip_fields: list[str] | None = None, labels: bool | None = None, zoom: bool | str | Sequence[str] | None = None,
    palette: list[str] | None = None, font_size: int | None = None, font_family: str | None = None,
    padding: int | dict | None = None, xlim: tuple | None = None, ylim: tuple | None = None,
    x_formatter: str | JS | None = None, y_formatter: str | JS | None = None,
    secondary_formatter: str | JS | None = None, tooltip_formatter: str | JS | None = None, tooltip_digits: int | None = None,
    background: str | None = None, foreground: str | None = None,
    design: dict | str | None = None, registry: DesignRegistry | None = None,
    on_click: JS | None = None, on_hover: JS | None = None, description: str | None = None,
    native: dict | None = None, viewport: dict | None = None, width: str | int = '100%', height: str | int = 460) -> Chart:
    """Plot supplied columns directly; native ECharts options override presentation."""
    args=locals().copy()
    dt,XVar,YVar=_mapping_aliases(dt,XVar,YVar,data,x,y)
    for key in ('dt','XVar','YVar','data','x','y'):args.pop(key)

    # Unspecified optional choices preserve the semantic design defaults.
    args={k:v for k,v in args.items() if v is not None}
    return _finish_cartesian("area", dt, XVar, YVar, args)


def Points(dt: Any = None, XVar: str = None, YVar: str | Sequence[str] = None, *,
    data: Any = None, x: str | None = None, y: str | Sequence[str] | None = None, theme: Any = None, title: str | None = None,
    x_label: str | None = None, y_label: str | None = None, secondary_label: str | None = None,
    layers: list[dict] | None = None, group: str | None = None, display: Any = None, stacked: bool = False, symbol_size: float | None = None,
    symbol: str | None = None, color_by: str | None = None, size_by: str | None = None, label_by: str | None = None,
    color_limits: tuple | None = None, size_limits: tuple | None = None, size_range: tuple | None = None,
    color_scale: list[str] | None = None,
    horizontal: bool = False, keys: str | list[str] | None = None, selection_group: str | None = None,
    selection: str = 'multiple', selection_scope: str = 'row',
    legend: bool | str | None = None, tooltip: bool | None = None, tooltip_fields: list[str] | None = None, labels: bool | None = None, zoom: bool | str | Sequence[str] | None = None,
    palette: list[str] | None = None, font_size: int | None = None, font_family: str | None = None,
    padding: int | dict | None = None, xlim: tuple | None = None, ylim: tuple | None = None,
    x_formatter: str | JS | None = None, y_formatter: str | JS | None = None,
    secondary_formatter: str | JS | None = None, tooltip_formatter: str | JS | None = None, tooltip_digits: int | None = None,
    background: str | None = None, foreground: str | None = None,
    design: dict | str | None = None, registry: DesignRegistry | None = None,
    on_click: JS | None = None, on_hover: JS | None = None, description: str | None = None,
    native: dict | None = None, viewport: dict | None = None, width: str | int = '100%', height: str | int = 460) -> Chart:
    """Plot supplied columns directly; native ECharts options override presentation."""
    args=locals().copy()
    dt,XVar,YVar=_mapping_aliases(dt,XVar,YVar,data,x,y)
    for key in ('dt','XVar','YVar','data','x','y'):args.pop(key)

    # Unspecified optional choices preserve the semantic design defaults.
    args={k:v for k,v in args.items() if v is not None}
    return _finish_cartesian("scatter", dt, XVar, YVar, args)


def _mapping_aliases(dt,XVar,YVar,data,x,y):
    for old,new,key in ((dt,data,'data/dt'),(XVar,x,'x/XVar'),(YVar,y,'y/YVar')):
        if old is not None and new is not None:raise VIError('VI_ARGUMENT: supply '+key+' once')
    result=(dt if data is None else data,XVar if x is None else x,YVar if y is None else y)
    if any(v is None for v in result):raise VIError('VI_MAPPING: supply data, x and y')
    return result


def _blank_role(value):
    """True only for an omitted name. Tables compare equal to '' in Polars, so leave them alone."""
    if value is None:
        return True
    if isinstance(value, str):
        return value == ''
    if isinstance(value, (list, tuple)):
        return len(value) == 0
    return False


def _pick(canonical, alias, role, *, required=True):
    """Resolve one public role. The short name and the original name are the same role."""
    if canonical is not None and alias is not None:
        raise VIError('VI_ARGUMENT: supply '+role+' once')
    chosen=canonical if alias is None else alias
    if required and _blank_role(chosen):
        raise VIError('VI_ARGUMENT: supply '+role)
    return chosen
