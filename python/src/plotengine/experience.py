"""Existing supplied frames and coordinated DOM compositions, one chart lifecycle."""
from __future__ import annotations
from copy import deepcopy
from typing import Any
import polars as pl
from .core import Chart, _UNSET, _archive_view_state, _restore_archive_view_state, _compile_data_update
from ._data import frame, columns, identity, scalar, VIError
from .design import DesignRegistry


def _rename(s, names):
    if isinstance(s,dict):return {k:(names.get(v,v) if k in ('data','data_ref') and isinstance(v,str) else _rename(v,names)) for k,v in s.items()}
    if isinstance(s,list):return [_rename(x,names) for x in s]
    return s

class Composition(Chart):
    def __init__(self, charts: list[Chart], *, kind='board',columns: int=2,titles: list[str] | None=None,height=460,width='100%',label='Analytical views',partitioned: bool=False,ids=None,layout=None,widths=None,breakpoints=None,gap=18,min_column=280,row_height=220,aspects=None):
        if not charts or any(not isinstance(c,Chart) for c in charts):raise VIError('VI_DISPLAY: nonempty VI charts required')
        if kind not in ('board','tabs','sections') or (columns is not None and (type(columns) is not int or columns<1)):raise VIError('VI_DISPLAY: invalid kind/columns')
        super().__init__({},width=width,height=height);self.charts=tuple(charts);self.kind=kind;self.columns=columns
        self.partitioned=partitioned
        self.titles=list(titles or [f'View {i+1}' for i in range(len(charts))]);self.label=label
        from ._layout import placement
        self._placement_args=placement(len(charts),ids=ids,layout=layout,widths=widths,breakpoints=breakpoints,gap=gap,min_column=min_column,row_height=row_height,aspects=aspects)
        if self._placement_args['widths'] is not None and self._placement_args['layout'] is None and (columns is None or len(self._placement_args['widths'])!=columns):
            raise VIError('VI_LAYOUT: positive widths must match column count')
        self.ids=self._placement_args['ids']
        if any(isinstance(c,Composition) and self.ids[i] in self._placement_args['aspects'] for i,c in enumerate(charts)):raise VIError('VI_LAYOUT: apply aspect to a leaf chart, not a nested composition')
        if type(partitioned) is not bool or (partitioned and any(not isinstance(t,str) or not t for t in self.titles)):raise VIError('VI_DISPLAY: invalid partition labels')
        if len(self.titles)!=len(charts):raise VIError('VI_DISPLAY: one title per chart required')
        children=[];datasets={};entries={}
        # Namespace only collisions. Reopening an already-disjoint shared spec
        # must preserve its external references instead of growing prefixes.
        from collections import Counter
        counts=Counter(k for c in charts for k in c._datasets);reserved=set(counts)
        for i,c in enumerate(charts):
            names={}
            for k in c._datasets:
                name=k
                if counts[k]>1:
                    name=f'view_{i}_{k}'
                    while name in reserved:name=f'view_{i}_{name}'
                    reserved.add(name)
                names[k]=name
            children.append(_rename(c.to_spec(),names));datasets.update({names[k]:v for k,v in c._datasets.items()})
            for name,value in c._designs._records.items():
                if name in entries and entries[name]!=value:raise VIError('VI_DESIGN: conflicting registered designs in composition')
                entries[name]=value
        self._datasets=datasets
        # The installed registry is immutable to callers. Keep custom registries
        # isolated and validate their union, including conflicting names above.
        from .design import _chart_defaults
        if entries and all(not c._designs._records or c._designs is _chart_defaults() for c in charts):
            self._designs=_chart_defaults()
        elif entries:
            self._designs=DesignRegistry(dict(contract='plotengine.designs',version='1.0',entries=entries))
        self._recipe=dict(contract='plotengine.spec',version='1.0',family=kind,args=dict(columns=columns,titles=self.titles,height=height,width=width,label=label,**self._placement_args,**({'partitioned':True} if partitioned else {})),children=children)
    def _customize(self,**settings):
        return Composition([c._customize(**settings) for c in self.charts],kind=self.kind,columns=self.columns,titles=self.titles,height=self.height,width=self.width,label=self.label,partitioned=self.partitioned,**self._placement_args)
    def _replace_data(self, data: Any = None, *, data_refs: dict[str,Any] | None = None, **settings) -> 'Composition':
        """Return an edited retained display; no browser update is implied.

        One prepared table can replace every child's primary table. For a
        heterogeneous display, data_refs replaces explicitly named external
        references from to_spec(); all other supplied tables remain retained.
        """
        if data is not None and data_refs is not None:raise VIError('VI_UPDATE: supply data or explicit data_refs, not both')
        if data_refs is not None:
            if not isinstance(data_refs,dict) or any(k not in self._datasets for k in data_refs):
                raise VIError('VI_UPDATE: data_refs must name existing retained external references')
            from .spec import from_spec
            datasets=dict(self._datasets);datasets.update({k:frame(v) for k,v in data_refs.items()})
            result=_compile_data_update(self,self.to_spec(),datasets)
            result=_restore_archive_view_state(result,_archive_view_state(self))
            return result._customize(**settings) if settings else result
        if data is None:return self._customize(**settings)
        supplied=frame(data)
        return Composition([c._replace_data(supplied,**settings) for c in self.charts],kind=self.kind,columns=self.columns,
                           titles=self.titles,height=self.height,width=self.width,label=self.label,partitioned=self.partitioned,**self._placement_args)
    def _evolve(self, data: Any = None, *, interval: Any = _UNSET, loop: Any = _UNSET,
               autoplay: Any = _UNSET, playback_group: Any = _UNSET,
               frame_order: Any = _UNSET, show_controls: Any = _UNSET,
               index: Any = _UNSET) -> 'Composition':
        """Revise existing players; static panels remain unchanged.

        Supplying data explicitly replaces every primary table through update,
        then revises existing players. Use update(data_refs=...) for heterogeneous
        tables. With data omitted, static panels remain the same objects. This
        is a retained edit, not live application or browser-position capture.
        """
        settings={k:v for k,v in locals().items() if k not in ('self','data') and v is not _UNSET}
        if data is not None:return self._replace_data(data)._evolve(**settings)
        found=0
        def visit(node):
            nonlocal found
            if isinstance(node,Composition):
                return Composition([visit(c) for c in node.charts],kind=node.kind,columns=node.columns,
                                   titles=node.titles,height=node.height,width=node.width,label=node.label,partitioned=node.partitioned,**node._placement_args)
            if node._frames:
                found+=1;return node._evolve(**settings)
            return node
        result=visit(self)
        if not found:raise VIError('VI_EVOLUTION: display has no existing supplied-frame player')
        return result
    def _view_child(self,view):
        """Resolve an existing immediate selector and remaining explicit path."""
        path=tuple(view) if isinstance(view,(tuple,list)) else (view,)
        if not path or any(not (type(v) is int or isinstance(v,str) and v) for v in path):
            raise VIError('VI_VIEW: use a nonempty path of zero-based indices or unique display titles')
        view=path[0]
        if isinstance(view,str):
            matches=[i for i,key in enumerate(self.ids) if key==view]
            if not matches:matches=[i for i,title in enumerate(self.titles) if title==view]
            if len(matches)!=1:raise VIError('VI_VIEW: supply a unique display title or zero-based index')
            at=matches[0]
        elif type(view) is int and 0<=view<len(self.charts):at=view
        else:raise VIError('VI_VIEW: supply a valid zero-based index or unique display title')
        return at,path[1:]
    def _edit_view(self, view: int | str | tuple, *, data: Any = None, layers: Any = _UNSET, **settings) -> 'Composition':
        """Edit an immediate view, or follow an explicit tuple/list of view selectors.

        Untouched charts retain their existing objects and preloaded frames.
        Returns a retained display; use LiveSession.update explicitly to apply.
        """
        at,tail=self._view_child(view)
        charts=list(self.charts)
        if tail:
            if not isinstance(charts[at],Composition):raise VIError('VI_VIEW: path continues beyond a chart')
            charts[at]=charts[at]._edit_view(tail,data=data,layers=layers,**settings)
        else:
            if layers is not _UNSET:
                if isinstance(charts[at],Composition):raise VIError('VI_LAYER: select one mapped chart for layer edits')
                charts[at]=charts[at]._replace_data(data,layers=layers,**settings)
            else:charts[at]=charts[at]._replace_data(data,**settings) if data is not None else charts[at]._customize(**settings)
        return Composition(charts,kind=self.kind,columns=self.columns,titles=self.titles,
                           height=self.height,width=self.width,label=self.label,partitioned=self.partitioned,**self._placement_args)
    def _relayout(self, *, columns=_UNSET, **placement):
        """Edit only retained placement; leaves/tables/frames keep their objects.
        Live DOM restructuring is not implied; export or mount this result.
        """
        unknown=set(placement)-set(self._placement_args)
        if unknown:raise VIError('VI_LAYOUT: unknown placement fields '+str(unknown))
        args=dict(self._placement_args);args.update(placement)
        return Composition(list(self.charts),kind=self.kind,columns=self.columns if columns is _UNSET else columns,
            titles=self.titles,height=self.height,width=self.width,label=self.label,partitioned=self.partitioned,**args)
    def capture_size(self, capture: dict) -> 'Composition':
        """Write an explicit browser size capture onto a new retained display.

        Column weights and panel heights come from the caller. Dragging in the
        browser does not infer this record by itself.
        """
        import math
        from copy import copy
        if not isinstance(capture, dict) or capture.get('version') != 1:
            raise VIError('VI_CAPTURE: version 1 size capture required')
        boards=list(capture.get('boards') or [])
        def panel_height(panel):
            if not isinstance(panel, dict):raise VIError('VI_CAPTURE: panel height must be at least 100')
            value=panel.get('height')
            if isinstance(value, bool) or not isinstance(value, (int, float)) or not math.isfinite(value) or value < 100:
                raise VIError('VI_CAPTURE: panel height must be at least 100')
            return int(value) if value == int(value) else value
        def visit(node):
            if not isinstance(node, Composition):return node
            if node.kind != 'board':
                return Composition([visit(child) for child in node.charts], kind=node.kind, columns=node.columns, titles=list(node.titles), height=node.height, width=node.width, label=node.label, partitioned=node.partitioned, ids=list(node.ids))
            if not boards:raise VIError('VI_CAPTURE: missing board size capture')
            board=boards.pop(0)
            found={item.get('id'): item for item in (board.get('panels') or []) if isinstance(item, dict)}
            charts=[]
            for index, child in enumerate(node.charts):
                if isinstance(child, Composition):
                    charts.append(visit(child));continue
                panel=found.get(node.ids[index])
                if panel is None:
                    charts.append(child);continue
                cloned=copy(child)
                cloned.height=panel_height(panel)
                cloned._fixed_size=tuple(dict.fromkeys((*getattr(child, '_fixed_size', ()), 'height')))
                charts.append(cloned)
            widths=board.get('widths')
            args=dict(node._placement_args)
            if widths is not None:
                if not isinstance(widths, (list, tuple)) or not widths or any(isinstance(item, bool) or not isinstance(item, (int, float)) or not math.isfinite(item) or item <= 0 for item in widths):
                    raise VIError('VI_CAPTURE: positive column widths required')
                args['widths']=list(widths)
            return Composition(charts, kind='board', columns=node.columns, titles=list(node.titles), height=node.height, width=node.width, label=node.label, partitioned=node.partitioned, ids=list(node.ids), layout=args.get('layout'), widths=args.get('widths'), breakpoints=args.get('breakpoints'), gap=args.get('gap', 18), min_column=args.get('min_column', 280), row_height=args.get('row_height', 220), aspects=args.get('aspects'))
        return visit(self)
    def inspect(self):return dict(family=self.kind,binding='retained; no live browser update',ids=list(self.ids),layout=deepcopy(self._placement_args),titles=list(self.titles),children=[c.inspect() for c in self.charts])

def Display(*charts: Chart, columns: int | None=2, titles: list[str] | None=None,height='auto',width='100%',
            layout=None,widths=None,breakpoints=None,ids=None,gap=18,min_column=280,row_height=220,aspects=None,design=None,theme=None,registry=None,_partitioned=False,**panels) -> Composition:
    """Compose charts. Named panels enable rectangular diagrams and stable selectors.
    Display(main=a, side=b, layout=['main main side'], widths=[1,1,1]).
    Breakpoints map maximum container pixels to complete diagrams; phones stack.
    Nested Display/Tabs/Sections remain ordinary children. No data is transformed.
    """
    if isinstance(panels.get('link'), bool):
        raise VIError("VI_LINK: use explicit matching keys and selection_group on compatible charts; Display does not infer observation relationships")
    if panels:
        if charts or ids is not None:raise VIError('VI_LAYOUT: use positional charts plus ids, or named panels')
        charts=tuple(panels.values());ids=list(panels)
        if titles is None:titles=list(panels)
    result=Composition(list(charts),partitioned=_partitioned,columns=columns,titles=titles,height=height,width=width,
        layout=layout,widths=widths,breakpoints=breakpoints,ids=ids,gap=gap,min_column=min_column,row_height=row_height,aspects=aspects)
    if design is not None or theme is not None:
        from .design import _theme_design, Theme, designs
        selected,registry=_theme_design(theme,design,registry)
        result=result._customize(theme=Theme(selected,registry or designs())) if isinstance(selected,str) else result._customize(design=selected)
    return result

def Tabs(*charts: Chart,titles: list[str] | None=None,height=460,label='Analytical views') -> Composition:
    return Composition(list(charts),kind='tabs',titles=titles,height=height,label=label)

def Sections(*charts: Chart,titles: list[str] | None=None,height=460,label='Analytical sections') -> Composition:
    return Composition(list(charts),kind='sections',titles=titles,height=height,label=label)


def _same_supplied(a, b) -> bool:
    import math
    if a is None and b is None:return True
    if isinstance(a,float) and isinstance(b,float) and math.isnan(a) and math.isnan(b):return True
    if a is None or b is None:return False
    return a==b


def _change_mark(option: dict, points: list) -> dict:
    colors=option.get('color') or []
    ink=next((c for c in colors if isinstance(c,str) and c), '#b45309')
    return dict(id='vi:change',name='Changed since previous state',type='scatter',symbol='circle',symbolSize=18,z=10,
                itemStyle=dict(color='transparent',borderWidth=2,borderColor=ink),data=points,
                tooltip=dict(formatter='Changed since the previous supplied state in this scenario. Display mark only; the supplied value is unchanged.'),
                emphasis=dict(focus='self'))


def Evolution(dt: Any=None,XVar: str | None=None,YVar: str | list[str] | None=None,*,data=None,x: str | None=None,y: str | list[str] | None=None,time: str,keys: str | list[str],scenario: str | list[str] | None=None,
              type: str='line',interval: int=1000,loop: bool=False,autoplay: bool=False,playback_group: str | None=None,
              navigation: str='auto',frame_order: str='time',index: int=1,show_controls: bool=True,guide: dict | None=None,
              holding: str | None=None,emphasize: str='none',title=None,**settings) -> Chart:
    """Play supplied states. `holding` names one dwell column. It is not elapsed time.

    `emphasize='change'` rings entities whose supplied values differ from the
    previous state in the same scenario. The ring is display-only.
    ``Evolution(data, x, y, time=, keys=)`` is the same player as the long mapping names.
    """
    from .charts import _mapping_aliases
    from .spec import spec,from_spec
    dt,XVar,YVar=_mapping_aliases(dt,XVar,YVar,data,x,y)
    family={'bar':'Bars','line':'Lines','area':'Areas','scatter':'Points'}.get(type)
    if family is None:raise VIError('VI_EVOLUTION: bar/line/area/scatter supplied frames supported')
    if navigation not in ('auto','frames'):raise VIError('VI_EVOLUTION: navigation is auto or frames')
    if emphasize not in ('none','change'):raise VIError('VI_EMPHASIS: emphasize is none or change')
    if holding is not None and (not isinstance(holding,str) or not holding):raise VIError('VI_HOLDING: name one supplied duration column')
    key_name=keys if isinstance(keys,str) else (keys[0] if isinstance(keys,(list,tuple)) and len(keys)==1 and isinstance(keys[0],str) else None)
    if type=='scatter' and key_name and 'label_by' not in settings and settings.get('labels') is not False:
        table=frame(dt)
        if key_name in table.columns and table[key_name].n_unique()<=24:
            settings['label_by']=key_name
    native=settings.pop('native',None);layers=settings.pop('layers',None);design=settings.pop('design',None);registry=settings.pop('registry',None);selection_group=settings.pop('selection_group',None)
    s=spec(family,'data',mapping=dict(XVar=XVar,YVar=YVar),args=dict(title=title,**settings),native=native,layers=layers,style=design if isinstance(design,dict) else None,design=design if isinstance(design,str) else None,interactions=dict(selection=dict(keys=[keys] if isinstance(keys,str) else keys, scope='entity'),**({'group':selection_group} if selection_group else {})),frames=dict(data_ref='data',time=time,keys=[keys] if isinstance(keys,str) else keys,scenario=[scenario] if isinstance(scenario,str) else scenario or [],interval=interval,loop=loop,autoplay=autoplay,playback_group=playback_group,navigation=navigation,frame_order=frame_order,index=index,show_controls=show_controls,guide=guide,holding=holding,emphasize=emphasize))
    return from_spec(s,{'data':dt},designs=registry)


def _evolve(s,data,designs,trust_javascript=False):
    from .spec import from_spec
    fr=s['frames'];ref=fr.get('data_ref')
    if ref not in data:raise VIError('SPEC_FRAMES: external frame reference required')
    target=s.get('data') or ref
    d=frame(data[ref]);time=fr.get('time');keys=fr.get('keys');scenario=fr.get('scenario') or []
    keys=[keys] if isinstance(keys,str) else keys;scenario=[scenario] if isinstance(scenario,str) else scenario
    if not time or not keys:raise VIError('SPEC_FRAMES: supplied time and keys required')
    columns(d,scenario+[time]+keys)
    groups=d.partition_by(scenario+[time],maintain_order=True)
    if not groups:raise VIError('SPEC_FRAMES: empty frame collection')
    # Sort only the small frame registry; never reorder supplied observations.
    if fr.get('frame_order','time') not in ('time','supplied'):raise VIError('VI_FRAMES: frame_order is time or supplied')
    if not isinstance(fr.get('interval',1000),(int,float)) or fr.get('interval',1000)<=0:raise VIError('VI_FRAMES: positive interval required')
    if fr.get('frame_order','time')=='time':
        # Native Polars ordering retains ns precision. Python datetime scalars
        # would truncate it, and sorting scenarios would change supplied order.
        registry=d.select(scenario+[time]).unique(maintain_order=True)
        position='__vi_position'
        while position in registry.columns:position+='_'
        registry=registry.with_row_index(position)
        if scenario:
            rank='__vi_scenario'
            while rank in registry.columns:rank+='_'
            scenarios=d.select(scenario).unique(maintain_order=True).with_row_index(rank)
            registry=registry.join(scenarios,on=scenario,how='left',nulls_equal=True).sort([rank,time],nulls_last=True)
        else:registry=registry.sort(time,nulls_last=True)
        groups=[groups[i] for i in registry[position].to_list()]
    options=[];frame_keys=[];labels=[];scenario_keys=[];time_keys=[];scenario_labels={};holdings=[]
    emphasize=fr.get('emphasize') or 'none'
    if emphasize not in ('none','change'):raise VIError('VI_EMPHASIS: emphasize is none or change')
    navigation=fr.get('navigation') or 'auto'
    if navigation not in ('auto','frames'):raise VIError('VI_EVOLUTION: navigation is auto or frames')
    holding_name=fr.get('holding')
    if holding_name is not None and (not isinstance(holding_name,str) or not holding_name):raise VIError('VI_HOLDING: name one supplied duration column')
    if holding_name:columns(d,[holding_name])
    recipe=deepcopy(s);recipe['frames']=None
    original=None
    import math
    previous_by_scenario={}
    for i,g in enumerate(groups):
        # The same identity cannot occupy two rows of one supplied state.
        if g.select(keys).unique().height != g.height:
            raise VIError('VI_FRAMES: an entity tuple must identify at most one row within each frame')
        dataset=dict(data);dataset[target]=g
        chart=from_spec(recipe,dataset,designs=designs,trust_javascript=trust_javascript)
        if original is None:original=chart
        sk=str(tuple((str(g[n].dtype),g[n].cast(pl.String)[0]) for n in scenario)) if scenario else 'all'
        tk=str(g[time].cast(pl.String)[0]);fk=str((sk,str(g[time].dtype),tk))
        if fk in frame_keys:raise VIError('VI_FRAMES: duplicate supplied frame identity')
        frame_keys.append(fk);labels.append(tk);scenario_keys.append(sk);time_keys.append(tk);scenario_labels[sk]=', '.join(f'{n}={g[n].cast(pl.String)[0]}' for n in scenario) or 'All supplied states'
        if holding_name:
            vals=g[holding_name].to_list()
            if not vals or any(isinstance(v,bool) or not isinstance(v,(int,float)) or not math.isfinite(v) for v in vals) or len(set(vals))!=1 or vals[0]<16:
                raise VIError('VI_HOLDING: one finite holding of at least 16 ms on every row of the state; it is not shortened or averaged')
            holdings.append(float(vals[0]))
        from ._data import transport
        coordinates,types=transport(g.head(1),scenario+[time])
        chart._metadata['frame']=dict(key={n:v[0] for n,v in coordinates.items()},key_types=types,index=i+1)
        if emphasize=='change':
            mapping=chart._recipe.get('mapping') or {}
            xname=mapping.get('XVar') or mapping.get('x')
            ynames=mapping.get('YVar') or mapping.get('y')
            if isinstance(ynames,str):ynames=[ynames]
            ynames=list(ynames or [])
            skip=set(scenario+[time]+keys+([holding_name] if holding_name else []))
            comparable=[n for n in g.columns if n not in skip and n in g.columns and not g[n].dtype.is_temporal() and g[n].dtype!=pl.Boolean and (g[n].dtype.is_numeric() or g[n].dtype in (pl.Utf8, pl.String, pl.Categorical))]
            rows=g.to_dicts()
            ids=[tuple(row[k] for k in keys) for row in rows]
            if len(ids)!=len(set(ids)):raise VIError('VI_EMPHASIS: an entity key repeats inside a supplied state; no row pairing is inferred')
            prior_pack=previous_by_scenario.get(sk)
            changed=[];appeared=[];departed=[];points=[]
            if prior_pack is None:
                chart._metadata['display_change']=dict(meaning='Display comparison with the previous supplied state in this scenario. Not a measurement, forecast, or transition probability.',previous=None,changed=[],appeared=[],departed=[])
            else:
                prior_index,prior=prior_pack
                old=prior.to_dicts();old_ids=[tuple(row[k] for k in keys) for row in old]
                if len(old_ids)!=len(set(old_ids)):raise VIError('VI_EMPHASIS: an entity key repeats inside a supplied state; no row pairing is inferred')
                old_at={key:row for key,row in zip(old_ids,old)}
                new_at={key:row for key,row in zip(ids,rows)}
                for key,row in new_at.items():
                    label=' | '.join(str(row[k]) for k in keys)
                    if key not in old_at:appeared.append(label);mark=True
                    else:
                        mark=any(not _same_supplied(row.get(n),old_at[key].get(n)) for n in comparable)
                        if mark:changed.append(label)
                    if mark and xname and ynames and xname in g.columns:
                        at=ids.index(key)
                        coords,_=transport(g.slice(at,1),[xname]+[n for n in ynames if n in g.columns])
                        enc=((chart._option.get('series') or [{}])[0].get('encode') or {})
                        horizontal=enc.get('y')==xname and enc.get('x') in ynames
                        for yname in ynames:
                            if yname not in coords:continue
                            xv,yv=coords[xname][0],coords[yname][0]
                            if xv is None or yv is None:continue
                            if isinstance(yv,(int,float)) and not isinstance(yv,bool) and not math.isfinite(yv):continue
                            points.append([yv,xv] if horizontal else [xv,yv])
                for key,row in old_at.items():
                    if key not in new_at:departed.append(' | '.join(str(row[k]) for k in keys))
                chart._metadata['display_change']=dict(meaning='Display comparison with the previous supplied state in this scenario. Not a measurement, forecast, or transition probability.',previous=prior_index,changed=changed,appeared=appeared,departed=departed)
            previous_by_scenario[sk]=(i+1,g)
            if points:
                chart._option.setdefault('series',[]).append(_change_mark(chart._option,points))
                legend=dict(chart._option.get('legend') or {})
                if legend.get('show') is not False:
                    legend['show']=True
                    legend.setdefault('type','scroll')
                    legend.setdefault('top',36)
                    legend.setdefault('right',12)
                    legend.setdefault('left','auto')
                    chart._option['legend']=legend
        from .guide import guide_option
        chart._option=guide_option(chart._option,g,fr.get('guide'))
        options.append(dict(widget=dict(option=chart._option,controls=chart._controls),metadata=chart._metadata))
    scenarios=list(scenario_labels)
    nav=None if navigation=='frames' else dict(scenarios=scenarios,scenario_keys=scenario_keys,scenario_labels=list(scenario_labels.values()),scenario_names=scenario,time_name=time,time_labels=labels,time_keys=time_keys,
             positions=[[i+1 for i,k in enumerate(scenario_keys) if k==sc] for sc in scenarios],order=fr.get('frame_order','time'))
    index=fr.get('index',1)
    if not isinstance(index,int) or not 1<=index<=len(options):raise VIError('VI_FRAME_INDEX: one-based supplied frame index required')
    selected=options[index-1]
    payload=dict(id='vi-python-supplied',frames=options,keys=frame_keys,labels=labels,index=index,
              navigation=nav,interval=fr.get('interval',1000),loop=fr.get('loop',False),autoplay=fr.get('autoplay',False),group=fr.get('playback_group'),show_controls=fr.get('show_controls',True))
    if holding_name:payload['holdings']=holdings
    original._option=selected['widget']['option'];original._metadata=selected['metadata'];original._frames=payload
    original._recipe=deepcopy(s);used=set(original._datasets)|{ref,s.get('data')};original._datasets={k:frame(data[k]) for k in used if k in data};return original

def World(data: Any, *views: Chart, time: str, keys: str | list[str],
          scenario: str | list[str] | None = None, columns: int = 2,
          titles: list[str] | None = None, interval: int = 1000,
          loop: bool = False, autoplay: bool = False, show_controls: bool = True,
          index: int = 1, frame_order: str = 'time',
          playback_group: str | None = None, selection_group: str | None = None,
          linked_selection: bool = True, guide: dict | None = None, holding: str | None = None, emphasize: str = 'none', description: str | None = None, caption: str | None = None, height: int = 460, width: str | int = '100%') -> Composition:
    """Bind supplied states to ordinary chart templates in one linked display.

    Returns the existing Composition/shared spec, not another world model.
    Supplied time/scenario/keys are explicit; no aggregation or estimation.
    Saved results use ordinary update/evolve/customize/save/open APIs. Native
    charts without a retained mapping require an explicit frame construction.
    Autoplay defaults off; interpolation is visual, never an extra model state.
    """
    from uuid import uuid4
    from .spec import from_spec
    if not views or any(not isinstance(v, Chart) or isinstance(v, Composition) or not v._recipe for v in views):
        raise VIError('VI_WORLD: supply retained chart templates, not native charts or displays')
    if type(linked_selection) is not bool:
        raise VIError('VI_WORLD: linked_selection requires a boolean')
    if type(columns) is not int or columns < 1:
        raise VIError('VI_WORLD: columns requires a positive integer')
    for name,value in [('playback_group',playback_group),('selection_group',selection_group)]:
        if value is not None and (not isinstance(value,str) or not value):
            raise VIError('VI_WORLD: '+name+' requires a nonempty name or None')
    if caption is not None and not isinstance(caption,str):raise VIError('VI_WORLD: caption requires text or None')
    supplied=frame(data)
    # One wrapper snapshot; underlying Polars buffers stay immutable/shared.
    group=playback_group or 'vi-world-'+uuid4().hex
    selection=selection_group or group
    result=[]
    for view in views:
        s=view.to_spec();ref=s.get('data')
        if description is not None:s.setdefault('args',{})['description']=description
        if caption is not None:
            from .design import merge
            s['native']=merge(dict(title=dict(subtext=caption),grid=dict(top=100)),s.get('native') or {})
        if not isinstance(ref,str) or ref not in view._datasets:
            raise VIError('VI_WORLD: each view needs a primary retained table; use existing evolve for process structures')
        datasets=dict(view._datasets);datasets[ref]=supplied
        if linked_selection:
            interaction=dict(s.get('interactions') or {})
            interaction['selection']=dict(keys=[keys] if isinstance(keys,str) else keys,mode='multiple',scope='entity')
            interaction['group']=selection
            s['interactions']=interaction
        # Reuse ordinary evolve validation and its single shared-spec compiler.
        # A lightweight retained shell avoids compiling the full collection once
        # before frame partitioning.
        from copy import copy
        template=copy(view);template._recipe=s;template._datasets=datasets
        player=template._evolve(supplied,time=time,keys=keys,scenario=scenario,
            interval=interval,loop=loop,autoplay=autoplay,show_controls=show_controls,
            index=index,frame_order=frame_order,playback_group=group,guide=guide,
            holding=holding,emphasize=emphasize)
        player.height=height
        player._recipe.setdefault("args",{})["height"]=height
        result.append(player)
    return Display(*result,columns=columns,titles=titles or [v._option.get("title",{}).get("text",f"View {i+1}") for i,v in enumerate(views)],height=height,width=width)
