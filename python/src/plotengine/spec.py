"""Native compiler for the authoritative plotengine.spec 1.0."""
from __future__ import annotations
from copy import deepcopy
import inspect
import json
from pathlib import Path
from typing import Any
import polars as pl
from ._data import VIError, frame, transport
from .core import Chart, JS, authorized_js, trust_enabled
from .design import DesignRegistry, merge, designs as curated_designs

_FIELDS={'contract','version','family','data','mapping','args','layers','style','native','children','interactions','frames','design'}

def spec(family: str, data: str | None = None, *, mapping: dict | None = None, args: dict | None = None,
         layers: list | None = None, style: dict | None = None, native: dict | None = None,
         children: list | None = None, interactions: dict | None = None, frames: dict | None = None, design: str | None = None) -> dict:
    s=dict(contract='plotengine.spec',version='1.0',family=family,data=data,mapping=mapping or {},args=args or {},layers=layers or [],style=style or {},native=native or {},children=children or [],interactions=interactions or {},frames=frames,design=design)
    validate_spec(s);return s


def validate_spec(s: dict) -> None:
    if not isinstance(s,dict) or s.get('contract')!='plotengine.spec' or s.get('version')!='1.0':raise VIError('SPEC_VERSION: expected shared spec 1.0')
    if set(s)-_FIELDS:raise VIError(f'SPEC_FIELD: unknown fields {set(s)-_FIELDS}')
    if not isinstance(s.get('family'),str) or not s['family']:raise VIError('SPEC_FAMILY: nonempty family required')
    for k in ('mapping','args','style','native','interactions'):
        if not isinstance(s.get(k,{}),dict) and s.get(k)!=[]:raise VIError(f'SPEC_STRUCTURE: {k} requires an object')
    if s.get('data') is not None and not isinstance(s['data'],str):raise VIError('SPEC_DATA: reference must be a name')
    if set(s.get('mapping') or {})&set(s.get('args') or {}):raise VIError('SPEC_ARGUMENT: duplicated mapping/argument')
    if set(s.get('args') or {})&{'data','dt','native','options','layers','controls'}:raise VIError('SPEC_ARGUMENT: reserved argument')
    if not isinstance(s.get('layers',[]),list) or not isinstance(s.get('children',[]),list):raise VIError('SPEC_STRUCTURE: children/layers are arrays')
    if s.get('layers'):
        from .charts import _validate_layers
        _validate_layers(s['layers'])
    for child in s.get('children',[]):validate_spec(child)


def modify_spec(s: dict, **patch: Any) -> dict:
    out=deepcopy(s);out.update(deepcopy(patch));validate_spec(out);return out


def _refs(value, data, *, trust_javascript=False):
    # Host JS() objects are already authorized. A trust field in JSON is ignored.
    if isinstance(value, JS): return value
    if isinstance(value,dict):
        keys=set(value)
        if isinstance(value.get('javascript'),str) and keys<= {'javascript','trust'}:
            if not trust_javascript:raise VIError('SPEC_CALLBACK: imported specifications cannot carry executable JavaScript')
            return authorized_js(value['javascript'])
        if keys=={'data_ref'} and isinstance(value.get('data_ref'),str):
            if value['data_ref'] not in data:raise VIError(f"SPEC_DATA: missing external reference {value['data_ref']}")
            return data[value['data_ref']]
        return {k:_refs(v,data,trust_javascript=trust_javascript) for k,v in value.items()}
    if isinstance(value,list):return [_refs(v,data,trust_javascript=trust_javascript) for v in value]
    return value


def _refuse_imported_handlers(value, admitted=False):
    if isinstance(value,dict):
        for name in ('on_click','on_hover'):
            if isinstance(value.get(name),str):
                if not admitted:raise VIError('SPEC_CALLBACK: imported specifications cannot carry executable JavaScript')
                value[name]=authorized_js(value[name])
        on=value.get('on')
        if isinstance(on,list):
            replaced=[]
            for item in on:
                if isinstance(item,dict) and isinstance(item.get('handler'),str):
                    if not admitted:raise VIError('SPEC_CALLBACK: imported specifications cannot carry executable JavaScript')
                    item=dict(item);item['handler']=authorized_js(item['handler'])
                replaced.append(item)
            value['on']=replaced


def _constructors():
    from .charts import Bars,Lines,Areas,Points
    from .advanced import Forest,Boxes,Diagnostics,Distribution,Surface3D,Points3D,Path3D,Vectors3D,Heatmap,Candles,Pie,Scene,Network,Sankey,Transitions,TransitionGraph
    from .remaining import Funnel,Gauge,Histogram,Parallel,Treemap,Sunburst,_transition_view,TransitionBoard
    from .scientific import Ternary,Vectors,_surface_view
    from .native_families import Radar,Tree,Calendar,Bar3D
    from .relationships import Chord
    return {**{'echarts.'+name:fn for name,fn in [('radar',Radar),('tree',Tree),('calendar',Calendar),('bar3D',Bar3D)]},**dict(Chord=Chord,Radar=Radar,Tree=Tree,Calendar=Calendar,Bar3D=Bar3D,Ternary=Ternary,vi_ternary=Ternary,Vectors=Vectors,vi_vector_field=Vectors,surface_view=_surface_view,transition_view=_transition_view,Bars=Bars,Lines=Lines,Areas=Areas,Points=Points,Forest=Forest,vi_forest=Forest,vi_surface_3d=Surface3D,Boxes=Boxes,Diagnostics=Diagnostics,Distribution=Distribution,Surface3D=Surface3D,Points3D=Points3D,Path3D=Path3D,Vectors3D=Vectors3D,Sankey=Sankey,Heatmap=Heatmap,Candles=Candles,Pie=Pie,Scene=Scene,Network=Network,Transitions=Transitions,TransitionGraph=TransitionGraph,TransitionBoard=TransitionBoard,
                vi_bar=Bars,vi_line=Lines,vi_area=Areas,vi_scatter=Points,vi_points_3d=Points3D,vi_path_3d=Path3D,vi_vectors_3d=Vectors3D,vi_sankey=Sankey,
                Funnel=Funnel,vi_funnel=Funnel,Gauge=Gauge,vi_gauge=Gauge,Histogram=Histogram,Parallel=Parallel,vi_parallel=Parallel,Treemap=Treemap,vi_treemap=Treemap,Sunburst=Sunburst,vi_sunburst=Sunburst)}


def _native_refs(value,data,*,trust_javascript=False):
    v=_refs(value,data,trust_javascript=trust_javascript)
    def convert(x):
        if isinstance(x,pl.DataFrame):return transport(x,x.columns)[0]
        if isinstance(x,dict):return {k:convert(y) for k,y in x.items()}
        if isinstance(x,list):return [convert(y) for y in x]
        return x
    return convert(v)


def from_spec(s: dict, data: dict[str,Any] | None = None, *, designs: DesignRegistry | None = None, trust_javascript: bool = False) -> Chart:
    if type(trust_javascript) is not bool:raise VIError('VI_TRUST: trust_javascript requires True or False')
    # The keyword is the same boolean as configure(), for one call.
    trust_javascript=trust_javascript or trust_enabled()
    validate_spec(s);data=data or {};designs=designs if designs is not None else curated_designs();family=s['family']
    if family == 'reader_panel':
        from ._panels import ReaderPanel
        args = s.get('args', {})
        if (set(args) - {'link_selection','link_points','link_marks'}) not in ({'engine','document'}, {'engine','document','link_by'}, {'engine','document','link_by','link_aggregate'}) or not isinstance(args['document'],str):
            raise VIError('SPEC_STRUCTURE: expected engine and saved panel document')
        return ReaderPanel(**args)
    if s.get('frames'):
        from .experience import _evolve
        return _evolve(s,data,designs,trust_javascript=trust_javascript)
    if s.get('children'):
        if family not in ('board','tabs','sections'):raise VIError('SPEC_COMPOSITION: children require board/tabs/sections')
        from .experience import Composition
        children=[]
        for child in s['children']:
            c=deepcopy(child);c['style']=merge(s.get('style') or {},c.get('style') or {})
            if not c.get('design'):c['design']=s.get('design')
            children.append(from_spec(c,data,designs=designs,trust_javascript=trust_javascript))
        return Composition(children,kind=family,**(s.get('args') or {}))
    if family=='native':
        if s.get('data') or s.get('mapping') or s.get('layers'):raise VIError('SPEC_NATIVE: use external data_ref inside native options')
        native=_native_refs(s.get('native') or {},data,trust_javascript=trust_javascript)
        host=s.get('args') or {}
        c=Chart(native,designs=designs,width=host.get('width','100%'),height=host.get('height',460))
        if s.get('design'):
            from .design import design_option,native_overlay
            from .theme_application import apply_theme_appearance
            definition=designs.inspect(s['design'])
            settings=merge(definition.get('settings') or definition,s.get('style') or {})
            base=design_option(settings)
            for key in ('xAxis','yAxis'):
                if key not in native:base.pop(key,None)
            final=native_overlay(base,native,copy_on_write=True)
            final=apply_theme_appearance(final,definition.get('native') or {},{},dict(native=native))
            from .native_families import release_calendar_fill
            final=release_calendar_fill(final,(native or {}).get('calendar') if isinstance(native,dict) else None)
            c=Chart(final,designs=designs,width=host.get('width','100%'),height=host.get('height',460))
        elif s.get('style'):
            c=c._customize(design=s['style'])._customize(native=native)
            from .native_families import release_calendar_fill
            c._option=release_calendar_fill(c._option,native.get('calendar') if isinstance(native,dict) else None)
    else:
        constructors=_constructors()
        if family not in constructors:
            from .discovery import capabilities
            names={n['name'] for row in capabilities() if row['id']==family for n in row.get('discovery',{}).get('constructors',[]) if n['name'] in constructors}
            if len(names)!=1:raise VIError(f'SPEC_FAMILY: {family!r} is unavailable or ambiguous in Python; inspect capabilities()')
            family=next(iter(names))
        fun=constructors[family];args=_refs(s.get('args') or {},data,trust_javascript=trust_javascript);args.pop('_fixed_size',None);mapping=deepcopy(s.get('mapping') or {})
        if family in ('vi_bar','vi_line','vi_area','vi_scatter'):
            mapping={dict(x='XVar',y='YVar').get(k,k):v for k,v in mapping.items()}
        if s.get('data'):
            if s['data'] not in data:raise VIError(f"SPEC_DATA: missing dataset {s['data']!r}")
            args['dt']=data[s['data']]
        args.update(mapping)
        if family in ('Points3D','vi_points_3d') and 'point_size' in args:
            if 'symbol_size' in args:raise VIError('SPEC_ARGUMENT: supply point_size or symbol_size, not both')
            args['symbol_size']=args.pop('point_size')
        if s.get('layers'):
            args['layers']=[{('native' if k=='options' else k):v for k,v in _refs(l,data,trust_javascript=trust_javascript).items()} for l in s['layers']]
        if args.get('legend')=='auto':args.pop('legend')
        if 'orientation' in args:args['horizontal']=args.pop('orientation')=='horizontal'
        if 'stack' in args:args['stacked']=bool(args.pop('stack'))
        if 'x_min' in args or 'x_max' in args:args['xlim']=(args.pop('x_min',None),args.pop('x_max',None))
        if 'y_min' in args or 'y_max' in args:args['ylim']=(args.pop('y_min',None),args.pop('y_max',None))
        interactions=s.get('interactions') or {};sel=interactions.get('selection')
        if sel:
            args['keys']=sel.get('keys');args['selection']=sel.get('mode','multiple');args['selection_scope']=sel.get('scope','row')
        if interactions.get('group'):args['selection_group']=interactions['group']
        args['native']=_native_refs(s.get('native') or {},data,trust_javascript=trust_javascript)
        args['registry']=designs
        if s.get('style') or s.get('design'):
            # Keep a registered theme's identity through construction. Flattening
            # it to semantic tokens drops native family defaults (including the
            # value-dependent line ramp) before the family is built.
            args['design']=s['design'] if s.get('design') and not s.get('style') else merge(designs.get(s['design']) if s.get('design') else {},s.get('style') or {})
        _refuse_imported_handlers(args,admitted=trust_javascript)
        try:
            c=fun(**args)
            # Constructor None defaults mean unspecified; shared specs record
            # explicit NULL intent. Reapply those named edits to retain clears
            # when an editable chart is reopened, including inherited designs.
            fields=set(inspect.signature(Chart._customize).parameters)-{'self','native'}
            clears={k:None for k,v in args.items() if v is None and k in fields}
            if clears:c=c._customize(**clears)
        except TypeError as e:raise VIError(f'SPEC_ARGUMENT: unsupported Python constructor argument: {e}') from e
    if s.get('design'):
        entry=designs.inspect(s['design'])
        if entry['kind']=='theme':
            from .theme_application import apply_theme_appearance
            from .design import native_overlay
            c._option=apply_theme_appearance(c._option,entry.get('native') or {},s.get('args') or {},s)
            authored_native=_native_refs(s.get('native') or {},data,trust_javascript=trust_javascript)
            c._option=native_overlay(c._option,authored_native)
            from .native_families import release_calendar_fill
            c._option=release_calendar_fill(c._option,authored_native.get('calendar') if isinstance(authored_native,dict) else None)
            c._controls.update(theme=s['design'],registerTheme=dict(name=s['design'],theme=entry.get('native') or {}))
    interactions=_refs(s.get('interactions') or {},data,trust_javascript=trust_javascript);_refuse_imported_handlers(interactions,admitted=trust_javascript)
    series=interactions.get('register_series')
    if series:
        items=series if isinstance(series,list) else [series]
        changed=[]
        for item in items:
            if isinstance(item,dict) and isinstance(item.get('render'),str):
                if not trust_javascript:raise VIError('VI_CALLBACK: custom executable renderers require configure(trust=True)')
                item=dict(item);item['render']=authorized_js(item['render'])
            changed.append(item)
        interactions['register_series']=changed if isinstance(series,list) else changed[0]
    for key in ('renderer','group','connect','on','theme','init','register_theme','register_series','register_maps'):
        if key in interactions:c._controls[{'register_theme':'registerTheme','register_series':'registerSeries','register_maps':'registerMaps'}.get(key,key)]=interactions[key]
    if set(interactions)-{'renderer','group','connect','on','selection','theme','init','register_theme','register_series','register_maps'}:raise VIError('SPEC_INTERACTION: unsupported interaction; use native ECharts for advanced options')
    flags=(s.get('args') or {}).get('_fixed_size',[])
    if not isinstance(flags,list) or any(k not in ('width','height') for k in flags) or len(set(flags))!=len(flags):raise VIError('SPEC_LAYOUT: invalid authored host-size intent')
    c._fixed_size=tuple(flags)
    c._recipe=deepcopy(s);c._designs=designs
    # Keep external references, not a JSON copy of observations.
    used=set()
    def refs(x):
        if isinstance(x,dict):
            if isinstance(x.get('data_ref'),str):used.add(x['data_ref'])
            if isinstance(x.get('data'),str):used.add(x['data'])
            for v in x.values():refs(v)
        elif isinstance(x,list):
            for v in x:refs(v)
    refs(s);c._datasets={k:frame(data[k]) for k in used if k in data}
    # Theme replay merges authored native over the constructed option and can
    # restore the hidden line-symbol default. Re-anchor explicit labels after it.
    if isinstance(getattr(c,'_option',None),dict):
        from ._api_runtime import _anchor_line_labels
        authored=_native_refs(s.get('native') or {},data,trust_javascript=trust_javascript)
        c._option=_anchor_line_labels(c._option,authored if isinstance(authored,dict) else {})
    return c


def write_spec(value: dict,path: str | Path) -> Path:
    from .core import dumps
    validate_spec(value);path=Path(path);path.write_text(dumps(value),encoding='utf-8');return path


def read_spec(path: str | Path) -> dict:
    value=json.loads(Path(path).read_text(encoding='utf-8'));validate_spec(value);return value
