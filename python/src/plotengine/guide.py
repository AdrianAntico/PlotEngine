"""Presentation roles on supplied states; no scientific calculations or renderer."""
from copy import deepcopy
import math
from ._data import VIError, columns

def guide_option(option, data, guide):
    if guide is None:return option
    if not isinstance(guide,dict) or not guide or set(guide)-{'heading','text','xlim','ylim','point'}:
        raise VIError('VI_GUIDE: heading/text/xlim/ylim/point column mappings required')
    names=[]
    for role,value in guide.items():
        parts=value if role in ('xlim','ylim','point') else [value]
        if not isinstance(parts,list) or len(parts)!=(3 if role=='point' else 2 if role in ('xlim','ylim') else 1) or any(not isinstance(n,str) or not n for n in parts):
            raise VIError('VI_GUIDE: text roles name one column; limits two; point [x,y,text]')
        names.extend(parts)
    columns(data,names)
    if not data.height:return option
    cue={};out=deepcopy(option)
    for role,names in sorted(guide.items(),key=lambda item:0 if item[0] in ('xlim','ylim') else 1):
        if role in ('heading','text'):
            v=data[names][0]
            if v is not None and not isinstance(v,str):raise VIError('VI_GUIDE: heading/text values require text or null')
            if v:cue[role]=v
        elif role=='point':
            values=[data[n][0] for n in names]
            if all(v is None for v in values):continue
            x,y,text=values
            if any(type(v) not in (int,float) or not math.isfinite(v) for v in (x,y)) or not isinstance(text,str):
                raise VIError('VI_GUIDE: point requires finite numeric x/y and literal text, or all null')
            for axis in ('xAxis','yAxis'):
                a=out.get(axis);a=a if isinstance(a,list) else [a]
                if len(a)!=1 or not isinstance(a[0],dict) or a[0].get('type','value')!='value':
                    raise VIError('VI_GUIDE: point requires one numeric Cartesian x/y axis')
            series=out.get('series')
            if not isinstance(series,list) or not series:raise VIError('VI_GUIDE: point requires an existing drawing series')
            marks=series[0].setdefault('markPoint',{})
            def edge_fraction(axis,value):
                a=out[axis];a=a[0] if isinstance(a,list) else a
                lo,hi=a.get('min'),a.get('max')
                return (value-lo)/(hi-lo) if all(type(v) in (int,float) and math.isfinite(v) for v in (lo,hi)) and hi>lo else .5
            fx,fy=edge_fraction('xAxis',x),edge_fraction('yAxis',y)
            placement='right' if fx<.25 else 'left' if fx>.75 else 'bottom' if fy>.75 else 'top'
            # Reuse the resolved chart surface/ink/accent, not a separate
            # annotation theme. Explicit markPoint styles still merge below.
            tooltip=out.get('tooltip') or {};face=out.get('textStyle') or {}
            if not isinstance(tooltip,dict):tooltip={}
            ink=(tooltip.get('textStyle') or {}).get('color',face.get('color','#172b4d'))
            paper=tooltip.get('backgroundColor',out.get('backgroundColor','rgba(255,255,255,0.96)'))
            accent=tooltip.get('borderColor','#d97706')
            point=dict(name=text,coord=[x,y],symbol='circle',symbolSize=9,
                itemStyle=dict(color=accent),label=dict(show=True,formatter='{b}',position=placement,distance=10,
                color=ink,backgroundColor=paper,borderColor=accent,borderWidth=1,
                borderRadius=6,padding=[6,9],fontSize=12,lineHeight=18,width=200,overflow='break'))
            if face.get('fontFamily'):point['label']['fontFamily']=face['fontFamily']
            point['symbolSize']=marks.get('symbolSize',point['symbolSize'])
            point['symbol']=marks.get('symbol',point['symbol'])
            point['label'].update(marks.get('label',{}));point['label']['formatter']='{b}'
            point['itemStyle'].update(marks.get('itemStyle',{}))
            marks.setdefault('data',[]).append(point)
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
        # Let the existing renderer fit unmeasured captions to each panel.
        # An explicit native text width remains the caller's constraint.
        title.setdefault('subtextStyle',{}).update(lineHeight=19,fontSize=12,overflow='break',align='left')
        title.update(left=20,right=20)
        media=out.setdefault('media',[])
        media.append(dict(query=dict(maxWidth=440),option=dict(grid=dict(top=205))))
        grid=out.get('grid')
        if isinstance(grid,dict):grid['top']=max(125,grid.get('top',0) if isinstance(grid.get('top',0),(int,float)) else 0)
    return out
