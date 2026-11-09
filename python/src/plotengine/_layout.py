"""Placement metadata for the existing board recipe. No chart/data compilation."""
from copy import deepcopy
import math,re
from ._data import VIError

def _fail(message): raise VIError('VI_LAYOUT: '+message)
def _int(x): return type(x) is int and 0<x<=100
def diagram(rows,ids):
    if not isinstance(rows,(list,tuple)) or not rows or any(not isinstance(x,str) for x in rows):_fail('layout requires row strings')
    cells=[r.split() for r in rows]
    if not cells[0] or len(cells)>100 or len(cells[0])>100 or any(len(r)!=len(cells[0]) for r in cells):_fail('layout rows must have equal, nonzero width')
    if set(x for r in cells for x in r)-set(ids)-{'.'}:_fail('layout names must match panel ids; dot is an empty cell')
    result={}
    for key in ids:
        at=[(i,j) for i,r in enumerate(cells) for j,x in enumerate(r) if x==key]
        if not at:_fail('each panel must occur in every layout')
        rs=[p[0] for p in at];cs=[p[1] for p in at]
        a,b,c,d=min(rs),max(rs),min(cs),max(cs)
        if len(at)!=(b-a+1)*(d-c+1):_fail('each panel must occupy a rectangle')
        result[key]=(a+1,c+1,b-a+1,d-c+1)
    return result,len(cells[0])

def _typed_layout(value, name):
    # Named width maps stay as authored. Typed breakpoint/aspect values unwrap here
    # so the legacy display dict and DisplayParams reach the same layout engine.
    if isinstance(value, dict):
        return value
    from ._configuration import ComponentsParams
    from .display_params import DisplayAspectParams, DisplayBreakpointParams, _layout_collection_value
    expected = DisplayBreakpointParams if name == 'breakpoints' else DisplayAspectParams
    if isinstance(value, (expected, ComponentsParams)):
        return _layout_collection_value(value, name)
    return value

def placement(n, *, ids=None, layout=None, widths=None, breakpoints=None, gap=18,min_column=280,row_height=220,aspects=None):
    if breakpoints is not None:breakpoints=_typed_layout(breakpoints,'breakpoints')
    if aspects is not None:aspects=_typed_layout(aspects,'aspects')
    ids=list(ids) if isinstance(ids,(list,tuple)) else [f'view_{i+1}' for i in range(n)] if ids is None else ids
    if not isinstance(ids,list) or len(ids)!=n or any(not isinstance(x,str) or not re.fullmatch(r'[A-Za-z][A-Za-z0-9_-]*',x) for x in ids) or len(set(ids))!=n:_fail('unique letter-led panel ids required')
    if any(type(x) not in (int,float) or not math.isfinite(x) or x<0 or x>2000 for x in (gap,min_column,row_height)) or min_column<100 or row_height<100:_fail('finite pixel gap/min_column/row_height required')
    if layout is not None:_,cols=diagram(layout,ids)
    else:cols=None
    if widths is not None:
        if not isinstance(widths,(list,tuple)) or not widths or any(type(x) not in (int,float) or isinstance(x,bool) or not math.isfinite(x) or x<=0 for x in widths):_fail('positive widths required')
        if cols is not None and len(widths)!=cols:_fail('positive widths must match diagram columns')
    if breakpoints is not None:
        if not isinstance(breakpoints,dict):_fail('breakpoints maps maximum pixel widths to complete diagrams')
        seen=set()
        for k,v in breakpoints.items():
            try:num=int(k)
            except (ValueError,TypeError):_fail('integer breakpoint widths required')
            if str(num)!=str(k) or num<240 or num>10000 or num in seen:_fail('distinct integer breakpoint widths required')
            seen.add(num);diagram(v,ids)
    if aspects is not None and (not isinstance(aspects,dict) or set(aspects)-set(ids) or any(type(v) not in (int,float) or not math.isfinite(v) or v<=0 for v in aspects.values())):_fail('aspects maps panel ids to positive width/height ratios')
    return deepcopy(dict(aspects=aspects or {},ids=ids,layout=layout,widths=widths,breakpoints=breakpoints or {},gap=gap,min_column=min_column,row_height=row_height))

def height_hint(chart):
    # Initial panel floor only. Omitted chart height is not a content measurement.
    from .experience import Composition
    if isinstance(chart,Composition):return 320
    h=chart.height
    if type(h) in (int,float) and not isinstance(h,bool):return h
    return 460

def board_css(selector,container,config,columns,heights):
    ids=config['ids'];row=config['row_height'];gap=config['gap']
    def rules(rows=None,weights=None,phone=False):
        if rows is not None:
            positions,n=diagram(rows,ids);tracks=' '.join(f'{x}fr' for x in weights) if weights else f'repeat({n},minmax(0,1fr))'
        else:
            positions={}
            weights=config.get('widths')
            if weights and columns and len(weights)==columns:tracks=' '.join(f'{x}fr' for x in weights)
            elif columns:tracks=f'repeat({columns},minmax(0,1fr))'
            else:tracks=f'repeat(auto-fit,minmax(min(100%,{config["min_column"]}px),1fr))'
        if phone:tracks='minmax(0,1fr)';positions={}
        out=selector+'{grid-template-columns:'+tracks+';gap:'+str(gap)+'px;grid-auto-rows:minmax('+str(row if positions else 0)+'px,auto)}'
        for key,h in zip(ids,heights):
            at=positions.get(key)
            place=f'{at[1]} / span {at[3]}' if at else 'auto'
            rowspec=f'{at[0]} / span {at[2]}' if at else 'auto'
            # A spanning cell draws in the complete allocated track area.
            minimum=max(h,row*at[2]+gap*(at[2]-1)) if at else h
            out+=selector+'>[data-vi-panel="'+key+'"]{grid-column:'+place+';grid-row:'+rowspec+';min-height:'+str(minimum)+'px}'
        return out
    out=rules(config['layout'],config['widths'])
    for width,rows in sorted(config['breakpoints'].items(),key=lambda x:int(x[0]),reverse=True):
        out+='@container '+container+' (max-width:'+str(width)+'px){'+rules(rows)+'}'
    out+='@container '+container+' (max-width:560px){'+rules(phone=True)+'}'
    return out
