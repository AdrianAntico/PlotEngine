"""Presentation roles on supplied states; no scientific calculations or renderer."""
from copy import deepcopy
import math
from ._data import VIError, columns

def guide_option(option, data, guide):
    if guide is None:return option
    if not isinstance(guide,dict) or not guide or set(guide)-{'heading','text','xlim','ylim'}:
        raise VIError('VI_GUIDE: heading/text/xlim/ylim column mappings required')
    names=[]
    for role,value in guide.items():
        parts=value if role in ('xlim','ylim') else [value]
        if not isinstance(parts,list) or len(parts)!=(2 if role in ('xlim','ylim') else 1) or any(not isinstance(n,str) or not n for n in parts):
            raise VIError('VI_GUIDE: text roles name one column; limits name two columns')
        names.extend(parts)
    columns(data,names)
    if not data.height:return option
    cue={};out=deepcopy(option)
    for role,names in guide.items():
        if role in ('heading','text'):
            v=data[names][0]
            if v is not None and not isinstance(v,str):raise VIError('VI_GUIDE: heading/text values require text or null')
            if v:cue[role]=v
        else:
            values=[data[n][0] for n in names]
            if all(v is None for v in values):continue
            if any(type(v) not in (int,float) or not math.isfinite(v) for v in values) or values[0]>=values[1]:
                raise VIError('VI_GUIDE: supplied viewport limits must be finite and increasing')
            axis=role[0]+'Axis';a=out.get(axis)
            if a is None:raise VIError('VI_GUIDE: viewport requires an existing Cartesian axis')
            targets=a if isinstance(a,list) else [a]
            if len(targets)!=1:raise VIError('VI_GUIDE: choose one Cartesian axis for supplied viewport')
            targets[0].update(min=values[0],max=values[1])
            targets[0].setdefault('axisLabel',{}).update(showMinLabel=False,showMaxLabel=False)
    if cue:
        title=out.setdefault('title',{})
        if isinstance(title,list):
            if len(title)!=1:raise VIError('VI_GUIDE: one chart title required')
            title=title[0]
        context=title.get('subtext') or ''
        title['subtext']='\n'.join([cue[k] for k in ('heading','text') if k in cue]+([context]if context else []))
        title.setdefault('subtextStyle',{}).update(lineHeight=19,fontSize=12,width=600,overflow='break',align='left')
        title.update(left=20,right=20)
        media=out.setdefault('media',[])
        media.append(dict(query=dict(maxWidth=440),option=dict(title=dict(subtextStyle=dict(width=300)),grid=dict(top=205))))
        grid=out.get('grid')
        if isinstance(grid,dict):grid['top']=max(125,grid.get('top',0) if isinstance(grid.get('top',0),(int,float)) else 0)
    return out
