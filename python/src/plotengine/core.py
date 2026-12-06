"""Retained Python chart lifecycle. Rendering and live application are explicit."""
from __future__ import annotations
import math
from copy import deepcopy, copy
import contextvars
from dataclasses import dataclass
import json
from pathlib import Path
from typing import Any
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED, BadZipFile
import polars as pl
from ._data import VIError, encode_frame, decode_frame
from .design import merge, design_option, DesignRegistry, theme_name, designs, palette_series, native_overlay, _theme_design, _option_schema
from .basis import refuse as _refuse_native

# A Save archive does not follow the clock. Two saves of one chart are the same bytes.
_ARCHIVE_TIME = (1980, 1, 1, 0, 0, 0)


def _write_archive(path, members) -> None:
    """Write one zip. Time, order, mode, and compression are fixed.

    ``members`` is ``(name, payload)``. Names are stored in sorted order.
    The entry time is 1980-01-01, the mode is 0644, and compression is
    deflate at level 6.
    """
    with ZipFile(path, "w") as archive:
        for name, payload in sorted(members, key=lambda item: item[0]):
            info = ZipInfo(filename=name, date_time=_ARCHIVE_TIME)
            info.compress_type = ZIP_DEFLATED
            info._compresslevel = 6
            info.external_attr = 0o644 << 16
            info.create_system = 3
            info.flag_bits = 0
            info.extra = b""
            archive.writestr(info, payload)


# Session authorization. A copied context or a closed scope keeps its own value.
_trust: contextvars.ContextVar[bool] = contextvars.ContextVar('plotengine_trust', default=False)
_library_js: contextvars.ContextVar[int] = contextvars.ContextVar('plotengine_library_js', default=0)


def trust_enabled() -> bool:
    return bool(_trust.get())


class _TrustScope:
    """Restores the previous session value when closed or when the with-block ends."""
    def __init__(self, token: contextvars.Token):
        self._token = token
        self._closed = False
    def close(self) -> None:
        if not self._closed:
            _trust.reset(self._token)
            self._closed = True
    def __enter__(self) -> '_TrustScope':
        return self
    def __exit__(self, exc_type, exc, tb) -> bool:
        self.close()
        return False


def configure(*, trust: bool) -> _TrustScope:
    """Authorize executable JavaScript for this context. The default is False.

    True permits vi.JS(), imported ``{javascript:}`` callbacks, and custom
    executable renderers in this context only. Use it when the developer trusts
    the code source. A copied context does not see this value. Hosted
    applications should enter and close the returned scope for each request.
    Saved specifications do not store the setting, and a JSON ``trust`` field
    does not enable execution.
    """
    if type(trust) is not bool:
        raise VIError('VI_TRUST: trust requires True or False')
    return _TrustScope(_trust.set(trust))


def library_js(code: str) -> 'JS':
    """Package-authored painter. It does not authorize imported specifications."""
    token = _library_js.set(_library_js.get() + 1)
    try:
        return JS(code)
    finally:
        _library_js.reset(token)


def authorized_js(code: str) -> 'JS':
    """Build a callback the current call has already admitted."""
    js = library_js(code)
    object.__setattr__(js, '_origin', 'authorized')
    return js


@dataclass(frozen=True)
class JS:
    """Explicit JavaScript expression. Ordinary strings are never executed."""
    javascript: str
    def __post_init__(self) -> None:
        if _library_js.get() > 0:
            object.__setattr__(self, '_origin', 'library')
            return
        if _trust.get():
            object.__setattr__(self, '_origin', 'authorized')
            return
        raise VIError('VI_CALLBACK: executable JavaScript requires Trust(True)')


def _without_forged_trust(value: Any) -> Any:
    """A raw envelope cannot carry ``trust`` onto the browser wire."""
    if isinstance(value, JS):
        return value
    if isinstance(value, dict):
        if isinstance(value.get('javascript'), str) and set(value) <= {'javascript', 'trust'}:
            return {'javascript': value['javascript']}
        return {k: _without_forged_trust(v) for k, v in value.items()}
    if isinstance(value, list):
        return [_without_forged_trust(v) for v in value]
    if isinstance(value, tuple):
        return tuple(_without_forged_trust(v) for v in value)
    return value


def dumps(value: Any, *, host_trust: bool = False) -> str:
    if host_trust:
        value = _without_forged_trust(value)
    def default(v):
        if isinstance(v, JS):
            payload={'javascript':v.javascript}
            if host_trust: payload['trust']='host'
            return payload
        raise TypeError(f'VI_JSON: unsupported {type(v).__name__}')
    try:
        text = json.dumps(value, default=default, ensure_ascii=False, allow_nan=False, separators=(',', ':'))
    except ValueError as error:
        if "Out of range float" in str(error):
            raise VIError("VI_NONFINITE: NaN/Infinity cannot be transported losslessly; supply explicit nulls") from error
        raise
    return text.replace('<', '\u003c').replace('\u2028', '\u2028').replace('\u2029', '\u2029')

def eval_paths(value: Any, path: list | None = None) -> list[list]:
    path=[] if path is None else path
    if isinstance(value,int) and abs(value)>2**53-1:raise VIError('VI_INTEGER: native values exceed JavaScript safe integers; use explicit strings or upstream conversion')
    if isinstance(value,JS):return [path]
    if isinstance(value,dict):return [p for k,v in value.items() for p in eval_paths(v,path+[k])]
    if isinstance(value,(list,tuple)):return [p for i,v in enumerate(value) for p in eval_paths(v,path+[i])]
    return []

_UNSET = object()

def _axes(option: dict, patch: dict) -> dict:
    out = dict(option)
    for k,v in patch.items():
        if k in ('xAxis','yAxis') and k not in out and not any(t in out for t in ('xAxis','yAxis','grid')): continue
        if k in ('xAxis','yAxis') and isinstance(out.get(k),list) and isinstance(v,dict):
            primary=bool(set(v)&{'name','min','max'}) or 'formatter' in v.get('axisLabel',{})
            out[k]=[merge(a,v) if i==0 or not primary else a for i,a in enumerate(out[k])]
        elif isinstance(out.get(k),dict) and isinstance(v,dict): out[k]=merge(out[k],v)
        else: out[k]=deepcopy(v)
    return out

def presentation_patch(before: dict,after: dict) -> dict:
    """Small native presentation patch; supplied observations never enter it."""
    patch={}
    for k,v in after.items():
        if k=='dataset':
            if before.get(k) is not v:raise VIError('VI_LIVE_STYLE: data changed; use update()')
            continue
        if k=='series':
            old=before.get(k,[])
            if len(old)!=len(v):raise VIError('VI_LIVE_STYLE: series count changed; use update()')
            changes=[];modified=False
            for a,b in zip(old,v):
                item={'id':a['id']} if a.get('id') is not None else {}
                for field,value in b.items():
                    if field in set(_option_schema()['representation_policy']['scientific_series_fields']) | set(_option_schema()['representation_policy']['persistent_component_fields']):
                        if a.get(field) is not value and a.get(field)!=value:raise VIError('VI_LIVE_STYLE: mapping/data changed; use update()')
                    elif a.get(field) is not value and a.get(field)!=value:item[field]=value;modified=True
                changes.append(item)
            if modified:patch[k]=changes
        elif before.get(k) is not v and before.get(k)!=v:patch[k]=v
    return patch

def _archive_view_state(chart):
    """Existing archive envelope UI state; never scientific metadata/spec data."""
    from .experience import Composition
    if isinstance(chart,Composition):
        children=[_archive_view_state(c) for c in chart.charts]
        return dict(version=1,children=children) if any(c is not None for c in children) else None
    keys=getattr(chart,'_selection_keys',None)
    return dict(version=1,selection=list(keys)) if keys is not None else None

def _restore_archive_view_state(chart,state):
    from .experience import Composition
    if state is None:return chart
    if not isinstance(state,dict) or type(state.get('version')) is not int or state['version']!=1:
        raise VIError('VI_VIEW_STATE: unsupported saved UI state')
    if isinstance(chart,Composition):
        if set(state)!={'version','children'} or not isinstance(state['children'],list) or len(state['children'])!=len(chart.charts):
            raise VIError('VI_VIEW_STATE: saved view layout does not match the retained display')
        return Composition([_restore_archive_view_state(c,v) for c,v in zip(chart.charts,state['children'])],kind=chart.kind,columns=chart.columns,titles=chart.titles,height=chart.height,width=chart.width,label=chart.label,partitioned=chart.partitioned,**chart._placement_args)
    keys=state.get('selection')
    if set(state)!={'version','selection'} or not isinstance(keys,list) or any(not isinstance(k,str) for k in keys):
        raise VIError('VI_VIEW_STATE: selected identity keys must be strings')
    out=copy(chart);out._selection_keys=tuple(keys);return out

def _compile_data_update(chart, specification, datasets):
    """Rebind supplied registries by existing typed frame key, never ordinal."""
    from .spec import from_spec
    from .experience import Composition
    def seed(node):
        if node.get('frames'):node['frames']['index']=1
        for child in node.get('children',[]):seed(child)
    seed(specification)
    result=from_spec(specification,datasets,designs=chart._designs,trust_javascript=True)
    def reconcile(before,after):
        if isinstance(before,Composition):
            return Composition([reconcile(a,b) for a,b in zip(before.charts,after.charts)],kind=after.kind,
                columns=after.columns,titles=after.titles,height=before.height,width=before.width,label=after.label,partitioned=after.partitioned,**after._placement_args)
        if before._frames:
            key=before._frames['keys'][before._frames['index']-1]
            try:position=after._frames['keys'].index(key)+1
            except (ValueError,KeyError,TypeError):
                raise VIError('VI_UPDATE_POSITION: retained typed supplied state is absent; use chart._evolve(data=..., index=...) to choose an explicit supplied position') from None
            after=after._evolve(index=position)
        after.width=before.width;after.height=before.height
        return after
    return reconcile(chart,result)


class Chart:
    """Immutable edits produce retained charts; they do not update a live browser."""
    def __init__(self, option: dict, *, controls: dict | None = None, metadata: dict | None = None,
                 recipe: dict | None = None, datasets: dict[str,pl.DataFrame] | None = None,
                 frames: dict | None = None, width: str | int = '100%', height: str | int = 460,
                 designs: DesignRegistry | None = None):
        if not isinstance(option,dict): raise VIError('VI_OPTION: native option object required')
        self._option=option; self._controls=controls or {}; self._metadata=metadata
        self._recipe=recipe; self._datasets=datasets or {};self._frames=frames
        self._frame_ops=[];self._selection_keys=None
        self.width=width;self.height=height;self._designs=designs or DesignRegistry()
    @property
    def option(self) -> dict: return deepcopy(self._option)
    @property
    def metadata(self) -> dict | None: return deepcopy(self._metadata)
    def inspect(self) -> dict:
        """Describe the retained recipe; this never reads a live browser.

        view_state is the existing saved selection envelope, or None when no
        selection was retained. position is the authored/captured supplied frame,
        not a playback observation. Returned values may be edited independently.
        """
        position=None
        if self._frames:
            fr=self._frames;index=fr.get('index',1)
            if type(index) is int and 1<=index<=len(fr.get('frames',[])):
                at=index-1;keys=fr.get('keys',());labels=fr.get('labels',())
                metadata=fr['frames'][at].get('metadata') or {}
                position=dict(index=index,count=len(fr['frames']),
                    key=deepcopy(keys[at]) if at<len(keys) else None,
                    label=deepcopy(labels[at]) if at<len(labels) else None,
                    coordinate=deepcopy((metadata.get('frame') or {}).get('key')))
        return dict(family=self._recipe.get('family','native') if self._recipe else 'native',binding='retained; no live browser update',
                    series=[dict(id=s.get('id'),type=s.get('type')) for s in self._option.get('series',[])],
                    datasets={k:{'rows':v.height,'schema':{n:str(t) for n,t in v.schema.items()}} for k,v in self._datasets.items()},
                    metadata=self.metadata,frames=len(self._frames['frames']) if self._frames else 0,
                    view_state=_archive_view_state(self),position=position,
                    mapping=deepcopy(self._recipe.get('mapping',{})) if self._recipe else {},
                    native_keys=list(self._option),design=self._recipe.get('design') if self._recipe else None,
                    handlers=[v['event'] for v in self._controls.get('on',[])])
    def _customize(self, *, title: Any = _UNSET, x_label: Any = _UNSET, y_label: Any = _UNSET,
                  secondary_label: Any = _UNSET, z_label: Any = _UNSET, legend: Any = _UNSET, tooltip: Any = _UNSET,
                  palette: Any = _UNSET, font_size: Any = _UNSET, font_family: Any = _UNSET,
                  background: Any = _UNSET, foreground: Any = _UNSET, padding: Any = _UNSET,
                  labels: Any = _UNSET, fill_opacity: Any = _UNSET, area_gradient: Any = _UNSET, symbol_size: Any = _UNSET, show_symbol: Any = _UNSET, line_width: Any = _UNSET, zoom: Any = _UNSET, xlim: Any = _UNSET, ylim: Any = _UNSET, zlim: Any = _UNSET,
                  x_formatter: Any = _UNSET, y_formatter: Any = _UNSET, z_formatter: Any = _UNSET, secondary_formatter: Any = _UNSET, tooltip_formatter: Any = _UNSET, tooltip_digits: Any = _UNSET, description: Any = _UNSET,
                  design: Any = _UNSET, theme: Any = _UNSET, series: Any = _UNSET, line_type: Any = _UNSET, on_click: Any = _UNSET, on_hover: Any = _UNSET,
                  native: dict | None = None) -> 'Chart':
        if native:
            _refuse_native(native)
        values={k:v for k,v in locals().items() if k not in ('self','native') and v is not _UNSET}
        active_registry=self._designs
        if theme is not _UNSET:
            chosen,active_registry=_theme_design(theme,None if design is _UNSET else design,active_registry)
            values.pop('theme',None);values['design']=chosen
        values.pop('series',None);values.pop('line_type',None)
        target=None;target_identity=None
        if series is not _UNSET:
            if not isinstance(series,str) or not series:raise VIError('VI_SERIES: supply one exact series name or id')
            hits=[i for i,s in enumerate(self._option.get('series',[])) if s.get('id')==series]
            target_identity='id'
            if not hits:
                hits=[i for i,s in enumerate(self._option.get('series',[])) if s.get('name')==series];target_identity='name'
            if len(hits)!=1:raise VIError('VI_SERIES: target is missing or ambiguous; use an exact stable id')
            target=hits[0]
        if line_type is not _UNSET and line_type not in ('solid','dashed','dotted'):raise VIError('VI_STYLE: line_type is solid, dashed or dotted')
        patch={}; controls=dict(self._controls)
        if 'design' in values:
            registry=active_registry
            if isinstance(values['design'],str) and values['design'] not in registry.inspect():
                payload=designs().to_dict();payload['entries'].update(registry.to_dict()['entries'])
                registry=DesignRegistry(payload)
            d=values['design'];d=registry.get(d) if isinstance(d,str) else d
            patch=design_option(d)
            if self._recipe is None and d.get('interaction')!='quiet' and self._option.get('toolbox'):
                patch['toolbox']=merge(patch.get('toolbox',{}),self._option['toolbox'])
            for axis,base in [('xAxis3D','xAxis'),('yAxis3D','yAxis'),('zAxis3D','yAxis')]:
                if axis in self._option and isinstance(patch.get(base),dict):patch[axis]=deepcopy(patch[base])
            named=isinstance(values['design'],str)
            record=registry.inspect(values['design']) if isinstance(values['design'],str) else None
            if record and record.get('kind')=='theme':
                controls['theme']=values['design']
                controls['registerTheme']=dict(name=values['design'],theme=record.get('native') or {})
            else:
                controls['theme']=theme_name(d.get('mode') if isinstance(d,dict) else None)
        for field in ('x_formatter','y_formatter','z_formatter','secondary_formatter'):
            if isinstance(values.get(field), str) and values[field] == 'currency':
                raise VIError("VI_FORMATTER: currency requires an explicit supplied unit; use a template such as '{value} USD' or a trusted formatter")
        if title is not _UNSET: patch=merge(patch,{'title':{'text':title or ''}})
        for n,k in [('x_label','xAxis'),('y_label','yAxis'),('x_formatter','xAxis'),('y_formatter','yAxis'),('z_label','zAxis3D'),('z_formatter','zAxis3D')]:
            if n in values:
                p={'name':values[n] or ''} if n.endswith('label') else {'axisLabel':{'formatter':values[n]}}
                # ECharts' end-position default clips an ordinary horizontal
                # axis name at the edge of a responsive panel.
                if n=='x_label':
                    axis=self._option.get('xAxis') or {}
                    formatter=(axis.get('axisLabel') or {}).get('formatter') if isinstance(axis,dict) else None
                    calendar=isinstance(formatter,JS) and getattr(formatter,'_origin',None)=='library' and '/*viCalendarDate*/' in formatter.javascript
                    p.update(nameLocation='middle',nameGap=60 if calendar else 48)
                patch=merge(patch,{k:p})
                if k+'3D' in self._option: patch[k+'3D']=merge(patch.get(k+'3D',{}),p)
        for n,key in [('font_size','fontSize'),('font_family','fontFamily'),('foreground','color')]:
            if n in values: patch.setdefault('textStyle',{})[key]=values[n]
        if foreground is not _UNSET:
            for axis in ('xAxis','yAxis','xAxis3D','yAxis3D','zAxis3D'):
                if axis in self._option: patch[axis]=merge(patch.get(axis,{}),dict(axisLabel=dict(color=foreground),nameTextStyle=dict(color=foreground)))
        if legend is not _UNSET:
            if isinstance(legend,str):
                if legend not in ('auto','none','top','bottom','left','right'):
                    raise VIError('VI_LEGEND: use a boolean, None, auto, none, top, bottom, left or right')
                if legend=='none':patch['legend']={'show':False}
                elif legend=='auto':
                    selected=d if 'design' in values else self._designs.get(self._recipe['design']) if self._designs and self._recipe and self._recipe.get('design') else (self._recipe or {}).get('style',{})
                    automatic=design_option(selected).get('legend',{})
                    patch['legend']={k:deepcopy(automatic.get(k)) for k in ('left','right','top','bottom')}
                    patch['legend']['orient']=automatic.get('orient','horizontal')
                    if 'show' in automatic:patch['legend']['show']=automatic['show']
                    elif self._recipe and 'xAxis' in self._option and 'yAxis' in self._option:
                        patch['legend']['show']=len(self._option.get('series',[]))>1 or (self._recipe.get('args',{}).get('group') is not None)
                else:
                    vertical=legend in ('left','right')
                    patch['legend']=dict(show=True,orient='vertical' if vertical else 'horizontal',
                        left=None if vertical else 'center',right=None,top='middle' if vertical else None,bottom=None)
                    patch['legend'][legend]=0
            elif legend is None or isinstance(legend,bool):patch['legend']={'show':bool(legend)}
            else:raise VIError('VI_LEGEND: use a boolean, None or a named position')
        for n,key in [('tooltip','tooltip'),('background','backgroundColor'),('palette','color')]:
            if n in values:
                patch[key]=merge(patch.get(key,{}),{'show':bool(values[n])}) if n=='tooltip' else values[n]
        if padding is not _UNSET:
            grid='grid3D' if 'grid3D' in self._option else 'grid'
            if isinstance(padding,(int,float)): patch[grid]={k:padding for k in ('top','right','bottom','left')}
            elif isinstance(padding,dict): patch[grid]=padding
            else: raise VIError('VI_PADDING: supply a number or named grid padding')
        for n,axis in [('xlim','xAxis'),('ylim','yAxis'),('zlim','zAxis3D')]:
            if n in values:
                if axis+'3D' in self._option:axis+='3D'
                if axis=='zAxis3D' and axis not in self._option:raise VIError('VI_AXIS: z limits require a 3D chart')
                v=values[n]
                if v is not None and len(v)!=2: raise VIError('VI_LIMITS: supply two limits or None')
                patch[axis]=merge(patch.get(axis,{}),dict(min=v[0] if v else None,max=v[1] if v else None))
        if tooltip_formatter is not _UNSET:patch.setdefault('tooltip',{})['formatter']=tooltip_formatter
        if tooltip_digits is not _UNSET:
            if tooltip_digits is not None and (not isinstance(tooltip_digits,int) or not 0<=tooltip_digits<=17):raise VIError('VI_TOOLTIP: digits must be 0..17 or None')
            patch.setdefault('tooltip',{})['valueFormatter']=library_js("function(v){return typeof v==='number'&&isFinite(v)?v.toFixed("+str(tooltip_digits)+"):v;}") if tooltip_digits is not None else None
        if description is not _UNSET:
            current=self._option.get('aria') if isinstance(self._option.get('aria'),dict) else {}
            patch['aria']=merge(current,dict(enabled=True,label=dict(description=description or '')))
        if zoom is not _UNSET:
            from .navigation import category_zoom, explicit_datazoom, zoom_mode
            applied=category_zoom(zoom, self._option, self._recipe)
            patch['dataZoom']=explicit_datazoom(applied)
            zoom_choice=zoom_mode(applied)
        else: zoom_choice=None
        source=dict(self._option)
        if 'media' in source:source['media']=deepcopy(source['media'])
        out=_axes(source,patch)
        if palette is not _UNSET and isinstance(out.get('visualMap'),dict) and out['visualMap'].get('id')=='vi-theme-value':out.pop('visualMap')
        if palette is not _UNSET or 'design' in values:
            active=d if 'design' in values else self._designs.get(self._recipe['design']) if self._designs and self._recipe and self._recipe.get('design') else (self._recipe or {}).get('style',{})
            colors=palette if palette is not _UNSET else (active or {}).get('colors')
            if colors:out=palette_series(out,colors,fill=(active or {}).get('fill','flat'),recipe=self._recipe,intensity_explicit=palette is not _UNSET)
        if labels is not _UNSET:
            out['series']=[merge(s,dict(label=dict(show=bool(labels)))) for s in out.get('series',[])]
        for field,value in [('symbol_size',symbol_size),('show_symbol',show_symbol),('line_width',line_width),('line_type',line_type)]:
            if value is _UNSET:continue
            if field=='show_symbol':
                if type(value) is not bool:raise VIError('VI_STYLE: show_symbol requires a boolean')
            elif field=='line_type':pass
            elif type(value) not in (int,float) or not math.isfinite(value) or value<0:
                raise VIError('VI_STYLE: '+field+' requires a finite nonnegative number')
            eligible=[i for i,s in enumerate(out.get('series',[])) if s.get('type') in (('line','scatter') if field=='symbol_size' else ('line',))]
            if target is not None:eligible=[i for i in eligible if i==target]
            if not eligible:raise VIError('VI_STYLE: '+field+' requires an existing Cartesian '+('line/scatter' if field=='symbol_size' else 'line')+' series')
            out['series']=list(out['series'])
            for i in eligible:
                style={'lineStyle':{('width' if field=='line_width' else 'type'):value}} if field in ('line_width','line_type') else {('showSymbol' if field=='show_symbol' else 'symbolSize'):value}
                out['series'][i]=merge(out['series'][i],style)
        if fill_opacity is not _UNSET or area_gradient is not _UNSET:
            if fill_opacity is not _UNSET and (type(fill_opacity)not in (int,float) or not math.isfinite(fill_opacity) or not 0<=fill_opacity<=1):raise VIError('VI_STYLE: fill_opacity requires a number in [0,1]')
            if area_gradient is not _UNSET and type(area_gradient)is not bool:raise VIError('VI_STYLE: area_gradient requires a boolean')
            eligible=[i for i,s in enumerate(out.get('series',[]))if s.get('type')=='line'and 'areaStyle'in s and (target is None or target==i)]
            if not eligible:raise VIError('VI_STYLE: fill settings require an existing area series')
            from .design import _area_paint
            out['series']=list(out['series'])
            for i in eligible:
                s=out['series'][i];style={}
                if fill_opacity is not _UNSET:style['opacity']=fill_opacity
                if area_gradient is not _UNSET:
                    color=s.get('lineStyle',{}).get('color')or s.get('itemStyle',{}).get('color')or out.get('color',['#2563eb'])[i%len(out.get('color',['#2563eb']))]
                    if not isinstance(color,str):raise VIError('VI_STYLE: gradient requires a solid series color; use native areaStyle for custom paints')
                    style['color']=_area_paint(color,'gradient'if area_gradient else 'flat')
                out['series'][i]=merge(s,dict(areaStyle=style))
        if secondary_label is not _UNSET:
            axes=out.get('yAxis',{});axes=axes if isinstance(axes,list) else [axes]
            if len(axes)<2: axes=[*axes,dict(type='value')]
            out['yAxis']=[axes[0],merge(axes[1],dict(name=secondary_label or '',nameLocation='middle',nameGap=50,nameRotate=90)),*axes[2:]]
        if secondary_formatter is not _UNSET:
            axes=out.get('yAxis')
            if not isinstance(axes,list) or len(axes)<2:raise VIError('VI_AXIS: secondary formatter requires a secondary axis')
            out['yAxis']=[axes[0],merge(axes[1],dict(axisLabel=dict(formatter=secondary_formatter))),*axes[2:]]
        for n,event in [('on_click','click'),('on_hover','mouseover')]:
            if n in values:
                fn=values[n]
                if fn is not None and not isinstance(fn,JS): raise VIError('VI_CALLBACK: wrap trusted JavaScript with vi.JS')
                controls['on']=[v for v in controls.get('on',[]) if v['event']!=event]
                if fn is not None: controls['on'].append(dict(event=event,handler=fn,query=None))
        targeted=None
        if target is not None:
            s=out['series'][target];targeted={k:deepcopy(s[k]) for k in (target_identity,'lineStyle','areaStyle','symbolSize','showSymbol') if k in s}
            for key in ('line_width','symbol_size','show_symbol','fill_opacity','area_gradient'):values.pop(key,None)
        elif line_type is not _UNSET:
            # Global line dash is retained through existing native style patches.
            targeted=[{k:deepcopy(s[k]) for k in ('id','lineStyle') if k in s} for s in out.get('series',[]) if s.get('type')=='line']
        # Explicit navigation choices retire generated navigator presentation,
        # while authored media and native options keep their existing priority.
        authored=merge(self._recipe.get('native',{}) if self._recipe else {},native or {})
        if zoom is not _UNSET:
            branches=[]
            for branch in deepcopy(out.get('media',[])):
                zooms=branch.get('option',{}).get('dataZoom',[])
                generated=isinstance(zooms,list) and any(isinstance(z,dict) and str(z.get('id','')).startswith('vi-adaptive-') for z in zooms)
                if zoom_choice=='none' and generated and 'media' not in authored:continue
                branch.setdefault('option',{})['dataZoom']=deepcopy(out.get('dataZoom',[]))
                if zoom_choice in ('x','both') and generated and 'media' not in authored and 'legend' not in authored:
                    position=values.get('legend',self._recipe.get('args',{}).get('legend') if self._recipe else None)
                    if position in (None,'auto','bottom',True):branch['option'].setdefault('legend',{}).update(top='auto',bottom=50)
                branches.append(branch)
            out['media']=branches
            # _axes copies only the option envelope. Own the nested objects
            # before a zoom choice writes into them, so the source chart stays
            # byte-for-byte unchanged.
            def own(key):
                current=out.get(key)
                if isinstance(current,dict):out[key]=deepcopy(current)
                elif current is None:out[key]={}
                return out[key]
            if self._recipe and 'xAxis' in out and 'yAxis' in out:
                selected=d if 'design' in values else self._designs.get(self._recipe['design']) if self._designs and self._recipe.get('design') else self._recipe.get('style',{})
                automatic=design_option(selected)
                feature=deepcopy(automatic.get('toolbox',{}).get('feature',{}).get('dataZoom',dict(show=zoom_choice!='none')))
                if 'show' not in feature: feature['show']=zoom_choice!='none'
                if zoom_choice=='y': feature['xAxisIndex']='none'
                elif zoom_choice=='both':
                    feature.pop('xAxisIndex',None); feature.pop('yAxisIndex',None)
                feature.setdefault('filterMode','none')
                own('toolbox').setdefault('feature',{})['dataZoom']=feature
                if zoom_choice!='none': own('toolbox').setdefault('feature',{}).setdefault('restore',dict(title='Reset view'))
            if zoom_choice in ('x','both') and self._recipe and 'xAxis' in out and 'yAxis' in out:
                args=merge(self._recipe.get('args',{}),values)
                if args.get('padding') is None and 'grid' not in authored and isinstance(out.get('grid'),(dict,type(None))):own('grid')['bottom']=96
                if args.get('legend') in (None,'auto','bottom',True) and 'legend' not in authored and isinstance(out.get('legend'),(dict,type(None))):
                    own('legend').update(top='auto',bottom=50)
            if zoom_choice in ('y','both') and self._recipe and 'xAxis' in out and 'yAxis' in out:
                args=merge(self._recipe.get('args',{}),values)
                if args.get('padding') is None and 'grid' not in authored and isinstance(out.get('grid'),(dict,type(None))):
                    current=own('grid').get('right')
                    if isinstance(current,bool) or not isinstance(current,(int,float)) or current<56: own('grid')['right']=56
                if args.get('padding') is None and 'grid' not in authored and 'media' not in authored:
                    for branch in out.get('media') or []:
                        grid=(branch.get('option') or {}).get('grid') if isinstance(branch, dict) else None
                        if isinstance(grid, dict):
                            current=grid.get('right')
                            if isinstance(current,(int,float)) and not isinstance(current,bool) and current<56: grid['right']=56
            if zoom_choice=='none' and self._recipe and 'xAxis' in out and 'yAxis' in out:
                args=merge(self._recipe.get('args',{}),values)
                if args.get('padding') is None and isinstance(out.get('grid'),(dict,type(None))):own('grid')['bottom']=automatic.get('grid',{}).get('bottom',65)
                position=args.get('legend')
                if isinstance(out.get('legend'),(dict,type(None))):
                    if position in (None,'auto','none',True,False):
                        for key in ('top','bottom'):own('legend')[key]=automatic.get('legend',{}).get(key)
                    elif position=='bottom':own('legend').update(top=None,bottom=0)
        # Existing generated navigator branches must follow named placement.
        # Authored media/legend options keep their existing higher priority.
        if isinstance(legend,str) and legend in ('auto','top','bottom','left','right') and 'media' not in authored and 'legend' not in authored:
            out['media']=deepcopy(out.get('media',[]))
            for branch in out['media']:
                opts=branch.get('option',{});zooms=opts.get('dataZoom',[])
                if isinstance(zooms,list) and any(isinstance(z,dict) and str(z.get('id','')).startswith('vi-adaptive-') for z in zooms):
                    placement=deepcopy(patch['legend'])
                    if legend in ('auto','bottom') and any(z.get('type')=='slider' and z.get('show') for z in zooms):placement.update(bottom=50,top='auto')
                    opts['legend']=merge(opts.get('legend',{}),placement)
        if 'xAxis' in out and 'yAxis' in out and isinstance(out.get('dataZoom'), list) and out['dataZoom']:
            from .navigation import ensure_restore, paint_sliders
            out=paint_sliders(out)
            combined=merge(self._recipe.get('native',{}) if self._recipe else {}, native or {})
            out=ensure_restore(out, combined if isinstance(combined, dict) else None)
            # A shown horizontal slider needs the legend above it. Named side
            # placement and an authored legend stay where the caller put them.
            if zoom is _UNSET and 'legend' not in (native or {}) and isinstance(out.get('legend'), dict):
                choice=legend if legend is not _UNSET else (self._recipe.get('args') or {}).get('legend') if self._recipe else None
                shown=any(isinstance(z, dict) and z.get('type')=='slider' and z.get('show') is not False and z.get('disabled') is not True and z.get('xAxisIndex') is not None for z in out['dataZoom'])
                if shown and choice in (None, 'auto', 'bottom', True):
                    out['legend']['bottom']=50
                    out['legend']['top']='auto'
        authored=merge(self._recipe.get('native',{}) if self._recipe else {},native or {})
        if 'xAxis' in out and 'yAxis' in out and out.get('toolbox',{}).get('show') is not False:
            if 'dataZoom' not in authored and (not self._recipe or self._recipe.get('family')!='Heatmap'):
                for z in out.get('dataZoom') or []:
                    if z.get('type')=='slider' and 'yAxisIndex' in z:z.update(top=126,bottom=96)
            if 'media' not in authored:
                narrow={}
                if 'top' not in (authored.get('grid') or {}):narrow['grid']=dict(top=156)
                own=authored.get('toolbox') or {}
                narrow['toolbox']={k:v for k,v in dict(itemSize=14,itemGap=7).items() if k not in own}
                branch=dict(query=dict(maxWidth=480),option=narrow)
                branches=list(out.get('media') or [])
                matches=[i for i,m in enumerate(branches) if m.get('query')==branch['query']]
                if matches:
                    branches[matches[-1]]=merge(branches[matches[-1]],branch)
                    # This theme-owned narrow branch does not own a viewport.
                    branches[matches[-1]]['option'].pop('dataZoom',None)
                else:branches.append(branch)
                out['media']=branches
        # Theme appearance follows generated family defaults; explicit named,
        # layer and native intent is retained. No component or domain is added.
        if self._recipe:
            active=registry if 'design' in values else self._designs
            selected_name=values.get('design',self._recipe.get('design'))
            if isinstance(selected_name,str) and selected_name in active.inspect():
                from .theme_application import apply_theme_appearance, clear_theme_series_appearance
                definition=active.inspect(selected_name)
                if definition.get('kind')=='theme':
                    supplied_dataset=out.get('dataset',_UNSET)
                    previous_name=self._recipe.get('design')
                    if 'design' in values and previous_name and previous_name!=selected_name and previous_name in self._designs.inspect():
                        out=clear_theme_series_appearance(out,self._designs.inspect(previous_name).get('native') or {})
                    choices=merge(self._recipe.get('args',{}),values)
                    if target is not None:
                        choices.pop('line_width',None)
                        if (self._recipe.get('args') or {}).get('line_width') is not None:choices['line_width']=self._recipe['args']['line_width']
                    out=apply_theme_appearance(out,definition.get('native') or {},choices,dict(self._recipe,native=authored))
                    # Theme helpers own appearance, not supplied observations.
                    # Retain the immutable dataset reference for lightweight live patches;
                    # explicit native data edits still pass through below and must use update.
                    if supplied_dataset is not _UNSET:out['dataset']=supplied_dataset
        if 'xAxis' in out and 'yAxis' in out and isinstance(out.get('dataZoom'), list) and out['dataZoom']:
            from .navigation import ensure_restore, hold_slider_room
            combined=merge(self._recipe.get('native',{}) if self._recipe else {}, native or {})
            authored=combined if isinstance(combined, dict) else None
            out=ensure_restore(out, authored)
            out=hold_slider_room(out, authored)
        out=native_overlay(out,merge(self._recipe.get('native',{}) if self._recipe else {},native or {}))
        own_series=merge(self._recipe.get('native',{}) if self._recipe else {},native or {}).get('series',[])
        if isinstance(own_series,dict):own_series=[own_series]
        for i,s in enumerate(out.get('series') or []):
            own=own_series[i] if isinstance(own_series,list) and i<len(own_series) else {}
            if s.get('type')=='graph' and isinstance(own,dict) and (own.get('label') or {}).get('position'):
                for node in s.get('data') or []:
                    if isinstance(node,dict) and node.get('viInwardLabel') and (node.get('label') or {}).get('position')=='left':node.pop('label')
        if targeted is not None:
            out=native_overlay(out,{'series':targeted if isinstance(targeted,list) else [targeted]})
        if 'grid3D' in out:
            # Padding and an explicit component rectangle own the frame.
            # The generated plate must not move them at draw time.
            stored=(self._recipe or {}).get('native') if self._recipe else None
            combined=merge(stored if isinstance(stored, dict) else {}, native or {})
            grid_native=combined.get('grid3D') if isinstance(combined, dict) else None
            if padding is not _UNSET or (isinstance(grid_native, dict) and any(k in grid_native for k in ('left', 'width', 'height'))):
                out['viSpatialPlate']=False
            vm_native=combined.get('visualMap') if isinstance(combined, dict) else None
            vm_node=vm_native[0] if isinstance(vm_native, list) and vm_native else vm_native
            if isinstance(vm_node, dict) and any(k in vm_node for k in ('left', 'right', 'top', 'bottom', 'orient')):
                out['viSpatialScale']=False
        recipe=deepcopy(self._recipe)
        if recipe:
            recipe['args']=merge(recipe.get('args',{}),{k:v for k,v in values.items() if k!='design'})
            if 'design' in values:
                if isinstance(values['design'],str): recipe['design']=values['design'];recipe['style']={}
                else: recipe['design']=None;recipe['style']=deepcopy(values['design'] or {})
            recipe['native']=merge(recipe.get('native',{}),native or {})
            if targeted is not None:
                patches=recipe['native'].get('series',[])
                patches=deepcopy(patches if isinstance(patches,list) else [patches])
                for p in (targeted if isinstance(targeted,list) else [targeted]):
                    identity='id' if 'id' in p else 'name'
                    hits=[i for i,q in enumerate(patches) if q.get(identity)==p.get(identity)]
                    if hits:patches[hits[0]]=merge(patches[hits[0]],p)
                    else:patches.append(p)
                recipe['native']['series']=patches
        result=Chart(out,controls=controls,metadata=self._metadata,recipe=recipe,datasets=self._datasets,frames=self._frames,width=self.width,height=self.height,designs=registry if 'design' in values else self._designs)
        if self._frames:
            if native and any(k in native for k in ('dataset','series')):raise VIError('VI_FRAME_STYLE: rebuild supplied frames for native data/series changes')
            ops=[]
            def delta(a,b,path):
                if a is b:return
                if path and path[0] in ('dataset',):return
                if len(path)>2 and path[0]=='series' and path[2] in ('data','encode','datasetIndex','id','type'):return
                if isinstance(a,dict) and isinstance(b,dict):
                    for k in set(a)|set(b):
                        if k not in b:ops.append(dict(path=path+[k],remove=True))
                        else:delta(a.get(k),b[k],path+[k])
                elif isinstance(a,list) and isinstance(b,list) and len(a)==len(b):
                    for i,(x,y) in enumerate(zip(a,b)):delta(x,y,path+[str(i)])
                elif a!=b:ops.append(dict(path=path,value=b,remove=False))
            delta(self._option,out,[])
            prior=list(self._frame_ops)
            for op in ops:
                prior=[old for old in prior if old['path'][:len(op['path'])]!=op['path']];prior.append(op)
            if target is not None and any(len(f['widget']['option'].get('series',[]))<=target or f['widget']['option']['series'][target].get(target_identity)!=series for f in self._frames['frames']):raise VIError('VI_FRAME_STYLE: changing series identities require styling in the Evolution constructor')
            signatures={tuple((x.get('id'),x.get('type')) for x in f['widget']['option'].get('series',[])) for f in self._frames['frames']}
            if len(signatures)>1 and any(op['path'][0]=='series' for op in prior):raise VIError('VI_FRAME_STYLE: nonuniform series require styling in the Evolution constructor')
            result._frame_ops=prior
        result._selection_keys=self._selection_keys
        if 'design' in values and self._recipe:
            persistent={k:v for k,v in self._recipe.get('args',{}).items() if k in ('fill_opacity','area_gradient','palette','font_size','font_family','background','foreground','padding','legend','zoom','labels','tooltip','x_formatter','y_formatter','z_formatter','secondary_formatter','tooltip_formatter','tooltip_digits') and k not in values}
            if persistent:result=result._customize(**persistent)
        if result._recipe and zoom is not _UNSET:
            args=result._recipe.setdefault('args',{})
            view=dict(args.get('viewport') or {})
            if zoom_choice=='none': view={}
            elif zoom_choice=='x': view.pop('y', None)
            elif zoom_choice=='y': view.pop('x', None)
            if view: args['viewport']=view
            else: args.pop('viewport', None)
        authored=(result._recipe or {}).get('args',{}).get('viewport') if result._recipe else None
        if (zoom is not _UNSET or 'design' in values) and isinstance(authored, dict) and (authored.get('x') is not None or authored.get('y') is not None):
            result=result._navigate(x=authored.get('x'), y=authored.get('y'))
        return result
    def _navigate(self, *, x=None, y=None) -> 'Chart':
        """Commit an authored percent window. Supplied rows and axis limits stay put."""
        from .navigation import apply_window
        option=apply_window(self._option, x=x, y=y)
        recipe=deepcopy(self._recipe) if self._recipe else None
        if recipe is not None:
            window=dict((recipe.get('args') or {}).get('viewport') or {})
            if x is not None: window['x']=[float(v) for v in x]
            if y is not None: window['y']=[float(v) for v in y]
            recipe.setdefault('args',{})['viewport']=window
        result=Chart(option, controls=dict(self._controls), metadata=self._metadata, recipe=recipe,
                     datasets=self._datasets, frames=self._frames, width=self.width, height=self.height, designs=self._designs)
        result._frame_ops=list(self._frame_ops)
        result._selection_keys=self._selection_keys
        return result
    def viewport(self) -> dict:
        """Read the authored window. A live slider drag is not part of the result."""
        from .navigation import read_viewport
        return read_viewport(self._option)
    def selection_keys(self) -> list[str]:
        """Identity tokens for LiveSession.select, in retained dataset order.

        Pass one token, or several, to a running session. The tokens encode the
        supplied identity columns; they are not the raw cell text. An empty list
        means this chart has no identity dimension. A display does not collect
        keys from its children; call this on the chart that owns the rows.
        """
        keys: list[str] = []
        datasets = self._option.get('dataset')
        nodes = datasets if isinstance(datasets, list) else [datasets]
        for node in nodes:
            if not isinstance(node, dict):
                continue
            source = node.get('source')
            column = source.get('.vi_selection_key') if isinstance(source, dict) else None
            if isinstance(column, list):
                keys.extend(str(value) for value in column)
        return keys
    def to_spec(self) -> dict:
        value=deepcopy(self._recipe) if self._recipe else dict(contract='plotengine.spec',version='1.0',family='native',native=self.option,interactions=deepcopy(self._controls))
        if not self._recipe:
            value['interactions']={dict(registerTheme='register_theme',registerSeries='register_series').get(k,k):v for k,v in value['interactions'].items()}
        args=value.setdefault('args',{})
        args.update(width=self.width,height=self.height)
        if getattr(self,'_fixed_size',()):args['_fixed_size']=list(self._fixed_size)
        # Accept Python names at construction, but emit existing shared names.
        value['family']={'Points3D':'vi_points_3d','Path3D':'vi_path_3d','Vectors3D':'vi_vectors_3d','Sankey':'vi_sankey'}.get(value['family'],value['family'])
        if value['family'] in ('vi_points_3d','echarts.scatter3D') and 'symbol_size' in args:
            if 'point_size' in args:raise VIError('SPEC_ARGUMENT: supply point_size or symbol_size, not both')
            args['point_size']=args.pop('symbol_size')
        if 'tooltip' in args:value['native']=merge(value.get('native',{}),{'tooltip':{'show':args.pop('tooltip')}})
        for name,prefix in [('xlim','x'),('ylim','y')]:
            if name in args and value['family'] in ('Bars','Lines','Areas','Points','Diagnostics','Distribution','vi_bar','vi_line','vi_area','vi_scatter'):
                limits=args.pop(name);args[prefix+'_min']=limits[0] if limits else None;args[prefix+'_max']=limits[1] if limits else None
        return json.loads(dumps(value))
    @property
    def data_refs(self) -> tuple[str, ...]:
        """Named retained external tables, in existing specification order."""
        return tuple(self._datasets)

    def data(self, data_ref: str | None = None) -> pl.DataFrame:
        """Read a retained table through native Polars without archive inspection.

        Returns a caller-owned DataFrame sharing immutable native buffers. No
        observations are scanned or revalidated. Multiple-table displays require
        an explicit name from data_refs. This is retained data, not live capture.
        """
        if data_ref is None:
            recipe=self._recipe or {}
            data_ref=(recipe.get('frames') or {}).get('data_ref') or recipe.get('data')
            if data_ref is None and len(self._datasets)==1:data_ref=next(iter(self._datasets))
        if not isinstance(data_ref,str) or data_ref not in self._datasets:
            raise VIError('VI_DATA_REF: choose an existing retained table from chart.data_refs; no live browser capture is implied')
        return self._datasets[data_ref].clone()

    def _replace_data(self, data: Any = None, *, data_refs: dict[str,Any] | None = None, layers: Any = _UNSET, **settings: Any) -> 'Chart':
        """Replace supplied data and/or reusable layers through the existing spec.

        Omitted layers remain unchanged; [] explicitly removes added layers.
        Current authored frame index, mappings, designs and identity roots remain.
        This edits a retained chart; live application is explicit.
        """
        if data is None and data_refs is None and layers is _UNSET:return self._customize(**settings)
        if not self._recipe:raise VIError('VI_UPDATE: retained recipe required')
        if (data is not None or layers is not _UNSET) and not self._recipe.get('data'):raise VIError('VI_UPDATE: retained recipe has no primary data mapping')
        if data_refs is not None:
            if not isinstance(data_refs,dict) or any(not isinstance(k,str) or k not in self._datasets for k in data_refs):raise VIError('VI_DATA_REF: replace existing retained table names only')
            if data is not None and self._recipe.get('data') in data_refs:raise VIError('VI_DATA_REF: supply the primary replacement once')
        from .spec import from_spec, _refs
        from ._data import frame
        from .charts import _validate_layers
        if layers is not _UNSET:_validate_layers(layers)
        datasets=dict(self._datasets)
        if data is not None:datasets[self._recipe['data']]=frame(data)
        if data_refs is not None:datasets.update({k:frame(v) for k,v in data_refs.items()})
        specification=self.to_spec()
        if layers is not _UNSET:
            if not isinstance(layers,list) or any(not isinstance(l,dict) for l in layers):raise VIError('VI_LAYER: supply a list of reusable layers; [] removes added layers')
            if any('native' in l and 'options' in l for l in layers):raise VIError('VI_LAYER: supply native or shared options once per layer')
            # New user input does not inherit the retained recipe's callback
            # admission. Only existing JS objects or current explicit trust pass.
            admitted=_refs(deepcopy(layers),datasets,trust_javascript=trust_enabled())
            specification['layers']=[{('options' if k=='native' else k):v for k,v in l.items()} for l in admitted]
        result=(_compile_data_update(self,specification,datasets) if (data is not None or data_refs) and self._frames else from_spec(specification,datasets,designs=self._designs,trust_javascript=True))._customize(**settings)
        result.width=self.width;result.height=self.height
        result._selection_keys=self._selection_keys
        return result
    def _evolve(self, data: Any = None, *, time: str | None = None, keys: str | list[str] | None = None,
               scenario: Any = _UNSET, data_ref: str | None = None,
               interval: Any = _UNSET, loop: Any = _UNSET, autoplay: Any = _UNSET,
               playback_group: Any = _UNSET, frame_order: Any = _UNSET,
               show_controls: Any = _UNSET, index: Any = _UNSET, guide: Any = _UNSET,
               holding: Any = _UNSET, emphasize: Any = _UNSET, navigation: Any = _UNSET) -> 'Chart':
        """Create or revise a retained supplied-frame experience.

        Reopened players inherit roles and unchanged settings. Timing-only edits
        share the existing preloaded collection; no data copy or compilation.
        Data/role changes reuse the common shared-spec compiler. Live browser
        application remains an explicit LiveSession.update operation.
        """
        from .spec import from_spec
        from ._data import frame
        import math
        s=self.to_spec();datasets=dict(self._datasets);old=s.get('frames') or {}
        fr=dict(old)
        if data_ref is None:data_ref=old.get('data_ref') or s.get('data')
        if data_ref is None:
            nodes=(s.get('args') or {}).get('nodes')
            if isinstance(nodes,dict):data_ref=nodes.get('data_ref')
            if data_ref is None and len(datasets)==1:data_ref=next(iter(datasets))
        if not isinstance(data_ref,str) or data_ref not in datasets:
            raise VIError('VI_EVOLUTION: select an existing retained data_ref; native charts cannot infer a mapping')
        time=old.get('time') if time is None else time
        keys=old.get('keys') if keys is None else keys
        if not isinstance(time,str) or not time or not keys:
            raise VIError('VI_EVOLUTION: new players require explicit time and keys column names')
        fr.update(data_ref=data_ref,time=time,keys=[keys] if isinstance(keys,str) else keys)
        if scenario is not _UNSET:fr['scenario']=[scenario] if isinstance(scenario,str) else scenario or []
        else:fr.setdefault('scenario',[])
        for name,value,default in [('interval',interval,1000),('loop',loop,False),('autoplay',autoplay,False),
                                   ('playback_group',playback_group,None),('frame_order',frame_order,'time'),
                                   ('show_controls',show_controls,True),('index',index,1),
                                   ('holding',holding,None),('emphasize',emphasize,'none'),('navigation',navigation,'auto')]:
            if value is not _UNSET:fr[name]=value
            else:fr.setdefault(name,old.get(name,default) if name in ('holding','emphasize','navigation') else default)
        if type(fr['interval']) not in (int,float) or not math.isfinite(fr['interval']) or fr['interval']<=0:
            raise VIError('VI_FRAMES: positive finite interval required')
        if any(type(fr[n]) is not bool for n in ('loop','autoplay','show_controls')):
            raise VIError('VI_FRAMES: loop, autoplay and show_controls require booleans')
        if fr.get('emphasize') not in ('none','change'):raise VIError('VI_EMPHASIS: emphasize is none or change')
        if fr.get('navigation') not in ('auto','frames'):raise VIError('VI_EVOLUTION: navigation is auto or frames')
        if fr.get('holding') is not None and (not isinstance(fr.get('holding'),str) or not fr.get('holding')):
            raise VIError('VI_HOLDING: name one supplied duration column')
        if fr['playback_group'] is not None and (not isinstance(fr['playback_group'],str) or not fr['playback_group']):
            raise VIError('VI_FRAMES: playback_group requires a nonempty name or None')
        if type(fr['index']) is not int or fr['index']<1:raise VIError('VI_FRAME_INDEX: one-based supplied index required')
        if guide is not _UNSET:fr['guide']=deepcopy(guide)
        s['frames']=fr
        role_default={'frame_order':'time','emphasize':'none','holding':None,'navigation':'auto'}
        unchanged_roles=all(fr.get(n)==old.get(n, role_default.get(n)) for n in ('data_ref','time','keys','scenario','frame_order','guide','holding','emphasize','navigation'))
        selected=None
        if self._frames and data is None and unchanged_roles:
            if fr['index']>len(self._frames['frames']):raise VIError('VI_FRAME_INDEX: supplied index exceeds registered frames')
            candidate=self._frames['frames'][fr['index']-1]
            # Reuse a supplied target only when no presentation overlay needs
            # replay and controls match. Other cases keep the existing compiler.
            if not self._frame_ops and candidate['widget'].get('controls')==self._controls:selected=candidate
        if self._frames and data is None and unchanged_roles and (fr['index']==old.get('index',1) or selected is not None):
            frames=dict(self._frames)
            for name in ('interval','loop','autoplay','show_controls','index'):frames[name]=fr[name]
            frames['group']=fr['playback_group']
            option=self._option if selected is None else selected['widget']['option']
            metadata=self._metadata if selected is None else selected['metadata']
            result=Chart(option,controls=self._controls,metadata=metadata,recipe=s,
                         datasets=datasets,frames=frames,width=self.width,height=self.height,designs=self._designs)
            result._frame_ops=list(self._frame_ops);result._selection_keys=self._selection_keys
            return result
        if data is not None:datasets[data_ref]=frame(data)
        preserve_position=self._frames and index is _UNSET and all(fr.get(n)==old.get(n) for n in ('data_ref','time','keys','scenario'))
        result=_compile_data_update(self,s,datasets) if preserve_position else from_spec(s,datasets,designs=self._designs,trust_javascript=True)
        result.width=self.width;result.height=self.height;result._selection_keys=self._selection_keys
        return result

    def capture_size(self, capture: dict) -> 'Chart':
        """Copy this chart with an explicit standalone box size.

        ``capture`` is the record from the browser sizing capture. Width must
        be at least 160 and height at least 120. The copy keeps the same data.
        """
        import math
        from copy import copy
        from .experience import Composition
        if isinstance(self, Composition):
            return self.capture_size(capture)
        if not isinstance(capture, dict) or capture.get('version') != 1:
            raise VIError('VI_CAPTURE: version 1 size capture required')
        hosts=capture.get('hosts') or []
        if not hosts or not isinstance(hosts[0], dict):
            raise VIError('VI_CAPTURE: standalone size capture required')
        width, height = hosts[0].get('width'), hosts[0].get('height')
        if isinstance(width, bool) or isinstance(height, bool) or not isinstance(width, (int, float)) or not isinstance(height, (int, float)) or not math.isfinite(width) or not math.isfinite(height) or width < 160 or height < 120:
            raise VIError('VI_CAPTURE: standalone capture requires width>=160 and height>=120')
        result=copy(self)
        result.width=int(width) if width == int(width) else width
        result.height=int(height) if height == int(height) else height
        result._fixed_size=tuple(dict.fromkeys((*getattr(self, '_fixed_size', ()), 'width', 'height')))
        return result
    def save(self, path: str | Path, *, overwrite: bool = False) -> Path:
        path=Path(path)
        if path.exists() and not overwrite: raise FileExistsError(path)
        path.parent.mkdir(parents=True,exist_ok=True)
        # Storage envelope only: authoritative spec remains the shared 1.0 contract.
        payload={'spec':self.to_spec(),'designs':self._designs._serialization_view(),'width':self.width,'height':self.height,
                 'datasets':{k:encode_frame(v) for k,v in self._datasets.items()}}
        if isinstance(self._metadata, dict) and isinstance(self._metadata.get('id'), str) and self._metadata['id']:
            payload['component_id']=self._metadata['id']
        view_state=_archive_view_state(self)
        if view_state is not None:payload['view_state']=view_state
        import os,tempfile
        fd,tmp=tempfile.mkstemp(dir=path.parent,suffix='.vi.tmp');os.close(fd)
        try:
            _write_archive(tmp, [('visualization.json', dumps(payload).encode('utf-8'))])
            os.replace(tmp,path)
        finally:
            if Path(tmp).exists(): Path(tmp).unlink()
        return path
    def to_html(self, *, inline: bool = True, host: bool = False) -> str:
        from .display import html_document
        return html_document(self,inline=inline,host=host)
    def export(self, path: str | Path, *, overwrite: bool = False) -> Path:
        from .display import export
        return export(self,path,overwrite=overwrite)
    def show(self) -> None:
        import webbrowser,tempfile
        path=Path(tempfile.mkdtemp(prefix='vi-'))/'index.html';self.export(path);webbrowser.open(path.as_uri())
    def iframe(self, *, width: str = '100%', height: int | str | None = None) -> str:
        from html import escape
        frame=self.height if height is None else height
        if frame is None or frame in ('auto', '100%'):frame=460
        frame=str(frame)+'px' if isinstance(frame,(int,float)) else str(frame)
        # The notebook frame owns the box. The inner chart fills it.
        return '<iframe title="PlotEngine interactive visualization" style="border:0;width:'+escape(width,quote=True)+';height:'+escape(frame,quote=True)+'" srcdoc="'+escape(self.to_html(host=True),quote=True)+'"></iframe>'
    def _repr_html_(self) -> str:
        return self.iframe()
    def serve(self, *, port: int = 0, host: str = '127.0.0.1'):
        from .live import LiveSession
        return LiveSession(self,port=port,host=host)

def open_chart(path: str | Path, *, trust_javascript: bool = False) -> Chart:
    from .spec import from_spec
    try:
        with ZipFile(path) as z: p=json.loads(z.read('visualization.json'))
    except (ValueError,KeyError,OSError,BadZipFile) as e: raise VIError('VI_OPEN: expected an editable VI archive, not an exported HTML snapshot') from e
    chart=from_spec(p['spec'],{k:decode_frame(v) for k,v in p['datasets'].items()},designs=DesignRegistry(p['designs']),trust_javascript=trust_javascript)
    chart.width=p.get('width','100%');chart.height=p.get('height',460)
    if isinstance(p.get('component_id'), str) and p['component_id']:
        chart._metadata=dict(chart._metadata or {})
        chart._metadata['id']=p['component_id']
    return _restore_archive_view_state(chart,p.get('view_state'))
