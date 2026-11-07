"""Read the authoritative catalog; Python availability is derived, not a registry."""
from importlib.resources import files
import json
import inspect
from copy import deepcopy
from functools import lru_cache
import re
from ._data import VIError

def _direct_exports():
    """Retained shared-spec bindings. These keys do not imply package exports."""
    from .data_only import data_only_option
    from .experience import Display, Tabs, Sections, Evolution, World, Composition
    from .advanced import Network, Transitions
    from .scientific import SurfaceViews
    from .core import Chart, open_chart
    from .design import theme, Theme
    from .charts import layer
    from .live import LiveSession
    from .api import Update, Theme as PublicTheme
    from .lifecycle import Live, Save, Open, State, World as PublicWorld, Seek, Play, Pause, Step, Rewind, Snapshot, DataOnlyOption
    return {
        'vi_theme': PublicTheme, 'theme': PublicTheme, 'Theme.inspect': Theme.inspect, 'Theme.save': Theme.save,
        'Chart.customize': Update, 'layer': layer,
        'vi_board': Display, 'vi_tabs': Tabs, 'vi_sections': Sections, 'vi_evolution': Evolution, 'vi_network':Network, 'vi_transition_system':Transitions,
        'vi_surface_views': SurfaceViews, 'data_only_option': DataOnlyOption, 'vi_save': Save, 'vi_open': Open,
        'vi_proxy': Live, 'vi_update': Update,
        'vi_update_many': LiveSession._replace_many, 'vi_state': State,
        'vi_patch': Update, 'vi_append': LiveSession.append_data,
        'vi_action': LiveSession.dispatch_action, 'vi_select': LiveSession.select,
        'vi_seek': Seek, 'vi_play': Play, 'vi_pause': Pause,
        'vi_step': Step, 'vi_rewind': Rewind, 'vi_snapshot': Snapshot,
        'vi_world': PublicWorld, 'World': PublicWorld,
        'Composition.edit_view': Update,
        'Chart.evolve': Evolution,
        'LiveSession.update': LiveSession._replace_chart, 'LiveSession.seek': LiveSession.seek,
        'LiveSession.step': LiveSession.step, 'LiveSession.rewind': LiveSession.rewind, 'LiveSession.snapshot': LiveSession.snapshot,
        'LiveSession.play': LiveSession.play, 'LiveSession.pause': LiveSession.pause,
    }

@lru_cache(maxsize=1)
def _catalog():
    # Installed immutable catalog only; never user observations or chart state.
    return json.loads(files(__package__).joinpath("assets/capabilities.json").read_text(encoding="utf-8"))

def capabilities(query: str | None = None) -> list[dict]:
    from .spec import _constructors
    catalog=_catalog()
    out=[];constructors=_constructors();direct=_direct_exports()
    for item in catalog['capabilities']:
        names=[n['name'] for n in item.get('discovery',{}).get('constructors',[])]
        routes=[(n,constructors[n],'discovery_constructor') for n in dict.fromkeys(names) if n in constructors]
        if item['id'] in constructors:routes.append((item['id'],constructors[item['id']],'native_family_constructor'))
        bound={name for name,_,_ in routes}
        # One capability may have several public routes. An existing discovery
        # constructor must not hide another implemented catalog export.
        for export in list((item.get('api') or {}).get('candidate_exports') or [])+list((item.get('discovery',{}).get('public_api') or {}).get('python') or []):
            fn=constructors.get(export) or direct.get(export)
            if fn is not None and export not in bound:
                routes.append((export,fn,'candidate_export' if export in constructors else 'direct_call'))
                bound.add(export)
        # Search Python callable names as well as the original catalog, but
        # inspect signatures only for matching rows.
        if query and query.lower() not in json.dumps(dict(catalog=item,python_names=[fn.__name__ for _,fn,_ in routes])).lower():
            continue
        row=deepcopy(item)
        row['python_bindings']=[dict(shared_constructor=name,python=fn.__name__,python_qualified=fn.__qualname__,signature=str(inspect.signature(fn)),route=route) for name,fn,route in routes]
        row['python_constructors']=sorted({b['python'] for b in row['python_bindings']})
        row['python_available']=bool(row['python_constructors']);row['python_scope']='Retained implementation bindings, not package exports or independent acceptance'
        # The generated package exports are the only current public API authority.
        # Resolve their actual signatures rather than presenting old engine kwargs.
        import sys
        public=sys.modules[__package__];exported=set(public.__all__)
        names=sorted({fn.__name__ for _,fn,_ in routes}&exported)
        row['python_public_bindings']=[dict(python=name,python_qualified=getattr(public,name).__qualname__,signature=str(inspect.signature(getattr(public,name)))) for name in names if callable(getattr(public,name,None))]
        out.append(row)
    return out

def shared_assets() -> dict:
    return json.loads(files(__package__).joinpath('assets/shared-assets.json').read_text(encoding='utf-8'))

_STOP=set("a an the i how do can to of and or with what which is are my show visualize represent should could would create use using me it resulting across supplied".split())

def _tokens(text):
    return {word for word in re.findall(r"[a-z0-9]+",text.lower()) if word not in _STOP}

# Later keyword-only names that mean the same role as an earlier parameter.
# The first short name that actually exists on the callable wins.
_ROLE_ALIAS=(
    ('dt','data'),('nodes','data'),
    ('XVar','x'),('YVar','y'),('ZVar','z'),('ZVar','value'),
    ('LabelVar','label'),('ValueVar','value'),
    ('Lower','lower'),('Upper','upper'),('Count','count'),
    ('Q1','q1'),('Median','median'),('Q3','q3'),
    ('XEnd','xend'),('YEnd','yend'),
)

def _call_signature(fn, compact):
    sig=inspect.signature(fn)
    if not compact:return str(sig)
    common={'data','x','y','z','label','value','lower','upper','count','q1','median','q3','time','keys','scenario','variables','roots','estimate','theme','title','layers','native','source','target','xend','yend','zend','min','max'}
    params=[p for p in sig.parameters.values() if p.kind not in (p.VAR_POSITIONAL,p.VAR_KEYWORD)]
    present={p.name for p in params}
    alias={}
    for canonical,short in _ROLE_ALIAS:
        if canonical in present and short in present and canonical not in alias:
            alias[canonical]=short
    skip=set(alias.values())
    shown=[]
    for p in params:
        if p.name in skip:continue
        public=alias.get(p.name,p.name)
        if p.default is inspect.Parameter.empty or public in common or p.name in common:
            shown.append(public)
    return "("+", ".join(shown)+", ...)"

def _spec_arguments_fit(route, fn):
    s=route.get('minimal_spec') or {}
    if s.get('children'):
        if s.get('family') not in ('board','tabs','sections'):return False
        from .experience import Composition
        try:inspect.signature(Composition).bind([],**(s.get('args') or {}))
        except TypeError:return False
        from .spec import _constructors
        constructors=_constructors()
        for child in s['children']:
            family=child.get('family')
            if family=='native':continue
            child_fn=constructors.get(family)
            if child.get('children'):child_fn=Composition
            if child_fn is None:return False
            if not _spec_arguments_fit(dict(name=family,minimal_spec=child),child_fn):return False
        return True
    args={**(s.get('mapping') or {}),**(s.get('args') or {})}
    if route['name'] in ('vi_bar','vi_line','vi_area','vi_scatter'):args={dict(x='XVar',y='YVar').get(k,k):v for k,v in args.items()}
    if s.get('data'):args['dt']=object()
    try:
        signature=inspect.signature(fn);signature.bind(**args)
        # roots stays explicit. A None default only lets Treemap(data=, roots=) parse.
        if 'roots' in signature.parameters and 'roots' not in args and signature.parameters['roots'].default is None:
            return False
        if any(p.kind==p.VAR_KEYWORD for p in signature.parameters.values()):
            from .core import Chart
            allowed=set(inspect.signature(Chart._customize).parameters)|{'registry'}
            if set(args)-set(signature.parameters)-allowed:return False
        return True
    except TypeError:return False

def _names(value, label):
    if value is None:return None
    if not isinstance(value,(list,tuple)) or any(not isinstance(x,str) or not x for x in value):
        raise VIError("VI_DISCOVERY: "+label+" requires explicit names")
    return set(value)

def discover(intent: str | None = None, *, limit: int = 3, roles: list[str] | None = None,
             interactions: list[str] | None = None, data_refs: list[str] | None = None,
             executable: bool = True, compact: bool = True) -> list[dict]:
    """Rank catalog guidance by analytical intent, without reading observations.

    Compact cards give actual Python call signatures and existing shared specs.
    A direct callable is distinguished from an executable shared-spec route.
    No mapping is inferred from column names, and no scientific method is chosen.
    Use capabilities() for the full versioned catalog and R counterpart details.
    """
    if type(limit) is not int or limit<1:raise VIError("VI_DISCOVERY: limit must be a positive integer")
    if type(executable) is not bool or type(compact) is not bool:raise VIError("VI_DISCOVERY: executable/compact require booleans")
    if intent is None:
        guide=_catalog()["discovery_contract"]
        return [dict(workflow="Create: Bars(data=..., x=..., y=..., theme=...). Customize: Update(chart, SeriesParams=SeriesStyle(series=exact_name_or_id, LineStyle=LineStyle(width=...))). Save(chart, path); restored=Open(path). Reusable themes: Theme(name, extends=..., LineStyle=LineStyle(...)); Save(theme_value, path); Open(path). Typed layers: LineLayer(y=..., LineStyle=LineStyle(...)). NativeChart and EChartsStyle use the same typed native authority.",data="chart.data() or chart.data(name); chart.data_refs lists retained tables",experience_choices=deepcopy(guide.get("experience_choices",[])),experience_limits=guide.get("experience_limits"),world="World(data, views=[chart_templates], time=..., keys=..., scenario=...) returns a retained composition",guide="World(..., guide={heading: column, text: column, xlim: [min_column,max_column], ylim: [min_column,max_column], point: [x_column,y_column,text_column]}); first supplied observation per state supplies reversible presentation only",start="discover(analytical_intent)",construct="Use card.public_api for current exported names and signatures; shared_spec routes describe the preserved codec, not direct package calls",modify="Update(chart, TitleParams=..., SeriesParams=..., AxisParams=...)",persist="Save(chart, path); restored=Open(path)",frames="World(data, views=[chart], time=..., keys=...)",live="live=Live(chart); live.wait_ready(); receipt=Update(live, SeriesParams=...); live.wait_painted(receipt); Pause(live); Seek(live, time=supplied_time, scenario=supplied_scenario); Step(live); Rewind(live); Snapshot(live)",scope="Supplied results only. Available callables are not independent qualification.")]
    if not isinstance(intent,str) or not intent.strip():raise VIError("VI_DISCOVERY: intent requires nonempty text")
    roles=_names(roles,"roles");required_interactions=_names(interactions,"interactions");references=_names(data_refs,"data_refs")
    catalog=_catalog();query=_tokens(intent)
    from .spec import _constructors
    constructors=_constructors();direct=_direct_exports();ranked=[]
    known={x for row in catalog['capabilities'] for route in row.get('discovery',{}).get('constructors',[]) for x in route.get('supported_interactions',[])}
    if required_interactions and not required_interactions<=known:raise VIError("VI_DISCOVERY: unknown interaction "+", ".join(sorted(required_interactions-known)))
    for order,row in enumerate(catalog['capabilities']):
        discovery=row.get('discovery') or {};phrases=[row['label'],row['id']]
        phrases.extend(p for entry in discovery.get('intents',[]) for p in entry.get('phrases',[]))
        scores=[]
        for phrase in phrases:
            words=_tokens(phrase);hits=query&words
            if hits:scores.append(len(hits)/max(1,len(query))+len(hits)/max(1,len(words))+(2 if query==words else 0))
        if not scores:continue
        routes=[]
        for route in discovery.get('constructors',[]):
            name=route['name'];fn=constructors.get(name)
            if fn is None and (route.get('minimal_spec') or {}).get('children'):fn=direct.get(name)
            if fn is None or not _spec_arguments_fit(route,fn):continue
            declared=set(route.get('required_roles',[]));aliases=route.get('role_aliases') or {}
            if roles is not None and any(x not in roles and not roles.intersection(aliases.get(x,[])) for x in declared):continue
            if required_interactions and not required_interactions<=set(route.get('supported_interactions',[])):continue
            refs=[x['reference'] for x in route.get('external_inputs',[]) if x.get('reference')]
            if references is not None and not set(refs)<=references:continue
            routes.append(dict(kind="shared_spec",callable=fn.__name__,signature=_call_signature(fn,compact),roles=list(route.get('required_roles',[])),data_refs=refs,spec=deepcopy(route.get('minimal_spec')),interactions=deepcopy(route.get('supported_interactions',[]))))
        bound={x['callable'] for x in routes}
        if roles is None and required_interactions is None and references is None:
            for export in list((row.get('api') or {}).get('candidate_exports') or [])+list((discovery.get('public_api') or {}).get('python') or []):
                import sys
                fn=direct.get(export) or constructors.get(export) or getattr(sys.modules[__package__],export,None)
                if fn is not None and fn.__name__ not in bound:
                    routes.append(dict(kind="direct_call",callable=fn.__qualname__,signature=_call_signature(fn,compact)))
                    bound.add(fn.__name__)
            # Catalog rows written before the public constructor still name the chart.
            # Attach the live callable instead of leaving an implemented family blank.
            if not routes:
                public={'echarts.pie':'Pie','echarts.funnel':'Funnel','echarts.gauge':'Gauge','echarts.candlestick':'Candles','echarts.boxplot':'Boxes','echarts.treemap':'Treemap','echarts.sunburst':'Sunburst','echarts.radar':'Radar','echarts.tree':'Tree','echarts.calendar':'Calendar','echarts.bar3D':'Bar3D','echarts.chord':'Chord','compose.radial_tree':'Tree'}.get(row['id'])
                fn=constructors.get(public) if public else None
                if fn is not None:
                    routes.append(dict(kind="direct_call",callable=fn.__name__,signature=_call_signature(fn,compact)))
        available=bool(routes) and row.get('implementation',{}).get('status','').startswith('IMPLEMENTED')
        if executable and not available:continue
        lifecycle=discovery.get('lifecycle') or {}
        card=dict(id=row['id'],label=row['label'],available=available,routes=routes,
                  workflow=dict(layout="Display({\'main\':a, \'side\':b}, layout=[\'main main side\']); Update(display, columns=..., breakpoints=...); Update(display, view=\'side\', TitleParams=...); Lines(data, x=..., y=..., group=..., DisplayParams=DisplayParams(type=\'grid\'|\'tabs\'|\'sections\')); compose existing independently built charts",data="chart.data() or chart.data(name); chart.data_refs",modify="Update(chart, TitleParams=..., SeriesParams=..., AxisParams=...)",save="Save(chart, path); restored=Open(path)",evolve="World(data, views=[chart], time=..., keys=..., scenario=...)",native="NativeChart(series=typed_series, EChartsStyle=...); imported JavaScript requires host authorization"),
                  limits=deepcopy(row.get('implementation',{}).get('remaining_gaps',[])))
        # Public names come only from actual package exports, not codec aliases.
        import sys
        package=sys.modules[__package__];exported=set(package.__all__)
        names=sorted({route['callable'].split('.')[-1] for route in routes}&exported)
        card['public_api']=[dict(callable=name,signature=_call_signature(getattr(package,name),compact),signature_scope='primary parameters; inspect.signature gives every native parameter' if compact else 'complete actual callable signature') for name in names]
        card['routes_scope']='Preserved shared-spec compiler/direct bindings; use public_api for current package calls'
        if lifecycle.get('python'):card['call']=lifecycle['python']
        if lifecycle.get('limits'):card['contract']=lifecycle['limits']
        if not compact:card['catalog']=deepcopy(row)
        ranked.append((max(scores),order,card))
    ranked.sort(key=lambda x:(-x[0],x[1]))
    return [x[2] for x in ranked[:limit]]
