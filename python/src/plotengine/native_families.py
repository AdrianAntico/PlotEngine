"""Native supplied-value families. No aggregation or inferred analytical values."""
from __future__ import annotations
import math
from datetime import date as Date, datetime
from ._data import frame, columns, transport, VIError
from .charts import _pick
from .advanced import _chart
from .scientific import _coordinates, _partition


def Radar(dt=None,variables=None,bounds=None,label=None,*,data=None,title=None,group=None,display=None,**settings):
    """One supplied row per profile; each variable requires explicit (min,max)."""
    dt=_pick(dt,data,'data')
    grouped=_partition(lambda part,**kw:Radar(data=part,**kw),dt,group,display,dict(variables=variables,bounds=bounds,label=label,title=title,**settings),'Radar')
    if grouped is not None:return grouped
    if not isinstance(variables,(list,tuple)) or len(variables)<3 or len(set(variables))!=len(variables):raise VIError('VI_RADAR: supply at least three distinct variables')
    d,s=_coordinates(dt,variables)
    if not isinstance(bounds,dict) or set(bounds)!=set(variables):raise VIError('VI_RADAR_BOUNDS: explicit bounds required for each variable')
    indicators=[]
    for n in variables:
        b=bounds[n]
        if not isinstance(b,(list,tuple)) or len(b)!=2 or any(type(v) not in (int,float) or not math.isfinite(v) for v in b) or b[0]>=b[1]:raise VIError('VI_RADAR_BOUNDS: increasing finite bounds required')
        if any(v<b[0] or v>b[1] for v in s[n]):raise VIError('VI_RADAR_BOUNDS: bounds must contain values; values are not clipped')
        indicators.append(dict(name=n,min=b[0],max=b[1]))
    names=transport(d,[label],text={label})[0][label] if label else [f'Row {i+1}' for i in range(d.height)]
    items=[dict(id='profile-'+str(i+1),name=str(names[i]),value=[s[n][i] for n in variables]) for i in range(d.height)]
    option=dict(animation=False,tooltip=dict(trigger='item'),radar=dict(indicator=indicators,center=['50%','55%'],radius='60%'),series=[dict(id='supplied-profiles',type='radar',data=items)])
    chart=_chart(option,'Radar',{'data':d},dict(variables=list(variables),label=label),args=dict(bounds=bounds),title=title,**settings)
    chart._metadata['meaning']='Supplied profiles on explicit display domains; no normalization or aggregation'
    return chart


def _iso_day(v):
    if isinstance(v,Date) and not isinstance(v,datetime):return v.isoformat()
    if not isinstance(v,str):raise VIError('VI_CALENDAR_DATE: ISO calendar days or Date values required')
    try:day=Date.fromisoformat(v)
    except ValueError:raise VIError('VI_CALENDAR_DATE: valid YYYY-MM-DD required') from None
    if v!=day.isoformat():raise VIError('VI_CALENDAR_DATE: canonical YYYY-MM-DD required')
    return v


def Calendar(dt=None,date=None,value=None,*,data=None,date_range=None,domain=None,title=None,group=None,display=None,**settings):
    """Supplied daily cells. Missing days are absent, not zero or aggregated."""
    dt=_pick(dt,data,'data')
    grouped=_partition(lambda part,**kw:Calendar(data=part,**kw),dt,group,display,dict(date=date,value=value,date_range=date_range,domain=domain,title=title,**settings),'Calendar')
    if grouped is not None:return grouped
    d=frame(dt);columns(d,[date,value]);days=[_iso_day(v) for v in d[date].to_list()]
    if not days or len(set(days))!=len(days):raise VIError('VI_CALENDAR_CELL: one supplied row per calendar day required')
    if not d[value].dtype.is_numeric():raise VIError('VI_CALENDAR_VALUE: numeric supplied values required')
    vals=transport(d,[value])[0][value]
    if any(v is not None and not math.isfinite(v) for v in vals):raise VIError('VI_CALENDAR_VALUE: finite or null supplied values required')
    limits=[min(days),max(days)] if date_range is None else [_iso_day(v) for v in date_range] if isinstance(date_range,(list,tuple)) and len(date_range)==2 else None
    if limits is None or limits[0]>limits[1] or any(v<limits[0] or v>limits[1] for v in days):raise VIError('VI_CALENDAR_RANGE: two calendar bounds must contain the supplied days')
    present=[v for v in vals if v is not None];domain=([min(present),max(present)] if present else [0,1]) if domain is None else domain
    if not isinstance(domain,(list,tuple)) or len(domain)!=2 or any(type(v) not in (int,float) or not math.isfinite(v) for v in domain) or domain[0]>domain[1]:raise VIError('VI_CALENDAR_DOMAIN: finite ordered display bounds required')
    option=dict(animation=False,tooltip=dict(trigger='item'),calendar=dict(range=limits,orient='vertical',left=60,right=30,top=90,bottom=80,cellSize=['auto','auto']),visualMap=dict(min=domain[0],max=domain[1],dimension=1,orient='horizontal',left='center',bottom=5),series=[dict(id='supplied-days',type='heatmap',coordinateSystem='calendar',dimensions=['date','value'],encode=dict(itemName=0,value=1,tooltip=[0,1]),data=[[day,v] for day,v in zip(days,vals)])])
    chart=_chart(option,'Calendar',{'data':d},dict(date=date,value=value),args=dict(date_range=limits,domain=domain),title=title,**settings)
    chart._metadata['meaning']='Supplied daily values; no resampling, aggregation or missing-day fill'
    return chart


def _calendar_axes(cell):
    """Axes owned by an explicit cell size. Auto on both axes fills the frame."""
    def number(value):
        return isinstance(value,(int,float)) and not isinstance(value,bool)
    if number(cell):
        return ('x','y')
    if isinstance(cell,(list,tuple)) and len(cell)==2:
        if number(cell[0]) and number(cell[1]):
            return ('x','y')
        if number(cell[0]) and cell[1]=='auto':
            return ('x',)
        if cell[0]=='auto' and number(cell[1]):
            return ('y',)
    return ()


def release_calendar_fill(option, authored=None):
    """Let an explicit cell size own its axis.

    ECharts discards cellSize when that axis still has a stretch edge
    (right/width or bottom/height). Generated and theme edges are removed.
    A caller-authored edge on the same axis is refused instead of ignored.
    """
    if not isinstance(option,dict) or option.get('calendar') is None:
        return option
    calendars=option.get('calendar')
    many=isinstance(calendars,list)
    items=calendars if many else [calendars]
    if isinstance(authored,list):
        authored_items=authored
    elif isinstance(authored,dict):
        authored_items=[authored]
    else:
        authored_items=[]
    stretch={'x':('right','width'),'y':('bottom','height')}
    released=[]
    for index,cal in enumerate(items):
        if not isinstance(cal,dict):
            released.append(cal)
            continue
        own=authored_items[index] if index<len(authored_items) and isinstance(authored_items[index],dict) else {}
        cell=own.get('cellSize',cal.get('cellSize')) if own else cal.get('cellSize')
        axes=_calendar_axes(cell)
        if not axes:
            released.append(cal)
            continue
        conflicts=[key for axis in axes for key in stretch[axis] if key in own and own[key] is not None]
        if conflicts:
            names=', '.join(conflicts)
            raise VIError('VI_CALENDAR: cellSize and '+names+' cannot both own the calendar. Omit '+names+' to size each cell, or omit cellSize to fill the frame.')
        cleaned=dict(cal)
        for axis in axes:
            for key in stretch[axis]:
                cleaned.pop(key,None)
        released.append(cleaned)
    option=dict(option)
    option['calendar']=released if many else released[0]
    return option


def Tree(dt=None,id='id',parent='parent',label=None,value=None,*,data=None,orient='LR',layout='orthogonal',title=None,group=None,display=None,**settings):
    """Explicit parent links; node values are annotations, never inferred subtree totals."""
    dt=_pick(dt,data,'data')
    grouped=_partition(lambda part,**kw:Tree(data=part,**kw),dt,group,display,dict(id=id,parent=parent,label=label,value=value,orient=orient,layout=layout,title=title,**settings),'Tree')
    if grouped is not None:return grouped
    if orient not in ('LR','RL','TB','BT') or layout not in ('orthogonal','radial'):raise VIError('VI_TREE_LAYOUT: native orientation/layout required')
    d=frame(dt);columns(d,[id,parent]+([label] if label else [])+([value] if value else []))
    ids=d[id].to_list();parents=d[parent].to_list();names=d[label].to_list() if label else ids
    if not ids or any(not isinstance(v,str) or not v for v in ids+names) or len(set(ids))!=len(ids):raise VIError('VI_TREE_ID: unique text ids and nonempty labels required')
    known=set(ids)
    if any(p is not None and p not in known for p in parents):raise VIError('VI_TREE_PARENT: every parent must be null or a supplied id')
    parent_of=dict(zip(ids,parents));done=set()
    for ident in ids:
        trail=set();at=ident
        while at is not None and at not in done:
            if at in trail:raise VIError('VI_TREE_CYCLE: parent links contain a cycle')
            trail.add(at);at=parent_of[at]
        done.update(trail)
    if value and not d[value].dtype.is_numeric():raise VIError('VI_TREE_VALUE: numeric supplied annotations required')
    values=transport(d,[value])[0][value] if value else None
    if values is not None and any(v is not None and not math.isfinite(v) for v in values):raise VIError('VI_TREE_VALUE: supplied annotations must be finite or null')
    nodes={ident:dict(id=ident,name=name,children=[]) for ident,name in zip(ids,names)}
    if values is not None:
        for ident,v in zip(ids,values):nodes[ident]['value']=v
    roots=[]
    for ident,p in zip(ids,parents):
        if p is None:roots.append(nodes[ident])
        else:nodes[p]['children'].append(nodes[ident])
    option=dict(animation=False,tooltip=dict(trigger='item'),series=[dict(id='supplied-tree',type='tree',data=roots,orient=orient,layout=layout,expandAndCollapse=True,initialTreeDepth=-1,roam=True,top=90,bottom=55,left=65,right=65,label=dict(show=True),leaves=dict(label=dict(show=True)))])
    chart=_chart(option,'Tree',{'data':d},dict(id=id,parent=parent,label=label,value=value),args=dict(orient=orient,layout=layout),title=title,**settings)
    chart._metadata['meaning']='Explicit parent links and optional supplied node annotations; no subtree sums'
    return chart


def Bar3D(dt=None,x=None,y=None,z=None,*,data=None,id=None,title=None,group=None,display=None,**settings):
    """Exact numeric bar locations and signed heights, with native zero baseline."""
    dt=_pick(dt,data,'data')
    grouped=_partition(lambda part,**kw:Bar3D(data=part,**kw),dt,group,display,dict(x=x,y=y,z=z,id=id,title=title,**settings),'Bar3D')
    if grouped is not None:return grouped
    d,s=_coordinates(dt,[x,y,z])
    if len(set(zip(s[x],s[y])))!=d.height:raise VIError('VI_BAR3D_CELL: duplicate positions; no aggregation inferred')
    names=transport(d,[id],text={id})[0][id] if id else None
    values=[[a,b,c] for a,b,c in zip(s[x],s[y],s[z])]
    items=values if names is None else [dict(id=str(n),name=str(n),value=v) for n,v in zip(names,values)]
    settings.setdefault('height',720)
    option=dict(animation=False,grid3D=dict(viewControl=dict(projection='perspective')),xAxis3D=dict(type='value',name=x),yAxis3D=dict(type='value',name=y),zAxis3D=dict(type='value',name=z),series=[dict(id='supplied-bars-3d',type='bar3D',coordinateSystem='cartesian3D',shading='lambert',animation=False,data=items)])
    chart=_chart(option,'Bar3D',{'data':d},dict(x=x,y=y,z=z,id=id),title=title,**settings)
    chart._metadata['meaning']='Supplied numeric positions and signed heights; no bins or aggregation'
    return chart
