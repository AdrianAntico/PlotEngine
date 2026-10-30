"""Autocompletable prepared-data constructors and reusable mixed layers."""
from __future__ import annotations
from copy import deepcopy
import math
from typing import Any, Sequence
import polars as pl
from ._data import frame, transport, identity, columns, VIError
from .core import Chart, JS
from .design import merge, design_option, DesignRegistry, theme_name, designs, _area_paint, _theme_design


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
        patch=dict(dataZoom=[dict(z,disabled=not active,**({'show':active} if z['type']=='slider' else {})) for z in zoom])
        if not native.get('grid') or isinstance(native.get('grid'),dict) and 'bottom' not in native['grid']:patch['grid']=dict(bottom=96 if active else base.get('grid',{}).get('bottom',65))
        if 'legend' not in native and ('legend' not in settings or settings.get('legend') in ('auto','bottom')):
            old=base.get('legend',{});bottom=settings.get('legend')=='bottom'
            patch['legend']=dict(bottom=50 if active else 0 if bottom else old.get('bottom',12),top='auto' if active or bottom else old.get('top','auto'))
        if 'dataZoom' not in (native.get('toolbox',{}).get('feature') or {}):patch['toolbox']=dict(feature=dict(dataZoom=dict(show=active,title=dict(zoom='Select range',back='Previous range'),**{('xAxisIndex' if horizontal else 'yAxisIndex'):'none'})))
        media.append(dict(query=query,option=patch))
    option['media']=list(option.get('media',[]))+media
    return option


def _cartesian(dt: Any, XVar: str, YVar: str | Sequence[str], *, kind: str,
               layers: list[dict] | None = None, group: str | None = None,
               stacked: bool = False, horizontal: bool = False, keys: str | list[str] | None = None,
               selection_group: str | None = None, selection: str = 'multiple', selection_scope: str = 'row', design: dict | str | None = None,
               registry: DesignRegistry | None = None, native: dict | None = None, theme: Any = None,
               width: str | int = '100%', height: str | int = 460, **settings: Any) -> Chart:
    design,registry=_theme_design(theme,design,registry)
    if design is None:
        design='studio'
        if registry is not None and 'studio' not in registry.inspect():
            payload=designs().to_dict();payload['entries'].update(registry.to_dict()['entries']);registry=DesignRegistry(payload)
    if isinstance(design,str) and registry is None:registry=designs()
    if layers is not None:_validate_layers(layers)
    tooltip_fields=settings.pop('tooltip_fields',None)
    if tooltip_fields is not None and (not isinstance(tooltip_fields,(list,tuple)) or not tooltip_fields or any(not isinstance(n,str) or not n for n in tooltip_fields)):
        raise VIError('VI_TOOLTIP: tooltip_fields requires nonempty column names')
    symbol_size=settings.pop('symbol_size',None)
    if symbol_size is not None and (isinstance(symbol_size,bool) or not isinstance(symbol_size,(int,float)) or not math.isfinite(symbol_size) or symbol_size<0):raise VIError('VI_STYLE: symbol_size must be a finite nonnegative number')
    line_settings={k:settings.pop(k) for k in ('show_symbol','smooth','line_width') if k in settings}
    for name in ('show_symbol','smooth'):
        if name in line_settings and type(line_settings[name]) is not bool:raise VIError('VI_STYLE: '+name+' requires a boolean')
    if 'line_width' in line_settings:
        v=line_settings['line_width']
        if type(v) not in (int,float) or not math.isfinite(v) or v<0:raise VIError('VI_STYLE: line_width requires a finite nonnegative number')
    d=frame(dt); ys=[YVar] if isinstance(YVar,str) else list(YVar)
    if not ys: raise VIError('VI_MAPPING: nonempty YVar required')
    ls=[dict(layer(y,kind,stack='total' if stacked else None),**line_settings) for y in ys]+deepcopy(layers or [])
    cols=list(dict.fromkeys([XVar]+[l['y'] for l in ls]+([group] if group else [])+list(tooltip_fields or [])))
    key_cols=[keys] if isinstance(keys,str) else list(keys or [])
    columns(d,cols+key_cols)
    original=d;key_dimension='.vi_selection_key'
    if selection not in ('multiple','single','none') or selection_scope not in ('row','entity'):raise VIError('VI_SELECTION: unsupported mode/scope')
    if key_cols:
        while key_dimension in d.columns:key_dimension+='_'
        encoded=identity(d,key_cols)
        if selection_scope=='row' and len(set(encoded))!=len(encoded):raise VIError("VI_SELECTION: duplicate row identities; use selection_scope='entity' for repeated entities")
        d=d.with_columns(pl.Series(key_dimension,encoded))
    schema={n:str(d.schema[n]) for n in dict.fromkeys(cols)}
    axis_type='category' if kind=='bar' or not d[XVar].dtype.is_numeric() else 'value'
    selected=registry.get(design) if isinstance(design,str) and registry else design if isinstance(design,dict) else None
    base=design_option(selected)
    option=merge(dict(tooltip=dict(trigger='axis' if kind!='scatter' else 'item'),legend=dict(show=len(ls)>1 or group is not None),
                         grid=dict(top=75,right=75,bottom=65,left=70,containLabel=True),xAxis=dict(type=axis_type),yAxis=dict(type='value')),base)
    sources=[];series=[]
    groups=d.partition_by(group,maintain_order=True) if group else [d]
    for gi,sub in enumerate(groups):
        g=sub[group][0] if group and sub.height else None
        src,sch=transport(sub,cols,text={XVar} if axis_type=='category' and (sub[XVar].dtype.is_integer() or isinstance(sub[XVar].dtype,pl.Decimal)) else set())
        if key_cols:
            src[key_dimension]=sub[key_dimension].to_list()
        sources.append(dict(id=f'vi:data:{gi}',dimensions=list(src),source=src))
        for j,l in enumerate(ls):
            s=dict(id=f'vi:{gi}:{j}:{l["y"]}',name=l.get('name') or (str(g)+' / ' if group else '')+l['y'],type='line' if l['type']=='area' else l['type'],
                   datasetIndex=gi,encode=dict(x=l['y'] if horizontal else XVar,y=XVar if horizontal else l['y']),
                   yAxisIndex=l.get('axis',0),showSymbol=l['type']=='scatter')
            if tooltip_fields is not None:s['encode']['tooltip']=list(tooltip_fields)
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
            series.append(merge(s,l.get('native',{})))
    semantic=registry.get(design) if isinstance(design,str) and registry else design if isinstance(design,dict) else {}
    if semantic and semantic.get('labels','auto')!='auto':
        for entry in series:entry['label']=dict(show=semantic['labels']=='all')
    dense=max((sub.height for sub in groups),default=0)>240 and any(s['type']=='line' for s in series)
    defaults=dict(tooltip=dict(confine=True,borderWidth=0,padding=[12,16]),toolbox=dict(show=True,right=20,top=18,itemSize=15,feature=dict(saveAsImage=dict(title='Save image',pixelRatio=2))))
    if dense and settings.get('zoom') is not False and not (selected and selected.get('interaction')=='quiet'):
        defaults['dataZoom']=[dict(type='inside',filterMode='none',xAxisIndex=0),dict(type='slider',filterMode='none',xAxisIndex=0,height=22,bottom=12)]
        defaults['grid']=dict(bottom=96)
        defaults['toolbox']['feature']['dataZoom']=dict(title=dict(zoom='Select range',back='Previous range'),yAxisIndex='none')
    option=merge(defaults,option)
    if dense and option.get('dataZoom') and 'bottom' not in (base.get('grid') or {}):option.setdefault('grid',{})['bottom']=96
    if dense and option.get('dataZoom'):option.setdefault('legend',{}).update(bottom=50,top='auto')
    for si,s in enumerate(series):
        declared=ls[si%len(ls)]
        if s['type'] in ('line','scatter'):s['emphasis']=merge(dict(focus='series' if len(series)>1 else 'self'),s.get('emphasis',{}))
        if s['type']=='line':
            if 'show_symbol' not in declared and 'showSymbol' not in declared.get('native',{}):s['showSymbol']=False if declared['type']=='area' else bool(key_cols) or groups[s['datasetIndex']].height<=48
            if axis_type=='category':s.setdefault('showAllSymbol','auto')
            s.setdefault('symbolSize',7);s.setdefault('emphasis',{}).setdefault('lineStyle',{}).setdefault('width',4)
        if s['type']=='bar':s['label']=merge(dict(show=d.height<=24 and all(l['type']=='bar' for l in ls),position='outside',color=base.get('textStyle',{}).get('color','#14253d')),s.get('label',{}));s.setdefault('labelLayout',dict(hideOverlap=True));s.setdefault('barMaxWidth',52);s.setdefault('emphasis',dict(focus='series' if len(series)>1 else 'self',itemStyle=dict(shadowBlur=12,shadowColor='rgba(20,40,70,0.18)')))
    # Series names at the last supplied point. Narrow viewports keep the legend
    # and drop the names so they do not cover the line. Explicit labels and
    # native endLabel still win.
    named=[s for s in series if s['type']=='line' and 'areaStyle' not in s]
    if 2<=len(named)<=6 and settings.get('labels') is not False and not horizontal:
        for s in named:
            if 'endLabel' not in s:s['endLabel']=dict(show=True,formatter='{a}',distance=8)
        grid=option.get('grid')
        if isinstance(grid,dict) and 'right' not in ((native or {}).get('grid') or {}):
            current=grid.get('right')
            grid['right']=max(current,120) if isinstance(current,(int,float)) and not isinstance(current,bool) else 120
        if 'media' not in (native or {}):
            option['media']=list(option.get('media') or [])+[dict(query=dict(maxWidth=420),option=dict(grid=dict(right=28),series=[dict(endLabel=dict(show=False)) for _ in series]))]
    option.update(dataset=sources,series=series)
    option=_adaptive_media(option,groups,ls,settings,native,selected,horizontal,base)
    if horizontal:option['xAxis'],option['yAxis']=option['yAxis'],option['xAxis']
    if any(l.get('axis')==1 for l in ls):
        a='xAxis' if horizontal else 'yAxis';option[a]=[option[a],merge(option[a],dict(position='top' if horizontal else 'right'))]
    recipe=dict(contract='visualizationintelligence.spec',version='1.0',family=dict(bar='Bars',line='Lines',area='Areas',scatter='Points')[kind],data='data',
                mapping=dict(XVar=XVar,YVar=ys),args=dict(width=width,height=height,**line_settings,**({'group':group} if group else {}),**({'orientation':'horizontal'} if horizontal and kind=='bar' else {}),**({'stack':'total'} if stacked else {}),**({'symbol_size':symbol_size} if symbol_size is not None else {}),**({'tooltip_fields':list(tooltip_fields)} if tooltip_fields is not None else {})),interactions=dict(**({'group':selection_group} if selection_group else {}),**({'selection':dict(keys=key_cols,mode=selection,scope=selection_scope)} if key_cols else {})),layers=[{('options' if k=='native' else k):v for k,v in l.items()} for l in deepcopy(layers or [])],native=deepcopy(native or {}),style=design if isinstance(design,dict) else {},design=design if isinstance(design,str) else None)
    # Null optional constructor arguments remain explicit and portable.
    controls=dict(renderer='canvas',theme=theme_name(selected.get('mode') if isinstance(selected,dict) else None),update='replace',connect=False)
    if selection_group:controls['group']=selection_group
    if isinstance(design,str) and registry and registry.inspect(design)['kind']=='theme':controls.update(theme=design,registerTheme=dict(name=design,theme=registry.inspect(design).get('native') or {}))
    c=Chart(option,controls=controls,metadata=dict(contract='visualizationintelligence.payload',version='0.1.1',roles=dict(x=XVar,y=ys),schema=schema),
            recipe=recipe,datasets={'data':original},width=width,height=height,designs=registry)
    return c.customize(native=native,**settings)


def Bars(dt: Any = None, XVar: str = None, YVar: str | Sequence[str] = None, *,
    data: Any = None, x: str | None = None, y: str | Sequence[str] | None = None, theme: Any = None, title: str | None = None,
    x_label: str | None = None, y_label: str | None = None, secondary_label: str | None = None,
    layers: list[dict] | None = None, group: str | None = None, stacked: bool = False,
    horizontal: bool = False, keys: str | list[str] | None = None, selection_group: str | None = None,
    selection: str = 'multiple', selection_scope: str = 'row',
    legend: bool | str | None = None, tooltip: bool | None = None, tooltip_fields: list[str] | None = None, labels: bool | None = None, zoom: bool | None = None,
    palette: list[str] | None = None, font_size: int | None = None, font_family: str | None = None,
    padding: int | dict | None = None, xlim: tuple | None = None, ylim: tuple | None = None,
    x_formatter: str | JS | None = None, y_formatter: str | JS | None = None,
    secondary_formatter: str | JS | None = None, tooltip_formatter: str | JS | None = None, tooltip_digits: int | None = None,
    background: str | None = None, foreground: str | None = None,
    design: dict | str | None = None, registry: DesignRegistry | None = None,
    on_click: JS | None = None, on_hover: JS | None = None, description: str | None = None,
    native: dict | None = None, width: str | int = '100%', height: str | int = 460) -> Chart:
    """Plot supplied columns directly; native ECharts options override presentation."""
    args=locals().copy()
    dt,XVar,YVar=_mapping_aliases(dt,XVar,YVar,data,x,y)
    for key in ('dt','XVar','YVar','data','x','y'):args.pop(key)

    # Unspecified optional choices preserve the semantic design defaults.
    args={k:v for k,v in args.items() if v is not None}
    return _cartesian(dt,XVar,YVar,kind="bar",**args)


def Lines(dt: Any = None, XVar: str = None, YVar: str | Sequence[str] = None, *,
    data: Any = None, x: str | None = None, y: str | Sequence[str] | None = None, theme: Any = None, title: str | None = None,
    x_label: str | None = None, y_label: str | None = None, secondary_label: str | None = None,
    layers: list[dict] | None = None, group: str | None = None, stacked: bool = False,
    fill_opacity: float | None = None, area_gradient: bool | None = None,
    show_symbol: bool | None = None, symbol_size: float | None = None, smooth: bool | None = None, line_width: float | None = None,
    horizontal: bool = False, keys: str | list[str] | None = None, selection_group: str | None = None,
    selection: str = 'multiple', selection_scope: str = 'row',
    legend: bool | str | None = None, tooltip: bool | None = None, tooltip_fields: list[str] | None = None, labels: bool | None = None, zoom: bool | None = None,
    palette: list[str] | None = None, font_size: int | None = None, font_family: str | None = None,
    padding: int | dict | None = None, xlim: tuple | None = None, ylim: tuple | None = None,
    x_formatter: str | JS | None = None, y_formatter: str | JS | None = None,
    secondary_formatter: str | JS | None = None, tooltip_formatter: str | JS | None = None, tooltip_digits: int | None = None,
    background: str | None = None, foreground: str | None = None,
    design: dict | str | None = None, registry: DesignRegistry | None = None,
    on_click: JS | None = None, on_hover: JS | None = None, description: str | None = None,
    native: dict | None = None, width: str | int = '100%', height: str | int = 460) -> Chart:
    """Plot supplied columns directly; native ECharts options override presentation."""
    args=locals().copy()
    dt,XVar,YVar=_mapping_aliases(dt,XVar,YVar,data,x,y)
    for key in ('dt','XVar','YVar','data','x','y'):args.pop(key)

    # Unspecified optional choices preserve the semantic design defaults.
    args={k:v for k,v in args.items() if v is not None}
    return _cartesian(dt,XVar,YVar,kind="line",**args)


def Areas(dt: Any = None, XVar: str = None, YVar: str | Sequence[str] = None, *,
    data: Any = None, x: str | None = None, y: str | Sequence[str] | None = None, theme: Any = None, title: str | None = None,
    x_label: str | None = None, y_label: str | None = None, secondary_label: str | None = None,
    layers: list[dict] | None = None, group: str | None = None, stacked: bool = False,
    fill_opacity: float | None = None, area_gradient: bool | None = None,
    show_symbol: bool | None = None, symbol_size: float | None = None, smooth: bool | None = None, line_width: float | None = None,
    horizontal: bool = False, keys: str | list[str] | None = None, selection_group: str | None = None,
    selection: str = 'multiple', selection_scope: str = 'row',
    legend: bool | str | None = None, tooltip: bool | None = None, tooltip_fields: list[str] | None = None, labels: bool | None = None, zoom: bool | None = None,
    palette: list[str] | None = None, font_size: int | None = None, font_family: str | None = None,
    padding: int | dict | None = None, xlim: tuple | None = None, ylim: tuple | None = None,
    x_formatter: str | JS | None = None, y_formatter: str | JS | None = None,
    secondary_formatter: str | JS | None = None, tooltip_formatter: str | JS | None = None, tooltip_digits: int | None = None,
    background: str | None = None, foreground: str | None = None,
    design: dict | str | None = None, registry: DesignRegistry | None = None,
    on_click: JS | None = None, on_hover: JS | None = None, description: str | None = None,
    native: dict | None = None, width: str | int = '100%', height: str | int = 460) -> Chart:
    """Plot supplied columns directly; native ECharts options override presentation."""
    args=locals().copy()
    dt,XVar,YVar=_mapping_aliases(dt,XVar,YVar,data,x,y)
    for key in ('dt','XVar','YVar','data','x','y'):args.pop(key)

    # Unspecified optional choices preserve the semantic design defaults.
    args={k:v for k,v in args.items() if v is not None}
    return _cartesian(dt,XVar,YVar,kind="area",**args)


def Points(dt: Any = None, XVar: str = None, YVar: str | Sequence[str] = None, *,
    data: Any = None, x: str | None = None, y: str | Sequence[str] | None = None, theme: Any = None, title: str | None = None,
    x_label: str | None = None, y_label: str | None = None, secondary_label: str | None = None,
    layers: list[dict] | None = None, group: str | None = None, stacked: bool = False, symbol_size: float | None = None,
    horizontal: bool = False, keys: str | list[str] | None = None, selection_group: str | None = None,
    selection: str = 'multiple', selection_scope: str = 'row',
    legend: bool | str | None = None, tooltip: bool | None = None, tooltip_fields: list[str] | None = None, labels: bool | None = None, zoom: bool | None = None,
    palette: list[str] | None = None, font_size: int | None = None, font_family: str | None = None,
    padding: int | dict | None = None, xlim: tuple | None = None, ylim: tuple | None = None,
    x_formatter: str | JS | None = None, y_formatter: str | JS | None = None,
    secondary_formatter: str | JS | None = None, tooltip_formatter: str | JS | None = None, tooltip_digits: int | None = None,
    background: str | None = None, foreground: str | None = None,
    design: dict | str | None = None, registry: DesignRegistry | None = None,
    on_click: JS | None = None, on_hover: JS | None = None, description: str | None = None,
    native: dict | None = None, width: str | int = '100%', height: str | int = 460) -> Chart:
    """Plot supplied columns directly; native ECharts options override presentation."""
    args=locals().copy()
    dt,XVar,YVar=_mapping_aliases(dt,XVar,YVar,data,x,y)
    for key in ('dt','XVar','YVar','data','x','y'):args.pop(key)

    # Unspecified optional choices preserve the semantic design defaults.
    args={k:v for k,v in args.items() if v is not None}
    return _cartesian(dt,XVar,YVar,kind="scatter",**args)


def _mapping_aliases(dt,XVar,YVar,data,x,y):
    for old,new,key in ((dt,data,'data/dt'),(XVar,x,'x/XVar'),(YVar,y,'y/YVar')):
        if old is not None and new is not None:raise VIError('VI_ARGUMENT: supply '+key+' once')
    result=(dt if data is None else data,XVar if x is None else x,YVar if y is None else y)
    if any(v is None for v in result):raise VIError('VI_MAPPING: supply data, x and y')
    return result
