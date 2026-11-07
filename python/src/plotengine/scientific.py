"""Supplied ternary fractions, planar endpoints and exact grid sections.

Projection and drawing connections are display geometry. No normalization,
interpolation, density estimation, aggregation or scientific calculation occurs.
"""
from __future__ import annotations
import math
import sys
from typing import Any
import polars as pl
from ._data import VIError, frame, columns, transport
from .charts import _pick
from .advanced import _chart
from .core import library_js
from .group_display import compose_groups
from .experience import Display


def _coordinates(data, names):
    d=frame(data)
    if any(not isinstance(n,str) or not n for n in names):raise VIError('VI_GEOMETRY_MAPPING: select one column per coordinate')
    columns(d,names)
    for n in names:
        if not d[n].dtype.is_numeric():raise VIError('VI_GEOMETRY_TYPE: numeric coordinates required')
    source,_=transport(d,names)
    for n in names:
        if any(v is None or not math.isfinite(v) for v in source[n]):raise VIError('VI_MISSING_GEOMETRY: supply complete finite coordinates')
    return d,source


def _partition(build,data,group,display,args,family):
    return compose_groups(build,data,group,display,args,series=False,family=family)


def Ternary(dt: Any=None,a: str=None,b: str=None,c: str=None,*,data=None,id=None,labels=None,
            title='Supplied compositions',point_size=11,grid=True,color=None,metadata=None,group=None,display=None,**settings):
    """Draw caller-supplied fractional barycentric components without changing them.

    The caller supplies a+b+c=1. This constructor does not check sums, normalize,
    clamp or estimate components. Original components accompany projected points.
    """
    dt=_pick(dt,data,'data')
    if labels is not None and not isinstance(labels,(list,tuple)):raise VIError('VI_TERNARY_LABELS: three component labels required')
    if type(grid) is not bool:raise VIError('VI_GEOMETRY_STYLE: grid requires True or False')
    labels=list(labels) if labels is not None else [a,b,c]
    args=dict(a=a,b=b,c=c,id=id,labels=labels,title=title,point_size=point_size,grid=grid,color=color,metadata=metadata,**settings)
    grouped=_partition(lambda part,**kw:Ternary(data=part,**kw),dt,group,display,args,'Ternary')
    if grouped is not None:return grouped
    if len(labels)!=3 or any(not isinstance(x,str) for x in labels):raise VIError('VI_TERNARY_LABELS: three component labels required')
    if type(point_size) not in (int,float) or not math.isfinite(point_size) or point_size<=0:raise VIError('VI_GEOMETRY_STYLE: positive point size required')
    d,s=_coordinates(dt,[a,b,c]);h=math.sqrt(3)/2
    names=transport(d,[id],text={id})[0][id] if id is not None else None
    values=[[bv+cv/2,h*cv,av,bv,cv] for av,bv,cv in zip(s[a],s[b],s[c])]
    items=values if names is None else [dict(name=str(n),value=v) for n,v in zip(names,values)]
    guides=[]
    if grid:
        for t in [.25,.5,.75]:guides.extend([dict(coords=[[.5*(1-t),h*(1-t)],[1-t,0]]),dict(coords=[[t,0],[t+.5*(1-t),h*(1-t)]]),dict(coords=[[.5*t,h*t],[1-.5*t,h*t]])])
    points=dict(id='supplied-compositions',name='Supplied fractions',type='scatter',dimensions=['display_x','display_y',dict(name='component_a',displayName=labels[0]),dict(name='component_b',displayName=labels[1]),dict(name='component_c',displayName=labels[2])],encode=dict(x=0,y=1,tooltip=[2,3,4]),symbolSize=point_size,data=items)
    if color is not None:points['itemStyle']=dict(color=color)
    series=[dict(id='ternary-boundary',type='lines',coordinateSystem='cartesian2d',polyline=True,silent=True,data=[dict(coords=[[0,0],[1,0],[.5,h],[0,0]])]),dict(id='ternary-grid',type='lines',coordinateSystem='cartesian2d',silent=True,data=guides,lineStyle=dict(curveness=0)),dict(id='ternary-corners',type='scatter',silent=True,symbolSize=1,itemStyle=dict(color='transparent'),data=[dict(value=p,label=dict(show=True,formatter=label,position=position)) for p,label,position in zip([[0,0],[1,0],[.5,h]],labels,['left','right','top'])]),points]
    ratio=1.24/(h+.18)
    def box(width):return dict(left='center',right='auto',top=72,bottom='auto',width=width,height=round(width/ratio),containLabel=False,outerBoundsMode='none')
    settings.setdefault('height',720)
    option=dict(animation=False,grid=box(520),media=[dict(query=dict(maxWidth=w),option=dict(grid=box(side))) for w,side in [(1100,480),(700,420),(420,300)]],xAxis=dict(type='value',min=-.12,max=1.12,show=False),yAxis=dict(type='value',min=-.08,max=h+.1,show=False),tooltip=dict(trigger='item'),series=series)
    mapping=dict(a=a,b=b,c=c)
    if id is not None:mapping['id']=id
    chart=_chart(option,'Ternary',{'data':d},mapping,args=dict(labels=labels,point_size=point_size,grid=grid,color=color,metadata=metadata),title=title,**settings)
    chart._metadata.update(metadata or {});chart._metadata['geometry']=dict(type='supplied_ternary',mapping=mapping,labels=labels,input_rows=list(range(1,d.height+1)),identities=d[id].to_list() if id else None,projection='x=b+c/2; y=sqrt(3)*c/2',contract='Caller supplies fractional barycentric coordinates with a+b+c=1; no sum check, normalization, clamping or estimation is performed.')
    return chart


def Vectors(dt: Any=None,x: str=None,y: str=None,xend: str=None,yend: str=None,*,data=None,id=None,title='Supplied vectors',group=None,display=None,metadata=None,aspect='equal',**settings):
    """Draw exact supplied Cartesian origins and endpoints; never integrate a field."""
    if aspect not in ('equal','auto'):raise ValueError('Vectors.aspect requires equal or auto')
    dt=_pick(dt,data,'data');args=dict(x=x,y=y,xend=xend,yend=yend,id=id,title=title,metadata=metadata,aspect=aspect,**settings)
    grouped=_partition(lambda part,**kw:Vectors(data=part,**kw),dt,group,display,args,'Vectors')
    if grouped is not None:return grouped
    d,s=_coordinates(dt,[x,y,xend,yend]);names=transport(d,[id],text={id})[0][id] if id else list(range(1,d.height+1))
    items=[dict(id='vector-'+str(i+1),name=str(names[i]),coords=[[s[x][i],s[y][i]],[s[xend][i],s[yend][i]]]) for i in range(d.height)]
    xs=s[x]+s[xend];ys=s[y]+s[yend]
    tooltip=library_js("function(p){var d=p.data;var n=String(d.name).replace(/[&<>\"]/g,function(c){return {'&':'&amp;','<':'&lt;','>':'&gt;','\"':'&quot;'}[c];});return n+'<br>Start: ('+d.coords[0].join(', ')+')<br>End: ('+d.coords[1].join(', ')+')';}")
    tick=library_js("function(v){if(v===null||v===undefined||!isFinite(v))return '';if(Object.is(v,-0))return '-0';if(v===0)return '0';var digits=Math.abs(v)>=1000||Math.abs(v)<0.01?4:6;var text=Number(v.toPrecision(digits));return Object.is(text,-0)?'-0':String(text);}")
    option=dict(animation=False,viEqualUnit=aspect=='equal',grid=dict(left=28,right=28,top=96,bottom=52,containLabel=True),xAxis=dict(type='value',name=x,axisLabel=dict(formatter=tick),min=min(xs) if xs else 0,max=max(xs) if xs else 1,scale=True),yAxis=dict(type='value',name=y,axisLabel=dict(formatter=tick),min=min(ys) if ys else 0,max=max(ys) if ys else 1,scale=True),tooltip=dict(trigger='item'),series=[dict(id='supplied-vectors',name='Supplied vectors',type='lines',coordinateSystem='cartesian2d',polyline=False,large=False,symbol=['none','arrow'],symbolSize=8,lineStyle=dict(curveness=0),data=items,tooltip=dict(formatter=tooltip))])
    mapping=dict(x=x,y=y,xend=xend,yend=yend)
    if id is not None:mapping['id']=id
    chart=_chart(option,'Vectors',{'data':d},mapping,args=dict(metadata=metadata,aspect=aspect),title=title,**settings)
    chart._metadata.update(metadata or {});chart._metadata['geometry']=dict(type='supplied_vector_endpoints',mapping=mapping,input_rows=list(range(1,d.height+1)),identities=d[id].to_list() if id else None,interpolation='visual segment only; no analytical intermediate states')
    return chart


def _axis(values,field):
    values=list(values)
    if not values or len(set(values))!=len(values) or any(type(v) not in (int,float) or not math.isfinite(v) for v in values):raise VIError('VI_SURFACE_AXIS: unique finite numeric grid centers required for '+field)
    if len(values)>1:
        steps=[b-a for a,b in zip(values,values[1:])];tol=32*sys.float_info.epsilon*max(abs(v) for v in steps)
        if any(not math.isfinite(v) or v==0 or (v>0)!=(steps[0]>0) or abs(v-steps[0])>tol for v in steps):raise VIError('VI_SURFACE_SPACING: equally spaced ordered centers required')
    return values


def _surface_view(dt: Any=None,x=None,y=None,z=None,*,data=None,part='surface',x_values=None,y_values=None,at_x=None,at_y=None,domain=None,metadata=None,**settings):
    dt=_pick(dt,data,'data');d,s=_coordinates(dt,[x,y]);columns(d,[z])
    if len({x,y,z})!=3 or not d[z].dtype.is_numeric():raise VIError('VI_SURFACE_MAPPING: three distinct numeric coordinate/value columns required')
    vals=transport(d,[z])[0][z]
    if any(v is not None and math.isinf(v) for v in vals):raise VIError('VI_SURFACE_VALUE: infinite cell values are not representable')
    vals=[None if v is None or math.isnan(v) else v for v in vals]
    xs=_axis(x_values if x_values is not None else list(dict.fromkeys(s[x])),'x_values');ys=_axis(y_values if y_values is not None else list(dict.fromkeys(s[y])),'y_values')
    at_x=xs[0] if at_x is None else at_x;at_y=ys[0] if at_y is None else at_y
    if at_x not in xs or at_y not in ys:raise VIError('VI_SURFACE_FOCUS: select a supplied grid center')
    keys=list(zip(s[x],s[y]));lookup={key:i for i,key in enumerate(keys)}
    if len(lookup)!=len(keys):raise VIError('VI_SURFACE_CELL: duplicate cell; no aggregation inferred')
    if any(xv not in xs or yv not in ys for xv,yv in keys):raise VIError('VI_SURFACE_COORDINATE: all cells must map to supplied grid centers')
    if domain is None:
        finite=[v for v in vals if v is not None];domain=[min(finite),max(finite)] if finite else [0,1]
    if not isinstance(domain,(list,tuple)) or len(domain)!=2 or any(type(v) not in (int,float) or not math.isfinite(v) for v in domain) or domain[0]>domain[1]:raise VIError('VI_SURFACE_DOMAIN: ordered finite display bounds required')
    if part=='surface':
        rows=list(range(d.height));cells=[dict(id='cell-'+str(i+1),name=f'{x}={xv}, {y}={yv}',value=[xs.index(xv),ys.index(yv),vals[i]],itemStyle=dict(borderWidth=2 if xv==at_x or yv==at_y else 0)) for i,(xv,yv) in enumerate(keys)]
        option=dict(animation=False,title=dict(subtext='Supplied cells. The outline marks the sections below.'),grid=dict(left=80,right=35,top=85,bottom=105),tooltip=dict(trigger='item'),xAxis=dict(type='category',data=[str(v) for v in xs],name=x),yAxis=dict(type='category',data=[str(v) for v in ys],name=y),visualMap=dict(min=domain[0],max=domain[1],dimension=2,orient='horizontal',left='center',bottom=0),series=[dict(id='supplied-surface',type='heatmap',data=cells)])
    elif part in ('x_section','y_section'):
        horizontal=part=='x_section';axis=xs if horizontal else ys;rows=[lookup.get((v,at_y) if horizontal else (at_x,v)) for v in axis];label=x if horizontal else y
        option=dict(animation=False,title=dict(text=f'{y} = {at_y}' if horizontal else f'{x} = {at_x}',subtext='Supplied values along '+label),grid=dict(left=80,right=35,top=85,bottom=65,containLabel=True),tooltip=dict(trigger='axis'),xAxis=dict(type='value',name=label,min=min(axis),max=max(axis),inverse=len(axis)>1 and axis[0]>axis[-1]),yAxis=dict(type='value',name=z,min=domain[0],max=domain[1]),series=[dict(id='supplied-section',type='line',data=[[v,vals[i] if i is not None else None] for v,i in zip(axis,rows)],connectNulls=False,smooth=False)])
    else:raise VIError('VI_SURFACE_VIEW: unknown part')
    chart=_chart(option,'surface_view',{'data':d},dict(x=x,y=y,z=z),args=dict(part=part,x_values=x_values,y_values=y_values,at_x=at_x,at_y=at_y,domain=domain,metadata=metadata),**settings)
    chart._metadata.update(metadata or {});chart._metadata['surface']=dict(view=part,x=x,y=y,value=z,x_values=xs,y_values=ys,at_x=at_x,at_y=at_y,input_rows=[i+1 if i is not None else None for i in rows],meaning='supplied grid values and cross-sections; no interpolation, normalization or marginalization',absence='null input-row reference denotes an absent cell, not zero')
    if part!='surface':chart._metadata['surface']['supplied_missing']=[i is not None and vals[i] is None for i in rows]
    return chart


def SurfaceViews(dt: Any=None,x=None,y=None,z=None,*,data=None,x_values=None,y_values=None,at_x=None,at_y=None,domain=None,columns=2,group=None,display=None,**settings):
    """Compose a supplied regular grid and exact cuts; absent cells remain gaps."""
    dt=_pick(dt,data,'data');args=dict(x=x,y=y,z=z,x_values=x_values,y_values=y_values,at_x=at_x,at_y=at_y,domain=domain,columns=columns,**settings)
    grouped=_partition(lambda part,**kw:SurfaceViews(data=part,**kw),dt,group,display,args,'SurfaceViews')
    if grouped is not None:return grouped
    charts={part:_surface_view(dt,x,y,z,part=part,x_values=x_values,y_values=y_values,at_x=at_x,at_y=at_y,domain=domain,**settings) for part in ('surface','x_section','y_section')}
    if columns==2:return Display(**charts,columns=2,layout=['surface surface','x_section y_section'])
    return Display(**charts,columns=columns)
