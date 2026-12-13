"""Represent supplied scientific geometry and analytical results; never estimate."""
from __future__ import annotations
from copy import deepcopy
import json
import math
from typing import Any
import polars as pl
from ._data import frame, transport, columns, identity, VIError
from .core import Chart, library_js
from .design import design_option, merge, DesignRegistry, tokens, theme_name, designs, _theme_design, _intensity_palette, _bar_depth, _rgba, paint_pie, paint_intervals, paint_cartesian3d, paint_candles, paint_supplied_families
from .charts import Bars, Lines, layer, _pick, _mapping_aliases


def _chart(option, family, datasets, mapping=None, args=None, **settings):
    if 'group' in settings or 'display' in settings:
        raise VIError('VI_DISPLAY: ' + str(family) + ' does not partition by group. Build each chart, then compose them with Display.')
    for series in option.get('series',[]):
        if series.get('type') in ('funnel','treemap','sunburst','chord'):series['viHeaderAuto']=True
    registry=settings.pop('registry',None);d=settings.pop('design',None);native=settings.pop('native',None) or {}
    d,registry=_theme_design(settings.pop('theme',None),d,registry)
    if d is None:
        d='nocturne'
        if registry is not None and 'nocturne' not in registry.inspect():
            payload=designs().to_dict();payload['entries'].update(registry.to_dict()['entries']);registry=DesignRegistry(payload)
    if isinstance(d,str) and registry is None:registry=designs()
    placement={n:settings.pop(n) for n in ('width','height') if n in settings}
    selected=registry.get(d) if isinstance(d,str) and registry else d if isinstance(d,dict) else None
    base=design_option(selected);face=tokens(selected)
    if any(k in option for k in ('xAxis3D','grid3D')):
        # Native ECharts image export omits the GL layer in the pinned engine.
        # Keep explicit native opt-in, but do not advertise a blank default export.
        base['toolbox']=merge(base.get('toolbox',{}),dict(show=False))
        base.pop('xAxis',None);base.pop('yAxis',None)
        axis=dict(axisLabel=dict(color=face['ink'],fontFamily=face['font_family'],fontSize=face['font_size']),
                  nameTextStyle=dict(color=face['ink'],fontFamily=face['font_family'],fontSize=face['font_size']))
        for k in ('xAxis3D','yAxis3D','zAxis3D'):option[k]=merge(axis,option.get(k,{}))
    elif not any(k in option for k in ('xAxis','yAxis')):base.pop('xAxis',None);base.pop('yAxis',None)
    out=merge(base,option)
    if family=='Forest':out=paint_intervals(out,(selected or {}).get('colors') or ['#2458A6'],native)
    if family=='Heatmap':out=_intensity_palette(out,(selected or {}).get('colors') or ['#2458a6'])
    if any(isinstance(s, dict) and s.get('type')=='pie' for s in out.get('series') or []):
        out=paint_pie(out,(selected or {}).get('colors'), native)
    series_native=(native or {}).get('series')
    series_native=series_native[0] if isinstance(series_native, list) and series_native else series_native
    native_color=(series_native.get('itemStyle') or {}).get('color') if isinstance(series_native, dict) else None
    if native_color is None and any(isinstance(s, dict) and s.get('type')=='sankey' for s in out.get('series') or []):
        out=_paint_sankey(out,(selected or {}).get('colors'))
    if any(isinstance(s, dict) and s.get('type')=='graph' for s in out.get('series') or []):
        out=_contrast_edge_labels(out, face['ink'])
    if family=='Candles':
        from .navigation import candle_window
        out=paint_candles(out, (selected or {}).get('colors') or [], out.get('backgroundColor') or face['paper'], native)
        out=candle_window(out, native, settings, selected)
        from .navigation import interaction_chrome
        out=interaction_chrome(out, native, quiet=isinstance(selected, dict) and selected.get('interaction')=='quiet')
    if 'grid3D' in out:
        solids=[c for c in ((selected or {}).get('colors') or []) if isinstance(c, str) and c.startswith('#')]
        out=paint_cartesian3d(out, solids, out.get('backgroundColor') or face['paper'], face.get('mode')=='dark', family)
        if not (out.get('tooltip') or {}).get('formatter'):
            out.setdefault('tooltip', {})['formatter']=library_js(
                "function(p){var raw=p&&p.data;var v=(raw&&raw.value)||(Array.isArray(raw)?raw:(p&&p.value))||[];"
                "function shown(x){if(x===null||x===undefined||x==='')return 'missing';"
                "if(typeof x==='number'&&Object.is(x,-0))return '-0';return String(x);}"
                "var name=(p&&(p.name||p.seriesName))||'';var lines=[];if(name)lines.push(String(name));"
                "if(v.length>=3){lines.push('x '+shown(v[0]));lines.push('y '+shown(v[1]));lines.push('z '+shown(v[2]));}"
                "if(v.length>=6){lines.push('end x '+shown(v[3]));lines.push('end y '+shown(v[4]));lines.push('end z '+shown(v[5]));}"
                "return lines.join('<br>');}"
            )
    out=paint_supplied_families(out, (selected or {}).get('colors') or [], out.get('backgroundColor') or face['paper'], face.get('ink'), native)
    recipe=dict(contract='plotengine.spec',version='1.0',family=family,data='data' if 'data' in datasets else None,
                mapping=mapping or {},args=dict(args or {},**placement),style=d if isinstance(d,dict) else {},design=d if isinstance(d,str) else None,native=native)
    c=Chart(out,controls=dict(renderer='canvas',theme=theme_name(face['mode'])),recipe=recipe,datasets=datasets,designs=registry,metadata=dict(contract='plotengine.payload',version='0.1.1',supplied=True),**placement)
    if isinstance(d,str) and registry and registry.inspect(d)['kind']=='theme':c._controls.update(theme=d,registerTheme=dict(name=d,theme=registry.inspect(d).get('native') or {}))
    c=c._customize(native=native,**settings)
    from .native_families import release_calendar_fill
    c._option=release_calendar_fill(c._option,(native or {}).get('calendar') if isinstance(native,dict) else None)
    return c


def _grid_shape(rows):
    """Row-major [y, x] shape when every supplied pair is present once. Missing cells are not filled."""
    pairs=[]
    for row in rows:
        if not isinstance(row,(list,tuple)) or len(row)<2 or row[0] is None or row[1] is None:
            return None
        pairs.append((row[1], row[0]))
    if len(pairs)<4 or len(pairs)!=len(set(pairs)):
        return None
    xs=sorted({p[1] for p in pairs}); ys=sorted({p[0] for p in pairs})
    if len(xs)*len(ys)!=len(pairs):
        return None
    if pairs!=[(y,x) for y in ys for x in xs]:
        return None
    return [len(ys), len(xs)]


def _geometry(dt,x,y,z,kind,*,name,symbol_size: int = 7,**settings):
    d=frame(dt);mesh=d.select([x,y,z]).sort([y,x],nulls_last=True) if kind=='surface' else d
    s,sch=transport(mesh,[x,y,z]);rows=[list(v) for v in zip(s[x],s[y],s[z])]
    axes={k:dict(type='value',name=n) for k,n in [('xAxis3D',x),('yAxis3D',y),('zAxis3D',z)]}
    series=dict(id='vi:geometry',type=kind,coordinateSystem='cartesian3D',data=rows,animation=False)
    if kind=='scatter3D':
        series['symbolSize']=symbol_size
    elif kind=='surface':
        series['shading']='lambert'
        series['wireframe']=dict(show=True,lineStyle=dict(width=0.9,color='rgba(71,85,105,0.42)'))
        shape=_grid_shape(rows)
        if shape: series['dataShape']=shape
    elif kind=='line3D':
        series['lineStyle']=dict(width=3)
    settings.setdefault('height', 720)
    option=dict(grid3D=dict(viewControl=dict(projection='perspective')),tooltip=dict(show=True),**axes,series=[series])
    args=dict(point_size=symbol_size) if kind=='scatter3D' else None
    c=_chart(option,name,{'data':d},dict(x=x,y=y,z=z),args=args,**settings)
    c._metadata['schema']=sch
    view=c._option.get('grid3D',{}).get('viewControl',{})
    c._metadata['display']=dict(projection=view.get('projection'),alpha=view.get('alpha'),beta=view.get('beta'),distance=view.get('distance'),rule='display box and camera only; supplied coordinates are not rescaled, interpolated, or normalized')
    return c

def Surface3D(dt: Any=None,x: str | None=None,y: str | None=None,z: str | None=None,*,data=None,title: str | None = None,design: dict | str | None = None,
              registry: DesignRegistry | None = None,native: dict | None = None,**settings) -> Chart:
    """Supplied surface coordinates. ``Surface3D(data, x, y, z)`` names the table either way."""
    dt=_pick(dt, data, 'data');x=_pick(x, None, 'x');y=_pick(y, None, 'y');z=_pick(z, None, 'z')
    return _geometry(dt,x,y,z,'surface',name='Surface3D',title=title,design=design,registry=registry,native=native,**settings)

def Points3D(dt: Any=None,x: str | None=None,y: str | None=None,z: str | None=None,*,data=None,symbol_size: float = 18,title: str | None = None,native: dict | None = None,**settings) -> Chart:
    dt=_pick(dt, data, 'data');x=_pick(x, None, 'x');y=_pick(y, None, 'y');z=_pick(z, None, 'z')
    return _geometry(dt,x,y,z,'scatter3D',name='vi_points_3d',title=title,native=native,symbol_size=symbol_size,**settings)

def Path3D(dt: Any=None,x: str | None=None,y: str | None=None,z: str | None=None,*,data=None,path: str | list[str] | None=None,order: str | None=None,title: str | None=None,native: dict | None=None,**settings) -> Chart:
    """Explicit supplied trajectories; rows within each path stay supplied unless order is named.

    Omitted path preserves the existing single-trajectory interface. It never
    discovers trajectories from an unrelated identity column.
    """
    dt=_pick(dt,data,'data')
    if path is None and order is None:return _geometry(dt,x,y,z,'line3D',name='vi_path_3d',title=title,native=native,**settings)
    from .scientific import _coordinates
    d,source=_coordinates(dt,[x,y,z]);keys=[path] if isinstance(path,str) else list(path or [])
    if path is not None and (not keys or any(not isinstance(n,str) or n in (x,y,z) for n in keys)):raise VIError('VI_GEOMETRY_PATH: select path keys separate from coordinates')
    columns(d,keys+([order] if order else []))
    if any(d[n].null_count() for n in keys):raise VIError('VI_GEOMETRY_PATH: path identities must be complete')
    if order and d[order].null_count():raise VIError('VI_GEOMETRY_ORDER: supply a complete ordering column')
    identities=identity(d,keys,kind='path') if keys else ['vi:geometry']*d.height
    index='__vi_path_row'
    while index in d.columns:index+='_'
    indexed=d.with_row_index(index)
    parts=indexed.partition_by(keys,maintain_order=True) if keys else [indexed]
    groups=[];series=[];rowsets=[];key_values=[]
    for part in parts:
        if part.height<2:raise VIError('VI_GEOMETRY_PATH: each path needs at least two supplied vertices')
        key=identities[part[index][0]]
        if len(keys)==1 and (d[keys[0]].dtype==pl.String or isinstance(d[keys[0]].dtype,(pl.Categorical,pl.Enum)) or d[keys[0]].dtype==pl.Categorical):key='path:'+str(part[keys[0]][0])
        groups.append(key)
        if order:part=part.sort(order,maintain_order=True)
        rows=part[index].to_list()
        rowsets.append(rows);key_values.append({n:d[n][rows[0]] for n in keys})
        name=' / '.join(str(d[n][rows[0]]) for n in keys) if keys else 'Supplied path'
        series.append(dict(id=key,name=name,type='line3D',coordinateSystem='cartesian3D',data=[[source[n][i] for n in (x,y,z)] for i in rows],lineStyle=dict(width=3),animation=False))
    for field,position,symbol in [('starts',0,'circle'),('ends',-1,'diamond')]:
        series.append(dict(id='supplied-path-'+field,name=field.title(),type='scatter3D',coordinateSystem='cartesian3D',symbol=symbol,data=[dict(name=series[i]['name'],value=[source[n][rows[position]] for n in (x,y,z)]) for i,rows in enumerate(rowsets)],animation=False))
    settings.setdefault('height',720)
    chart=_chart(dict(animation=False,grid3D=dict(viewControl=dict(projection='perspective')),xAxis3D=dict(type='value',name=x),yAxis3D=dict(type='value',name=y),zAxis3D=dict(type='value',name=z),series=series),'vi_path_3d',{'data':d},dict(x=x,y=y,z=z),args=dict(path=keys or None,order=order),title=title,native=native,**settings)
    chart._metadata['geometry']=dict(type='supplied_paths',mapping=dict(x=x,y=y,z=z,path=keys,order=order),paths=dict(keys=key_values,identities=groups,input_rows=[[i+1 for i in rows] for rows in rowsets]),interpolation='visual connections only; no intermediate analytical states',ends='first and last supplied vertices')
    return chart

def Vectors3D(dt: Any=None,x: str | None=None,y: str | None=None,z: str | None=None,xend: str | None=None,yend: str | None=None,zend: str | None=None,*,data=None,id: str | None=None,title=None,**settings) -> Chart:
    """Supplied Cartesian segments plus endpoint marks, as in the R foundation.

    ECharts-GL lines3D is globe/geo3D-only. Cartesian vectors therefore use
    line3D per segment and one scatter3D endpoint series; no scientific estimates.
    """
    dt=_pick(dt, data, 'data')
    x=_pick(x, None, 'x');y=_pick(y, None, 'y');z=_pick(z, None, 'z')
    xend=_pick(xend, None, 'xend');yend=_pick(yend, None, 'yend');zend=_pick(zend, None, 'zend')
    d=frame(dt);names=[x,y,z,xend,yend,zend];s,_=transport(d,names)
    if id:columns(d,[id])
    ids=d[id].to_list() if id else list(range(1,d.height+1))
    if len(set(ids))!=len(ids):raise VIError('VI_GEOMETRY: supplied vector IDs must be unique')
    rows=[list(v) for v in zip(*(s[n] for n in names))]
    n=len(rows)
    width=2.4 if n<=12 else 1.6 if n<=80 else 1.05
    head=11 if n<=12 else 8 if n<=80 else 5
    series=[dict(id='vector:'+str(ids[i]) if id else 'vector-'+str(i+1),name=str(ids[i]),type='line3D',coordinateSystem='cartesian3D',data=[r[:3],r[3:]],lineStyle=dict(width=width),animation=False) for i,r in enumerate(rows)]
    if rows:
        series.append(dict(id='supplied-vector-ends',name='Endpoints',type='scatter3D',coordinateSystem='cartesian3D',symbol='diamond',data=[r[3:] for r in rows],symbolSize=head,animation=False))
        series.append(dict(id='supplied-vector-origins',name='Origins',type='scatter3D',coordinateSystem='cartesian3D',symbol='circle',data=[r[:3] for r in rows],symbolSize=max(4, head-5),animation=False))
    settings.setdefault('height', 720)
    option=dict(grid3D={},legend=dict(show=False),xAxis3D=dict(type='value',name=x),yAxis3D=dict(type='value',name=y),zAxis3D=dict(type='value',name=z),series=series)
    c=_chart(option,'vi_vectors_3d',{'data':d},dict(x=x,y=y,z=z,xend=xend,yend=yend,zend=zend),args=dict(id=id),title=title,**settings)
    c._metadata['geometry']=dict(type='supplied_vector_endpoints',mapping=dict(x=x,y=y,z=z,xend=xend,yend=yend,zend=zend,id=id),interpolation='visual segments; no analytical intermediate states',magnitude='supplied endpoint difference; not normalized')
    view=c._option.get('grid3D',{}).get('viewControl',{})
    c._metadata['display']=dict(projection=view.get('projection'),alpha=view.get('alpha'),beta=view.get('beta'),distance=view.get('distance'),rule='display box and camera only; supplied coordinates are not rescaled, interpolated, or normalized')
    return c

_INTERVAL=library_js("""function(p,api){var ink=api.visual('color')||'#2563eb';var n=p.dataInsideLength;if(typeof n!=='number'||!isFinite(n))n=1;var w=3.1,cap=7,r=6.5;if(n>80){w=1.2;cap=3;r=3;}else if(n>24){w=1.7;cap=4;r=4;}else if(n>8){w=2.35;cap=5.5;r=5;}var c=api.value(1),a=api.coord([api.value(2),c]),b=api.coord([api.value(3),c]),m=api.coord([api.value(0),c]);var shaft={stroke:ink,lineWidth:w,lineCap:'round'};return {type:'group',children:[{type:'line',shape:{x1:a[0],y1:a[1],x2:b[0],y2:b[1]},style:shaft},{type:'line',shape:{x1:a[0],y1:a[1]-cap,x2:a[0],y2:a[1]+cap},style:shaft},{type:'line',shape:{x1:b[0],y1:b[1]-cap,x2:b[0],y2:b[1]+cap},style:shaft},{type:'circle',shape:{cx:m[0],cy:m[1],r:r},style:{fill:ink}}]};}""")
_RELATION_TIP=library_js("function(p){var d=p.data||{};var edge=p.dataType==='edge'||(d.source!=null&&d.target!=null&&d.name==null);if(edge){var text=(d.source||'')+' -> '+(d.target||'');if(d.value!==undefined&&d.value!==null)text=text+': '+d.value;return text;}return d.name||p.name||'';}")

def Forest(dt: Any=None,label: str | None=None,estimate: str | None=None,lower: str | None=None,upper: str | None=None,*,data=None,title=None,reference: float | None = None,
           keys: str | list[str] | None = None, selection_group: str | None = None,
           selection: str = 'multiple', selection_scope: str = 'row',
           tooltip_fields: list[str] | None = None, width: str | int = '100%', height: str | int | None = None,
           group: str | None=None, display: Any=None, **settings) -> Chart:
    """Represent supplied intervals with the common identity/tooltip lifecycle.

    Estimates and bounds are supplied; no interval or confidence level is inferred.
    Named identity arguments match ordinary charts and survive save/open/evolve.
    ``Forest(data, label, estimate, lower, upper)`` names the table either way.
    """
    dt=_pick(dt, data, 'data')
    label=_pick(label, None, 'label');estimate=_pick(estimate, None, 'estimate')
    lower=_pick(lower, None, 'lower');upper=_pick(upper, None, 'upper')
    if keys is not None and (not isinstance(keys,(str,list,tuple)) or isinstance(keys,str) and not keys or isinstance(keys,(list,tuple)) and any(not isinstance(n,str) or not n for n in keys)):
        raise VIError('VI_SELECTION: keys requires explicit column names')
    if selection not in ('multiple','single','none') or selection_scope not in ('row','entity'):
        raise VIError('VI_SELECTION: unsupported mode/scope')
    if selection_group is not None and (not isinstance(selection_group,str) or not selection_group):
        raise VIError('VI_SELECTION: selection_group requires a nonempty name')
    if tooltip_fields is not None and (not isinstance(tooltip_fields,(list,tuple)) or not tooltip_fields or any(not isinstance(n,str) or not n for n in tooltip_fields)):
        raise VIError('VI_TOOLTIP: tooltip_fields requires nonempty column names')
    from .group_display import compose_groups
    child=dict(settings)
    child.update(label=label, estimate=estimate, lower=lower, upper=upper, title=title, reference=reference, keys=keys,
                 selection_group=selection_group, selection=selection, selection_scope=selection_scope,
                 tooltip_fields=tooltip_fields, width=width, height=height)
    presented=compose_groups(lambda part, **kw: Forest(data=part, **kw), dt, group, display, child, series=False, family='Forest')
    if presented is not None:
        return presented
    d=frame(dt)
    if title is None:title='Supplied effect intervals'
    key_cols=[keys] if isinstance(keys,str) else list(keys or [])
    mapped=[estimate,label,lower,upper];extras=[n for n in dict.fromkeys(tooltip_fields or []) if n not in mapped]
    columns(d,key_cols);source,schema=transport(d,mapped+extras)
    rows=[list(v) for v in zip(*(source[n] for n in mapped+extras))]
    if any((row[2] is None) != (row[3] is None) for row in rows):
        raise VIError("VI_FOREST_ONE_SIDED: one-sided bounds need a supported open-ended glyph; supply both endpoints or both missing")
    encoded=identity(d,key_cols) if key_cols else []
    if key_cols and selection_scope=='row' and len(set(encoded))!=len(encoded):
        raise VIError("VI_SELECTION: duplicate row identities; use selection_scope='entity' for repeated entities")
    series=dict(id='vi:interval',type='custom',renderItem=_INTERVAL,data=rows,encode=dict(x=[0,2,3],y=1))
    if tooltip_fields is not None:
        # Explicit indices avoid ambiguity when the same column fills two roles.
        series['encode']['tooltip']=[(mapped+extras).index(n) for n in tooltip_fields]
        series['dimensions']=[dict(name='vi:interval:'+str(i),displayName=n) for i,n in enumerate(mapped+extras)]
    if key_cols:
        series['data']=[dict(value=row,name=encoded[i],viKey=encoded[i]) for i,row in enumerate(rows)]
        series['selectedMode']=False if selection=='none' else selection
    tooltip=dict(trigger='item', confine=True)
    if tooltip_fields is None:
        tooltip['formatter']=library_js(
            "function(p){var v=(p&&(p.value||p.data))||[];"
            "function shown(x){if(x===null||x===undefined||x==='')return 'missing';"
            "if(typeof x==='number'&&Object.is(x,-0))return '-0';return String(x);}"
            "var name=v.length>1&&v[1]!=null?v[1]:(p.name||'');"
            "return name+'<br>Estimate: '+shown(v[0])+'<br>Lower: '+shown(v[2])+'<br>Upper: '+shown(v[3]);}"
        )
    option=dict(animation=False,title=dict(text=title,subtext='supplied interval; level unspecified'),tooltip=tooltip,xAxis=dict(type='value',name=estimate,nameLocation='middle',nameGap=32),yAxis=dict(type='category',data=source[label],inverse=True),grid=dict(left=100,right=40,bottom=64,top=65,containLabel=True),series=[series])
    if reference is not None:option['series'].append(dict(id='vi:reference',type='line',data=[],markLine=dict(silent=True,symbol='none',data=[dict(xAxis=reference)],label=dict(formatter='Reference '+format(reference, 'g')),lineStyle=dict(type='dashed',color='#64748b'))))
    args=dict(reference=reference)
    if tooltip_fields is not None:args['tooltip_fields']=list(tooltip_fields)
    c=_chart(option,'Forest',{'data':d},dict(label=label,estimate=estimate,lower=lower,upper=upper),args=args,title=title,width=width,height=height,**settings)
    c._recipe['interactions']=dict(**({'group':selection_group} if selection_group else {}),**({'selection':dict(keys=key_cols,mode=selection,scope=selection_scope)} if key_cols else {}))
    if selection_group:c._controls['group']=selection_group
    c._metadata['schema']=schema
    return c


def _native_series(native) -> list:
    series=(native or {}).get('series') if isinstance(native, dict) else None
    if isinstance(series, dict):return [series]
    if isinstance(series, list):return [item if isinstance(item, dict) else {} for item in series]
    return []


def _native_at(series: list, index: int, *path):
    if index>=len(series):return None
    cur=series[index]
    for key in path:
        if not isinstance(cur, dict) or key not in cur:return None
        cur=cur[key]
    return cur


def _hexes(values) -> list:
    return [c for c in values or [] if isinstance(c, str) and len(c)==7 and c.startswith('#')]


def _theme_colors(chart: Chart) -> list:
    recipe=chart._recipe or {}
    style=recipe.get('style') if isinstance(recipe.get('style'), dict) else {}
    colors=_hexes(style.get('colors'))
    if colors:return colors
    design_name=recipe.get('design')
    if design_name and chart._designs:
        colors=_hexes((chart._designs.get(design_name) or {}).get('colors'))
        if colors:return colors
    colors=_hexes(chart.option.get('color'))
    return colors or ['#2458A6']


def _present_histogram(chart: Chart, native: dict) -> None:
    """Touching square bins of the supplied categories. Widths are not estimated."""
    user=_native_series(native)
    colors=_theme_colors(chart)
    for i,series in enumerate(chart._option.get('series') or []):
        if series.get('type')!='bar':continue
        if _native_at(user, i, 'barCategoryGap') is None:series['barCategoryGap']='0%'
        if _native_at(user, i, 'barGap') is None:series['barGap']='0%'
        if _native_at(user, i, 'barMaxWidth') is None:series.pop('barMaxWidth', None)
        style=series.setdefault('itemStyle', {})
        if _native_at(user, i, 'itemStyle', 'borderRadius') is None:style['borderRadius']=0
        if _native_at(user, i, 'itemStyle', 'color') is None:
            style['color']=_bar_depth(colors[i%len(colors)])


def _strip_generated_end_labels(option: dict, native: dict) -> None:
    if 'media' not in (native or {}):
        kept=[]
        for branch in option.get('media') or []:
            series=(branch.get('option') or {}).get('series')
            generated=isinstance(series, list) and series and all(isinstance(item, dict) and set(item)=={'endLabel'} and (item.get('endLabel') or {}).get('show') is False for item in series)
            if not generated:kept.append(branch)
        option['media']=kept
    user=_native_series(native)
    for i,series in enumerate(option.get('series') or []):
        if _native_at(user, i, 'endLabel') is not None:continue
        if 'areaStyle' in series:series.pop('endLabel', None)
    grid_owned=isinstance((native or {}).get('grid'), dict) and 'right' in native['grid']
    grid=option.get('grid')
    if not grid_owned and isinstance(grid, dict) and grid.get('right')==120 and not any(isinstance(s, dict) and 'endLabel' in s for s in option.get('series') or []):
        grid['right']=75


def _present_density(option: dict, native: dict, colors: list) -> None:
    """A translucent wash and native monotone drawing of supplied coordinates."""
    user=_native_series(native)
    for i,series in enumerate(option.get('series') or []):
        if series.get('type')!='line':continue
        if _native_at(user, i, 'smoothMonotone') is None:series['smoothMonotone']='x'
        color=colors[i%len(colors)]
        if _native_at(user, i, 'lineStyle', 'color') is None and _native_at(user, i, 'itemStyle', 'color') is None:
            series.setdefault('lineStyle', {})['color']=color
            series.setdefault('itemStyle', {})['color']=color
        authored=_native_at(user, i, 'areaStyle')
        style=series.setdefault('areaStyle', {})
        if not isinstance(authored, dict) or 'color' not in authored:style.setdefault('color', color)
        if not isinstance(authored, dict) or 'opacity' not in authored:style.setdefault('opacity', 0.30)
    _strip_generated_end_labels(option, native)


def _mark_distribution(chart, kind: str, native: dict):
    if getattr(chart, 'kind', None) in ('board', 'tabs', 'sections'):
        for child in chart.charts:
            _mark_distribution(child, kind, native)
        return chart
    if kind == 'histogram':
        _present_histogram(chart, native)
    elif kind == 'density':
        _present_density(chart._option, native, _theme_colors(chart))
    chart._recipe['family'] = 'Distribution'
    chart._recipe.setdefault('args', {})['kind'] = kind
    return chart


def Distribution(dt: Any | None=None, x: str | None=None, y: str | list | None=None, *, XVar: str | None=None, YVar: str | list | None=None, data: Any=None, kind: str='density', title=None, group: str | None=None, display: Any=None, **settings) -> Chart:
    """Draw supplied density, histogram, or quantile coordinates.

    No bins, densities, quantiles, or smoothers are calculated. A histogram uses
    the supplied category and height columns as touching bars. Variable numeric
    widths are the R Histogram geometry. Quantile-quantile pairs are points.
    """
    if kind not in ('density','histogram','qq'):raise VIError('VI_DISTRIBUTION: supply density, histogram or qq coordinates')
    if data is not None:
        if dt is not None:raise VIError('VI_ARGUMENT: supply dt or data, not both')
        dt=data
    if x is None:x=XVar
    elif XVar is not None and XVar!=x:raise VIError('VI_ARGUMENT: supply x or XVar, not both')
    if y is None:y=YVar
    elif YVar is not None and YVar!=y:raise VIError('VI_ARGUMENT: supply y or YVar, not both')
    if not isinstance(x, str) or not x or y is None or y=='' or y==[]:raise VIError('VI_MAPPING: x and y are required')
    native=settings.get('native') or {}
    forwarded=dict(settings)
    if group is not None:forwarded['group']=group
    if display is not None:forwarded['display']=display
    if kind=='histogram':
        c=Bars(dt, x, y, title=title, **forwarded)
    elif kind=='qq':
        from .charts import Points
        c=Points(dt, x, y, title=title, **forwarded)
    else:
        extra={}
        if 'show_symbol' not in forwarded:extra['show_symbol']=False
        if 'smooth' not in forwarded:
            d=frame(dt)
            parts=d.partition_by(group,maintain_order=True) if isinstance(group,str) and group in d.columns else [d]
            def ordered(part):
                if x not in part.columns or not part[x].dtype.is_numeric():return False
                previous=None
                for value in part[x]:
                    if value is None:previous=None;continue
                    if not math.isfinite(value) or previous is not None and value<=previous:return False
                    previous=value
                return True
            extra['smooth']=all(ordered(part) for part in parts)
        if 'line_width' not in forwarded:extra['line_width']=2.5
        c=Lines(dt, x, y, title=title, **extra, **forwarded)
    return _mark_distribution(c, kind, native)


def Heatmap(dt: Any=None,XVar: str=None,YVar: str=None,ZVar: str=None,*,data=None,x=None,y=None,value=None,
            title=None,domain=None,cell_border_width: float=.5,cell_border_color: str | None=None,
            cell_contrast: bool=False, group: str | None=None, display: Any=None, **settings) -> Chart:
    """Supplied matrix cells, native color scale and explicit ordering; no clustering/imputation."""
    from .charts import _mapping_aliases
    dt,XVar,YVar=_mapping_aliases(dt,XVar,YVar,data,x,y)
    if value is not None:
        if ZVar is not None:raise VIError('VI_ARGUMENT: supply ZVar or value, not both')
        ZVar=value
    import math
    if type(cell_border_width) not in (int,float) or not math.isfinite(cell_border_width) or cell_border_width<0:raise VIError('VI_HEATMAP: cell_border_width must be finite and nonnegative')
    if cell_border_color is not None and (not isinstance(cell_border_color,str) or not cell_border_color):raise VIError('VI_HEATMAP: cell_border_color requires a color string')
    if type(cell_contrast) is not bool:raise VIError('VI_HEATMAP: cell_contrast requires a boolean')
    if domain is not None and (not isinstance(domain,(tuple,list)) or len(domain)!=2 or any(type(v)not in (int,float)or not math.isfinite(v)for v in domain)or domain[0]>=domain[1]):raise VIError('VI_HEATMAP: domain requires two finite increasing numbers')
    from .group_display import compose_groups
    child=dict(settings)
    child.update(XVar=XVar, YVar=YVar, ZVar=ZVar, title=title, domain=domain, cell_border_width=cell_border_width, cell_border_color=cell_border_color, cell_contrast=cell_contrast)
    presented=compose_groups(lambda part, **kw: Heatmap(data=part, **kw), dt, group, display, child, series=False, family='Heatmap')
    if presented is not None:
        return presented
    d=frame(dt);s,_=transport(d,[XVar,YVar,ZVar])
    def category_order(column, values):
        seen=list(dict.fromkeys(values))
        if isinstance(column.dtype, pl.Enum):
            levels=column.dtype.categories.to_list()
            ordered=[v for v in levels if v in set(seen)]
            return ordered+[v for v in seen if v not in set(ordered)]
        return seen
    xs=category_order(d[XVar], s[XVar]);ys=category_order(d[YVar], s[YVar]);xi={v:i for i,v in enumerate(xs)};yi={v:i for i,v in enumerate(ys)}
    rows=[[xi[x],yi[y],v] for x,y,v in zip(s[XVar],s[YVar],s[ZVar])];values=[v for v in s[ZVar] if v is not None]
    # A long strip stays unlabeled. A compact matrix, such as seven rows by
    # a day of hours, keeps a reading in every cell.
    readable=len(rows)<=100 or (len(xs)<=31 and len(ys)<=16 and len(rows)<=250)
    # Many category labels rotate. Overlap hiding keeps them from painting one dark band,
    # and the color scale stays a thin bar instead of a slider across those labels.
    wide_x = len(xs) > 12
    option=dict(toolbox=dict(feature=dict(dataView=dict(show=True,readOnly=True,title='Data',lang=['Data','Close','Refresh']))),
                xAxis=dict(type='category',data=xs,name='' if wide_x else XVar,nameLocation='middle',nameGap=34,splitArea=dict(show=False),
                           axisLine=dict(lineStyle=dict(color='#D5DDE3',width=1)),
                           axisLabel=dict(rotate=40 if len(xs)>8 else 0,interval=0,hideOverlap=True if wide_x else not readable,fontSize=11,color='#5E6A75')),
                yAxis=dict(type='category',data=ys,name='' if len(ys) >= 5 else YVar,nameLocation='middle',nameRotate=90,nameGap=56,splitArea=dict(show=False),
                           axisLine=dict(lineStyle=dict(color='#D5DDE3',width=1)),
                           axisLabel=dict(interval=0,hideOverlap=len(ys)>16,fontSize=12,width=88,overflow='truncate',color='#5E6A75')),
                grid=dict(top=28,bottom=96 if len(xs)>8 else 48,left=12,right=16,containLabel=True),tooltip=dict(trigger='item',confine=True),
                visualMap=dict(min=domain[0] if domain is not None else min(values,default=0),max=domain[1] if domain is not None else max(values,default=1),calculable=False,orient='horizontal',left='center',bottom=4,itemWidth=8,itemHeight=96,
                               inRange=dict(color=['#f7fbff','#6baed6','#2171b5','#08306b'])),
                series=[dict(type='heatmap',id='vi:heatmap',data=rows,
                             label=dict(show=readable,formatter='{@[2]}',color='#10233a',fontSize=11,textBorderColor='#ffffff',textBorderWidth=1),
                             labelLayout=dict(hideOverlap=not readable),
                             itemStyle=dict(borderWidth=cell_border_width,**(dict(borderColor=cell_border_color)if cell_border_color else {})),
                             emphasis=dict(itemStyle=dict(borderWidth=2,borderColor='#94a3b8'),focus='self'))])
    # A readable matrix keeps every category in view. A larger grid still
    # opens a category window so labels do not collide.
    from .navigation import nav_pair
    # Long category labels need a window even when the matrix has few rows.
    windowed = not readable or (len(xs) > 20 and max(len(str(x)) for x in xs) > 4)
    option['grid']['viCategoryAuto']=windowed
    if windowed:
        option['dataZoom']=nav_pair('x',ident='vi-category-x')+nav_pair('y',ident='vi-category-y')
        for z in option['dataZoom']:
            count=len(xs) if 'xAxisIndex' in z else len(ys)
            z.update(startValue=0,endValue=max(0,min(count,20)-1),rangeMode=['value','value'],disabled=True)
            z.pop('start',None);z.pop('end',None)
            if z['type']=='slider':z['show']=False
    if 'height' not in settings:settings['height']=None
    return _chart(option,'Heatmap',{'data':d},dict(XVar=XVar,YVar=YVar,ZVar=ZVar),args=dict(domain=domain,cell_border_width=cell_border_width,cell_border_color=cell_border_color,cell_contrast=cell_contrast),title=title,**settings)


def _candle_number(value, field: str):
    if value is None: return None
    if isinstance(value, bool) or not isinstance(value, (int, float)) or not math.isfinite(value):
        raise VIError('VI_OHLC: '+field+' requires a plain number or null; no correction or estimation')
    return float(value)


def _candle_tooltip(open_name: str, close_name: str, low_name: str, high_name: str) -> Any:
    labels=json.dumps([open_name, close_name, low_name, high_name])
    return library_js(
        "function(p){var v=(p&&Array.isArray(p.value))?p.value:[];"
        "function shown(x){if(x===null||x===undefined||x==='')return 'missing';"
        "if(typeof x==='number'&&Object.is(x,-0))return '-0';"
        "if(typeof x==='number'&&!isFinite(x))return 'missing';return String(x);}"
        "var open,close,low,high;"
        "if(v.length>=5&&typeof v[1]!=='string'){open=v[1];close=v[2];low=v[3];high=v[4];}"
        "else{open=v[0];close=v[1];low=v[2];high=v[3];}"
        "var name=(p&&p.name)?String(p.name):'';"
        "var rel='missing';"
        "if(typeof open==='number'&&typeof close==='number'&&isFinite(open)&&isFinite(close))"
        "rel=close>open?'close above open':(close<open?'close below open':'close equals open');"
        f"var labels={labels};var lines=[];if(name)lines.push(name);lines.push(rel);"
        "lines.push(labels[0]+' '+shown(open));lines.push(labels[1]+' '+shown(close));"
        "lines.push(labels[2]+' '+shown(low));lines.push(labels[3]+' '+shown(high));"
        "return lines.join('<br/>');}"
    )


def Candles(dt: Any=None,XVar: str | None=None,Open: str='open',Close: str='close',Low: str='low',High: str='high',*,data=None,x: str | None=None,title=None,group: str | None=None,display: Any=None,**settings) -> Chart:
    """Supplied OHLC. Missing rows stay gaps. Periods are not filled and no indicator is added.

    ``Candles(data, x)`` uses columns named open, close, low, and high unless those names are passed.
    """
    dt=_pick(dt, data, 'data')
    XVar=_pick(XVar, x, 'x')
    names=[XVar, Open, Close, Low, High]
    if any(not isinstance(n, str) or not n for n in names) or len(set(names))!=5:
        raise VIError('VI_OHLC: select four distinct OHLC columns and a separate category column')
    from .group_display import compose_groups
    child=dict(settings)
    child.update(XVar=XVar, Open=Open, Close=Close, Low=Low, High=High, title=title)
    presented=compose_groups(lambda part, **kw: Candles(data=part, **kw), dt, group, display, child, series=False, family='Candles')
    if presented is not None:
        return presented
    d=frame(dt);s,_=transport(d,names)
    labels=[]
    for value in s[XVar]:
        if value is None or value=='':
            raise VIError('VI_OHLC: the category column requires a nonmissing label on every row')
        labels.append(str(value))
    if len(labels)!=len(set(labels)):
        raise VIError('VI_OHLC: one supplied OHLC row per category')
    rows=[]
    for raw_open, raw_close, raw_low, raw_high in zip(s[Open], s[Close], s[Low], s[High]):
        op, cl, lo, hi=(_candle_number(raw_open,'open'), _candle_number(raw_close,'close'), _candle_number(raw_low,'low'), _candle_number(raw_high,'high'))
        if op is None or cl is None or lo is None or hi is None:
            rows.append([None, None, None, None])
            continue
        if lo>min(op, cl) or hi<max(op, cl) or lo>hi:
            raise VIError('VI_OHLC: low<=open/close<=high required; no correction or estimation')
        rows.append([op, cl, lo, hi])
    n=len(rows)
    # A percent of the category slot tracks both the candle count and the viewport.
    if n<=8: body=('48%', 12)
    elif n<=24: body=('58%', 6)
    elif n<=80: body=('72%', 3)
    else: body=('86%', 2)
    axis_label=dict(hideOverlap=True, margin=12)
    # The category name sits under the dates. An end-placed name clips, and
    # rotated labels need a wider gap so the name is not drawn through them.
    name_gap, grid_bottom=28, 64
    if n>16:
        axis_label['rotate']=32
        name_gap, grid_bottom=64, 108
    if 'height' not in settings: settings['height']=520 if n<=12 else 580
    viewport=settings.pop('viewport', None)
    option=dict(
        xAxis=dict(type='category', data=labels, name=XVar, nameLocation='middle', nameGap=name_gap, axisLabel=axis_label),
        yAxis=dict(type='value', name=Close, scale=True, nameLocation='middle', nameGap=40),
        tooltip=dict(trigger='item', confine=True),
        legend=dict(show=False),
        aria=dict(enabled=True, decal=dict(show=False)),
        grid=dict(left=16, right=28, top=72, bottom=grid_bottom, containLabel=True),
        series=[dict(type='candlestick', id='vi:candles', name='Supplied OHLC', data=rows,
                     barMaxWidth=body[0], barMinWidth=body[1], selectedMode='single',
                     emphasis=dict(focus='self', itemStyle=dict(borderWidth=2, shadowBlur=10, shadowColor='rgba(20,37,61,0.22)')),
                     select=dict(itemStyle=dict(borderWidth=2)),
                     tooltip=dict(formatter=_candle_tooltip(Open, Close, Low, High)))])
    chart=_chart(option,'Candles',{'data':d},dict(XVar=XVar,Open=Open,Close=Close,Low=Low,High=High),title=title,**settings)
    if viewport is not None:
        if not isinstance(viewport, dict):
            raise VIError('VI_NAVIGATE: viewport requires x and y percent windows')
        chart=chart._navigate(x=viewport.get('x'), y=viewport.get('y'))
    return chart


def Pie(dt: Any=None,LabelVar: str | None=None,ValueVar: str | None=None,*,data=None,label: str | None=None,value: str | None=None,hole=0,rose=False,title=None,group: str | None=None,display: Any=None,**settings) -> Chart:
    """Supplied slice names and values. A hole is the inner radius. No share or total is computed.

    ``Pie(data, label, value)`` is the same chart as ``Pie(dt, LabelVar, ValueVar)``.
    ``labels`` still means whether to draw slice text, not the name column.
    """
    dt=_pick(dt, data, 'data')
    LabelVar=_pick(LabelVar, label, 'label')
    ValueVar=_pick(ValueVar, value, 'value')
    import math
    if type(hole) is bool or not isinstance(hole,(int,float)) or not math.isfinite(hole) or hole<0 or hole>90:
        raise VIError('VI_PIE: hole is an inner radius from 0 to 90')
    if rose is not False and rose not in ('radius','area'):
        raise VIError('VI_PIE: rose is False, radius, or area')
    from .group_display import compose_groups
    child=dict(settings)
    child.update(LabelVar=LabelVar, ValueVar=ValueVar, hole=hole, rose=rose, title=title)
    presented=compose_groups(lambda part, **kw: Pie(data=part, **kw), dt, group, display, child, series=False, family='Pie')
    if presented is not None:
        return presented
    d=frame(dt);s,_=transport(d,[LabelVar,ValueVar])
    if title is None:title=ValueVar[:1].upper()+ValueVar[1:]+' by '+LabelVar
    settings.setdefault('height',560)
    labels=list(s[LabelVar]);values=list(s[ValueVar]);outside=len(labels)<=6
    native=settings.get('native') or {}
    series=dict(type='pie',id='vi:pie',radius=[f'{hole}%','72%'],center=['50%','46%'],avoidLabelOverlap=True,
                itemStyle=dict(borderWidth=3 if hole else 2,borderRadius=8 if hole else 4),
                label=dict(show=outside,position='outside',formatter='{b}\n{c}',fontWeight=600,fontSize=13 if outside else 11),
                labelLine=dict(show=outside,length=12,length2=10),labelLayout=dict(hideOverlap=True),
                emphasis=dict(focus='self',scale=True,scaleSize=6),
                data=[dict(name=n,value=v) for n,v in zip(labels,values)])
    if rose:series['roseType']=rose
    option=dict(series=[series],legend=dict(type='scroll',bottom=8,left='center',show=not outside),
                tooltip=dict(trigger='item',confine=True,formatter='{b}: {c}'),
                toolbox=dict(show=True,right=20,top=18,itemSize=15,feature=dict(
                    saveAsImage=dict(title='Save image',pixelRatio=2),
                    dataView=dict(show=True,readOnly=True,title='Data',lang=['Data','Close','Refresh']),
                    restore=dict(title='Reset view'))),
                aria=dict(enabled=True,decal=dict(show=False)))
    if 'media' not in native and settings.get('labels') is not False and settings.get('legend') not in ('none', False):
        narrow_label=dict(show=True,position='outside',formatter='{b}\n{c}',fontSize=11) if rose else dict(show=True,position='inside',formatter='{c}',fontSize=14,fontWeight=600)
        narrow_line=dict(show=True,length=8,length2=6) if rose else dict(show=False)
        queries=[]
        if rose is False:
            queries.append(dict(query=dict(maxWidth=640),option=dict(series=[dict(
                radius=[f'{hole}%','54%'], center=['50%','50%'],
                label=dict(fontSize=12, width=84, overflow='break'),
                labelLine=dict(length=6, length2=6))])))
        queries.append(dict(query=dict(maxWidth=420),option=dict(
            title=dict(textStyle=dict(width=240,overflow='break'),subtextStyle=dict(width=240,overflow='break')),
            series=[dict(label=narrow_label,labelLine=narrow_line,**({} if rose else dict(radius=[f'{hole}%','72%'],center=['50%','52%'])))],
            legend=dict(show=True,type='scroll'))))
        option['media']=queries
    return _chart(option,'Pie',{'data':d},dict(LabelVar=LabelVar,ValueVar=ValueVar),args=dict(hole=hole,rose=rose),title=title,**settings)


def _place_graph_labels(marks, settings) -> None:
    """Point a long name on the right-hand extreme back into the frame.

    Layout none stretches the supplied extent to the series box. An explicit
    series label position stays as the caller wrote it.
    """
    native = settings.get('native') or {}
    series = native.get('series')
    if isinstance(series, list):
        series = series[0] if series else None
    if isinstance(series, dict) and isinstance(series.get('label'), dict) and series['label'].get('position'):
        return
    xs = []
    for mark in marks:
        x = mark.get('x')
        if isinstance(x, bool) or not isinstance(x, (int, float)):
            return
        xs.append(float(x))
    span = max(xs) - min(xs) if xs else 0
    if span <= 0:
        return
    hi = max(xs)
    for mark, x in zip(marks, xs):
        if hi - x <= span * 0.08:
            mark['label'] = dict(position='left')
            mark['viInwardLabel'] = True


def _graph_placement(nodes,links,d,x,y,layout,default,layered=False):
    allowed=('none','supplied','force','circular')+(('layered',) if layered else ())
    chosen=layout or ('none' if x is not None and y is not None else default)
    if chosen not in allowed:raise VIError('VI_SCENE_LAYOUT: use '+', '.join(allowed))
    if (x is None)!=(y is None):raise VIError('VI_SCENE_COORDINATE: supply x and y together')
    if chosen in ('none','supplied'):
        if x is None and {'x','y'}<=set(d.columns):x,y='x','y'
        if x is None:raise VIError('VI_SCENE_COORDINATE: supplied layout requires numeric x and y columns')
    if x is not None:
        from .scientific import _coordinates
        _,s=_coordinates(d,[x,y])
        for i,n in enumerate(nodes):n.update(x=s[x][i],y=s[y][i])
    if chosen=='layered':
        # Same first-traversal rank rule as R .vi_scene_assign_layers. These
        # positions are display placement, not supplied scientific coordinates.
        ids=[n['id'] for n in nodes];adj={n:[] for n in ids};targets=set()
        for e in links:adj[e['source']].append(e['target']);targets.add(e['target'])
        ranks={}
        for root in sorted(set(ids)-targets)+sorted(ids):
            if root in ranks:continue
            ranks[root]=0;queue=[root]
            for parent in queue:
                for child in sorted(set(adj[parent])):
                    if child not in ranks:ranks[child]=ranks[parent]+1;queue.append(child)
        for rank in sorted(set(ranks.values())):
            members=sorted(n for n in ids if ranks[n]==rank)
            for row,n in enumerate(members):
                node=nodes[ids.index(n)];node.update(x=rank,y=row-(len(members)-1)/2)
        return 'none'
    return 'none' if chosen=='supplied' else chosen


def Scene(nodes: Any,relationships: Any = None,*,id: str='id',label: str='label',source: str='source',target: str='target',
          x: str | None=None,y: str | None=None,value: str | None=None,layout: str | None=None,title=None,selection_group: str | None=None,relationship_id: str | None=None,groups: Any=None,annotations: Any=None,**settings) -> Chart:
    if layout in ('force','circular'):
        if groups is not None or annotations is not None:
            raise VIError('VI_SCENE_LAYOUT: native force/circular layout does not support scene group boxes or annotations')
        return _graph_scene(nodes,relationships,id=id,label=label,source=source,target=target,x=x,y=y,value=value,layout=layout,title=title,selection_group=selection_group,relationship_id=relationship_id,**settings)
    from ._scene import scene
    return scene(nodes,relationships,groups,annotations,id=id,label=label,source=source,target=target,x=x,y=y,value=value,layout=layout,title=title,selection_group=selection_group,relationship_id=relationship_id,**settings)


def _graph_scene(nodes: Any,relationships: Any = None,*,id: str='id',label: str='label',source: str='source',target: str='target',
                 x: str | None=None,y: str | None=None,value: str | None=None,layout: str | None=None,title=None,selection_group: str | None=None,relationship_id: str | None=None,**settings) -> Chart:
    d=frame(nodes);columns(d,[id]);key=identity(d,[id]);s,_=transport(d,[id]+([label] if label in d.columns else [])+([x,y] if x and y else []))
    supplied_ids=s[id]
    if any(v is None for v in supplied_ids) or len(set(supplied_ids))!=len(supplied_ids):raise VIError('VI_IDENTITY: process nodes require distinct non-null supplied IDs')
    node_ids=set(supplied_ids)
    marks=[]
    for i,n in enumerate(s[id]):
        m=dict(id=str(n),name=s.get(label,s[id])[i],viKey=key[i],symbolSize=35)
        if x and y:m.update(x=s[x][i],y=s[y][i])
        marks.append(m)
    links=[];datasets={'nodes':d}
    if relationships is not None:
        edges=frame(relationships);columns(edges,[source,target]);src,_=transport(edges,[source,target]+([value] if value else []));datasets['relationships']=edges
        if relationship_id is not None and (not isinstance(relationship_id,str) or not relationship_id):raise VIError('VI_RELATIONSHIP_IDENTITY: one supplied relationship ID column required')
        edge_role=relationship_id or ('id' if 'id' in edges.columns else None)
        edge_keys=identity(edges,[edge_role],kind='relationship') if edge_role else None
        if edge_role and edges[edge_role].null_count():raise VIError('VI_RELATIONSHIP_IDENTITY: missing relationship IDs are unsupported')
        if edge_keys and len(set(edge_keys))!=len(edge_keys):raise VIError('VI_RELATIONSHIP_IDENTITY: distinct supplied relationship ids required')
        # Structural endpoints only; supplied weights/estimates are not assessed.
        if any(v not in node_ids for c in (source,target) for v in src[c]):raise VIError('VI_RELATIONSHIP: endpoint missing from supplied nodes')
        links=[]
        for i,(a,b) in enumerate(zip(src[source],src[target])):
            shown=src[value][i] if value else None
            tip=f'{a} -> {b}' if shown is None else f'{a} -> {b}: {shown}'
            link=dict(source=str(a),target=str(b),lineStyle=dict(curveness=.25 if a==b else .12))
            if shown is not None:link['value']=shown
            if edge_keys:link.update(id=edge_keys[i],viKey=edge_keys[i],viLabel=str(edges[edge_role][i]))
            links.append(link)
    chosen=_graph_placement(marks,links,d,x,y,layout,'force',layered=True)
    n_nodes=len(marks)
    if n_nodes<=8:force=dict(repulsion=480,edgeLength=150,gravity=0.06,friction=0.7)
    elif n_nodes<=24:force=dict(repulsion=320,edgeLength=120,gravity=0.1,friction=0.65)
    else:force=dict(repulsion=180,edgeLength=72,gravity=0.18,friction=0.6)
    series=dict(type='graph',id='vi:process',viGraphRelations=True,layout=chosen,roam=True,draggable=True,
                selectedMode='multiple',data=marks,links=links,edgeSymbol=['none','arrow'],edgeSymbolSize=12,
                label=dict(show=True,position='right',distance=8,fontWeight=600,fontSize=12,width=96,overflow='break'),
                labelLayout=dict(hideOverlap=True),force=force,
                emphasis=dict(focus='adjacency',scale=True),
                blur=dict(itemStyle=dict(opacity=0.28),lineStyle=dict(opacity=0.1)),
                lineStyle=dict(opacity=0.62),left=24,right=128,top=78,bottom=28)
    if value and len(links)<=12:
        series['edgeLabel']=dict(show=True,formatter='{c}',fontSize=11,fontWeight=600)
    longest=max((len(str(mark['name'])) for mark in marks), default=0)
    if series['layout']=='none':
        _place_graph_labels(marks, settings)
    if series['layout']=='circular' and longest<=16:
        series['circular']=dict(rotateLabel=True)
        series.update(left=64, right=64, top=104, bottom=104)
    elif series['layout']=='none' and longest>16:
        series['label']['width']=168
        series['label']['overflow']='break'
        series.update(left=36, right=36, top=128, bottom=72)
    option=dict(tooltip=dict(trigger='item',confine=True,formatter=library_js("function(p){return VIGraphRelations.tooltip(p);}")),aria=dict(enabled=True,decal=dict(show=False)),series=[series])
    if 'media' not in (settings.get('native') or {}):
        option['media']=[dict(query=dict(maxWidth=420),option=dict(
            title=dict(textStyle=dict(width=220,overflow='break'),subtextStyle=dict(width=220,overflow='break')),
            series=[dict(left=36,right=36,top=118,bottom=96,label=dict(fontSize=11,width=88),edgeLabel=dict(show=False))]))]
    args=dict(nodes={'data_ref':'nodes'},id=id,label=label,source=source,target=target,x=x,y=y,value=value,layout=layout,selection_group=selection_group,relationship_id=relationship_id)
    if relationships is not None:args['relationships']={'data_ref':'relationships'}
    c=_chart(option,'Scene',datasets,args=args,title=title,**settings);
    if selection_group:c._controls['group']=selection_group
    return c


def Network(nodes: Any,relationships: Any=None,**settings) -> Chart:
    chart=_graph_scene(nodes,relationships,**settings)
    chart._recipe=dict(chart._recipe,family='Network')
    return chart


def _state_size(n_nodes: int) -> list[int]:
    """Display size of a state chip. It is not a supplied weight."""
    if n_nodes<=6:return [36,22]
    if n_nodes<=12:return [30,18]
    return [22,14]


def Transitions(states: Any,transitions: Any,*,id: str='id',label: str='label',source: str='source',target: str='target',value: str | None=None,x: str | None=None,y: str | None=None,layout: str | None=None,title=None,selection_group: str | None=None,display='single',focus=None,holding=None,populations=None,columns=2,relationship_id: str | None=None,**settings) -> Chart:
    """Directed state changes. Self-loops stay. Weights stay the supplied column."""
    from ._data import columns as require_columns
    from .group_display import refuse_partition
    refuse_partition(settings.get('group'), None, 'Transitions')
    if display not in ('single','board','grid','tabs','sections'):
        raise VIError('VI_DISPLAY: use single, grid, tabs or sections')
    if display!='single':
        if x is not None or y is not None or layout is not None or selection_group is not None or relationship_id is not None:
            raise VIError('VI_TRANSITION: graph-only coordinates/layout/selection_group require display=single')
        from .remaining import TransitionBoard
        from .experience import Composition
        board=TransitionBoard(states,transitions,id=id,label=label,source=source,target=target,value=value or 'value',focus=focus,holding=holding,populations=populations,columns=columns,title=title,**settings)
        return board if display in ('board','grid') else Composition(list(board.charts),kind=display,titles=board.titles,columns=columns,height=board.height)
    if holding is not None or populations is not None:
        raise VIError('VI_TRANSITION: supplied holding/population views require a board display')
    d=frame(states);require_columns(d,[id]);key=identity(d,[id]);s,_=transport(d,[id]+([label] if label in d.columns else [])+([x,y] if x and y else []))
    supplied_ids=s[id]
    if any(v is None for v in supplied_ids) or len(set(supplied_ids))!=len(supplied_ids):raise VIError('VI_IDENTITY: process nodes require distinct non-null supplied IDs')
    node_ids=set(supplied_ids)
    if focus is not None and focus not in node_ids:raise VIError('VI_TRANSITION: focus must identify a supplied state')
    chip=_state_size(len(supplied_ids))
    marks=[]
    for i,n in enumerate(s[id]):
        m=dict(id=str(n),name=s.get(label,s[id])[i],viKey=key[i],symbol='roundRect',symbolSize=chip,selected=focus==n)
        if x and y:m.update(x=s[x][i],y=s[y][i])
        marks.append(m)
    edges=frame(transitions);require_columns(edges,[source,target]);src,_=transport(edges,[source,target]+([value] if value else []))
    edge_role=relationship_id or ('id' if 'id' in edges.columns else None)
    edge_keys=identity(edges,[edge_role],kind='relationship') if edge_role else None
    if edge_role and edges[edge_role].null_count():raise VIError('VI_RELATIONSHIP_IDENTITY: missing relationship IDs are unsupported')
    if edge_keys and len(set(edge_keys))!=len(edge_keys):raise VIError('VI_RELATIONSHIP_IDENTITY: distinct supplied relationship ids required')
    if any(v not in node_ids for c in (source,target) for v in src[c]):raise VIError('VI_RELATIONSHIP: endpoint missing from supplied nodes')
    links=[]
    for i,(a,b) in enumerate(zip(src[source],src[target])):
        shown=src[value][i] if value else None
        link=dict(source=str(a),target=str(b),lineStyle=dict(curveness=0.85 if a==b else 0.18))
        if shown is not None:link['value']=shown
        if edge_keys:link.update(id=edge_keys[i],viKey=edge_keys[i],viLabel=str(edges[edge_role][i]))
        links.append(link)
    n_nodes=len(marks)
    chosen=_graph_placement(marks,links,d,x,y,layout,'circular')
    if n_nodes<=8:force=dict(repulsion=480,edgeLength=150,gravity=0.06,friction=0.7)
    elif n_nodes<=24:force=dict(repulsion=320,edgeLength=120,gravity=0.1,friction=0.65)
    else:force=dict(repulsion=180,edgeLength=72,gravity=0.18,friction=0.6)
    series=dict(type='graph',id='vi:transitions',viGraphRelations=True,layout=chosen,roam=True,draggable=True,selectedMode='single',
                symbol='roundRect',symbolSize=chip,data=marks,links=links,edgeSymbol=['none','arrow'],edgeSymbolSize=11,
                label=dict(show=True,position='right',distance=8,fontWeight=600,fontSize=12,width=96,overflow='break'),
                labelLayout=dict(hideOverlap=False),force=force,
                emphasis=dict(focus='adjacency',scale=True),
                blur=dict(itemStyle=dict(opacity=0.28),lineStyle=dict(opacity=0.1)),
                lineStyle=dict(width=1.6,opacity=0.72),left=28,right=128,top=88,bottom=36)
    if value and len(links)<=12:
        series['edgeLabel']=dict(show=True,formatter='{c}',fontSize=11,fontWeight=600)
    longest=max((len(str(mark['name'])) for mark in marks), default=0)
    if chosen=='circular' and longest<=16:
        series['circular']=dict(rotateLabel=False)
        series.update(left=72,right=72,top=104,bottom=88)
    elif chosen=='none' and longest>16:
        _place_graph_labels(marks, settings)
        series['label']['width']=168
        series['label']['overflow']='break'
        series.update(left=36,right=36,top=128,bottom=72)
    option=dict(tooltip=dict(trigger='item',confine=True,formatter=library_js("function(p){return VIGraphRelations.tooltip(p);}")),aria=dict(enabled=True,decal=dict(show=False)),series=[series])
    if 'media' not in (settings.get('native') or {}):
        option['media']=[dict(query=dict(maxWidth=420),option=dict(
            title=dict(textStyle=dict(width=220,overflow='break'),subtextStyle=dict(width=220,overflow='break')),
            series=[dict(left=28,right=28,top=112,bottom=72,label=dict(fontSize=11,width=84),edgeLabel=dict(show=False))]))]
    args=dict(states={'data_ref':'states'},transitions={'data_ref':'transitions'},id=id,label=label,source=source,target=target,value=value,x=x,y=y,layout=layout,selection_group=selection_group,focus=focus,relationship_id=relationship_id)
    if title is not None:args['title']=title
    c=_chart(option,'Transitions',{'states':d,'transitions':edges},args=args,title=title,**settings)
    if selection_group:c._controls['group']=selection_group
    return c


def _contrast_edge_labels(option: dict, ink: str) -> dict:
    """Color a supplied edge value with the theme ink. The number stays the supplied weight."""
    painted=[]
    for series in option.get('series') or []:
        label=series.get('edgeLabel') if isinstance(series, dict) else None
        if not isinstance(label, dict) or not label.get('show') or label.get('color'):
            painted.append(series);continue
        painted.append(dict(series, edgeLabel=dict(label, color=ink)))
    return dict(option, series=painted)


def _paint_sankey(option: dict, colors) -> dict:
    """Color nodes from the theme palette. Link values stay the supplied weights."""
    solids=[c for c in list(colors or []) if isinstance(c, str) and c.startswith('#')]
    if not solids:return option
    paper=option.get('backgroundColor') if isinstance(option.get('backgroundColor'), str) else '#ffffff'
    painted=[]
    for series in option.get('series') or []:
        if not isinstance(series, dict) or series.get('type')!='sankey' or (series.get('itemStyle') or {}).get('color'):
            painted.append(series);continue
        nodes=[]
        for i, node in enumerate(series.get('data') or []):
            if not isinstance(node, dict) or (node.get('itemStyle') or {}).get('color'):
                nodes.append(node);continue
            style=dict(node.get('itemStyle') or {})
            style['color']=solids[i%len(solids)]
            if 'borderColor' not in style:style['borderColor']=paper
            if 'borderWidth' not in style:style['borderWidth']=1
            nodes.append(dict(node, itemStyle=style))
        painted.append(dict(series, data=nodes))
    return dict(option, series=painted)


def Sankey(dt: Any=None,source: str | None=None,target: str | None=None,value: str | None=None,*,data=None,title=None,**settings) -> Chart:
    """Supplied source, target, and value. ``Sankey(data, source, target, value)`` names the table either way."""
    dt=_pick(dt, data, 'data')
    source=_pick(source, None, 'source');target=_pick(target, None, 'target');value=_pick(value, None, 'value')
    d=frame(dt);s,_=transport(d,[source,target,value]);names=list(dict.fromkeys(s[source]+s[target]))
    links=[dict(source=a,target=b,value=v,tooltip=dict(formatter=f'{a} -> {b}: {v}')) for a,b,v in zip(s[source],s[target],s[value])]
    gap=18 if len(names)<=6 else 12 if len(names)<=16 else 8
    native=settings.get('native') or {}
    series=dict(id='vi:sankey',type='sankey',data=[dict(name=n) for n in names],links=links,
                orient='horizontal',nodeAlign='left',nodeWidth=18,nodeGap=gap,draggable=True,selectedMode='single',
                left=12,right=148,top=84,bottom=24,
                lineStyle=dict(color='source',curveness=0.42,opacity=0.38),
                label=dict(show=True,fontWeight=600,fontSize=12,width=120,overflow='break',distance=8),
                emphasis=dict(focus='adjacency'),
                blur=dict(itemStyle=dict(opacity=0.3),lineStyle=dict(opacity=0.08)))
    option=dict(series=[series],tooltip=dict(trigger='item',confine=True,formatter=_RELATION_TIP),aria=dict(enabled=True,decal=dict(show=False)))
    if 'media' not in native:
        option['media']=[dict(query=dict(maxWidth=420),option=dict(
            title=dict(textStyle=dict(width=210,overflow='break'),subtextStyle=dict(width=210,overflow='break')),
            series=[dict(left=8,right=78,top=124,nodeGap=8,label=dict(fontSize=11,width=72))]))]
    return _chart(option,'vi_sankey',{'data':d},dict(source=source,target=target,value=value),title=title,**settings)


def _paint_box(chart: Chart) -> None:
    user=_native_series(chart._recipe.get('native') if chart._recipe else None)
    series=chart._option['series'][0]
    if _native_at(user, 0, 'itemStyle', 'color') is not None:return
    color=_theme_colors(chart)[0]
    style=series.setdefault('itemStyle', {})
    style['color']=_rgba(color, 0.48)
    if _native_at(user, 0, 'itemStyle', 'borderColor') is None:style['borderColor']=color
    if _native_at(user, 0, 'itemStyle', 'borderWidth') is None:style['borderWidth']=1.5


def Boxes(dt: Any=None,LabelVar: str | None=None,Lower: str | None=None,Q1: str | None=None,Median: str | None=None,Q3: str | None=None,Upper: str | None=None,*,data=None,label: str | None=None,lower: str | None=None,q1: str | None=None,median: str | None=None,q3: str | None=None,upper: str | None=None,title=None,id: str | list[str] | None=None,outliers: Any=None,outlier_id: str | list[str] | None=None,outlier_value: str="value",group: str | None=None,display: Any=None,**settings) -> Chart:
    """Plot five supplied summaries. No quantiles or outliers are estimated.

    ``Boxes(data, label, lower, q1, median, q3, upper)`` is the same chart as the long names.
    """
    dt=_pick(dt, data, 'data')
    LabelVar=_pick(LabelVar, label, 'label')
    Lower=_pick(Lower, lower, 'lower')
    Q1=_pick(Q1, q1, 'q1')
    Median=_pick(Median, median, 'median')
    Q3=_pick(Q3, q3, 'q3')
    Upper=_pick(Upper, upper, 'upper')
    if outliers is not None and group is not None:raise VIError('VI_DISPLAY: supply each box chart with its matched outlier table, then compose with Display')
    from .group_display import compose_groups
    child=dict(settings)
    child.update(LabelVar=LabelVar, Lower=Lower, Q1=Q1, Median=Median, Q3=Q3, Upper=Upper, title=title,id=id,outliers=outliers,outlier_id=outlier_id,outlier_value=outlier_value)
    presented=compose_groups(lambda part, **kw: Boxes(data=part, **kw), dt, group, display, child, series=False, family='Boxes', bare_title='Supplied box summaries')
    if presented is not None:
        return presented
    from .scientific import _coordinates
    d,_=_coordinates(dt,[Lower,Q1,Median,Q3,Upper]);s,_=transport(d,[LabelVar,Lower,Q1,Median,Q3,Upper])
    option=dict(grid=dict(top=126,bottom=64,left=56,right=28,containLabel=True),legend=dict(show=False),tooltip=dict(trigger='item',confine=True),xAxis=dict(type='category',data=s[LabelVar],axisLabel=dict(interval=0) if len(s[LabelVar])<=8 else {}),yAxis=dict(type='value'),
                series=[dict(id='vi:boxes',name='Supplied summary',type='boxplot',boxWidth=[8,42],itemStyle=dict(borderWidth=1.5),emphasis=dict(focus='self'),
                             data=[list(v) for v in zip(*(s[n] for n in [Lower,Q1,Median,Q3,Upper]))])])
    datasets={'data':d};args={};outlier_index=None
    if outliers is not None:
        keys=[LabelVar] if id is None else [id] if isinstance(id,str) else list(id)
        other_keys=keys if outlier_id is None else [outlier_id] if isinstance(outlier_id,str) else list(outlier_id)
        o=frame(outliers);columns(d,keys);columns(o,other_keys+[outlier_value])
        if not keys or len(keys)!=len(other_keys):raise VIError('VI_BOX_KEY_MAPPING: one corresponding outlier key per box key required')
        if d.select(keys).is_duplicated().any():raise VIError('VI_DUPLICATE_BOX_KEY: each key identifies exactly one supplied box')
        if not o[outlier_value].dtype.is_numeric():raise VIError('VI_GEOMETRY_TYPE: numeric outlier coordinates required')
        index='__vi_box_row'
        while index in d.columns or index in o.columns:index+='_'
        try:matched=o.join(d.select(keys).with_row_index(index),left_on=other_keys,right_on=keys,how='left',validate='m:1',maintain_order='left',nulls_equal=True)
        except Exception as e:raise VIError('VI_BOX_KEY_TYPE: compatible atomic join keys required') from e
        if matched[index].null_count():raise VIError('VI_UNMATCHED_OUTLIER_KEY: every point must identify a supplied box')
        outlier_index=matched[index].to_list();values=transport(o,[outlier_value])[0][outlier_value]
        option['series'].append(dict(id='vi:outliers',type='scatter',name='Supplied outliers',data=[[i,v] for i,v in zip(outlier_index,values)]))
        datasets['outliers']=o;args=dict(id=keys,outliers={'data_ref':'outliers'},outlier_id=other_keys,outlier_value=outlier_value)
    chart=_chart(option,'Boxes',datasets,dict(LabelVar=LabelVar,Lower=Lower,Q1=Q1,Median=Median,Q3=Q3,Upper=Upper),args=args,title=title,**settings)
    if outlier_index is not None:chart._metadata['geometry']=dict(type='boxplot',category_order='input',outliers=dict(category_index=outlier_index,value=outlier_value,keys=other_keys))
    _paint_box(chart)
    return chart


def _finite(values) -> list:
    import math
    return [v for v in values if isinstance(v,(int,float)) and not isinstance(v,bool) and math.isfinite(v)]


def _axis_bounded(native: dict, name: str) -> bool:
    node=(native or {}).get(name)
    if isinstance(node, list):node=node[0] if node else None
    return isinstance(node, dict) and ('min' in node or 'max' in node)


def _bound_from_ticks(ticks: int, unit_exp: int) -> float:
    ticks=int(ticks)
    if unit_exp>=0:return float(ticks*10**unit_exp)
    places=-unit_exp
    sign='-' if ticks<0 else ''
    body=abs(ticks)
    scale=10**places
    if body>=scale:
        whole,frac=divmod(body, scale)
        text=f'{sign}{whole}.{frac:0{places}d}'
    else:
        text=f'{sign}0.{body:0{places}d}'
    return float(text)


def _short_outward(value: float, *, lower: bool) -> float:
    """Snap display padding outward onto a two-figure decimal.

    The result only keeps the residual origin in view. It is not an interval.
    """
    import math
    if not math.isfinite(value) or value==0:return 0.0
    unit_exp=math.floor(math.log10(abs(value)))-1
    scaled=value/(10**unit_exp)
    ticks=math.floor(scaled+1e-8) if lower else math.ceil(scaled-1e-8)
    snapped=_bound_from_ticks(ticks, unit_exp)
    if lower and snapped>value:
        ticks-=1
    elif not lower and snapped<value:
        ticks+=1
    else:
        return snapped
    return _bound_from_ticks(ticks, unit_exp)


def _include_origin(axis: dict, values: list) -> None:
    if not values or not isinstance(axis, dict) or 'min' in axis or 'max' in axis:return
    lo=min(min(values), 0);hi=max(max(values), 0);span=hi-lo or 1
    axis['min']=_short_outward(lo-span*0.06, lower=True)
    axis['max']=_short_outward(hi+span*0.06, lower=False)


def _column_name(value, label: str) -> str:
    if isinstance(value, (list, tuple)):
        if len(value) != 1 or not isinstance(value[0], str) or not value[0]:
            raise VIError(f'VI_DIAGNOSTIC: {label} requires one supplied column')
        return value[0]
    if not isinstance(value, str) or not value:
        raise VIError(f'VI_DIAGNOSTIC: {label} requires one supplied column')
    return value


def Diagnostics(dt: Any=None,XVar: str | None=None,YVar: str | None=None,*,data=None,x: str | None=None,y: str | None=None,kind: str='residuals',title=None,**settings) -> Chart:
    """Show supplied residual, calibration or ROC coordinates without fitting.

    Residuals stay points. A dashed line at 0 is the residual origin, not a fit.
    Calibration and ROC are lines. The unit square is used only when every finite
    supplied coordinate is already inside it. No area is drawn under a ROC.
    """
    from .charts import Points
    dt,XVar,YVar=_mapping_aliases(dt,XVar,YVar,data,x,y)
    if kind not in ('residuals','calibration','roc'):raise VIError('VI_DIAGNOSTIC: residuals, calibration or roc supplied coordinates required')
    XVar,YVar=_column_name(XVar,'XVar'),_column_name(YVar,'YVar')
    native=settings.get('native') or {}
    if kind=='residuals':
        c=Points(dt,XVar,YVar,title=title,**settings)
        if _native_at(_native_series(native), 0, 'markLine') is None:
            c._option['series'][0]['markLine']=dict(silent=True,symbol='none',label=dict(show=False),lineStyle=dict(type='dashed',width=1.25),data=[dict(yAxis=0)])
        if not _axis_bounded(native, 'yAxis'):
            _include_origin(c._option.get('yAxis'), _finite(c.data()[YVar].to_list()))
    else:
        extra={}
        if 'line_width' not in settings:extra['line_width']=2.25
        c=Lines(dt,XVar,YVar,title=title,**extra,**settings)
        table=c.data()
        finite=_finite(table[XVar].to_list())+_finite(table[YVar].to_list())
        if finite and all(0<=v<=1 for v in finite):
            for name in ('xAxis','yAxis'):
                axis=c._option.get(name)
                if not _axis_bounded(native, name) and isinstance(axis, dict) and 'min' not in axis and 'max' not in axis:
                    axis['min']=0;axis['max']=1
    c._recipe['family']='Diagnostics'
    c._recipe['mapping']={'XVar':XVar,'YVar':YVar}
    c._recipe['args']['kind']=kind
    return c


def TransitionGraph(states,transitions,**settings):
    """One directed chart; self-loops and supplied weights remain intact."""
    if settings.pop('display','single')!='single':raise VIError('VI_DISPLAY: TransitionGraph is a single chart')
    return Transitions(states,transitions,display='single',**settings)
