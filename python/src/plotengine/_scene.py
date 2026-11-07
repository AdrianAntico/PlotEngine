"""Scene preparation for the existing registered custom-series painters.

Only display geometry is derived. Supplied tables and Cartesian centers are
retained independently; group envelopes never become analytical observations.
"""
from __future__ import annotations
from collections import deque
from importlib.resources import files
import json
import math
from ._data import frame, VIError
from .core import library_js


def _text(row, key, default=None, required=False):
    value=row.get(key)
    if value is None:
        if required:raise VIError(f'VI_SCENE: {key} requires nonempty text')
        return default
    if not isinstance(value,str) or not value:raise VIError(f'VI_SCENE: {key} requires nonempty text')
    return value


def _number(row,key,default=None,required=False):
    value=row.get(key)
    if value is None:
        if required:raise VIError(f'VI_SCENE: {key} requires a finite coordinate')
        return default
    if isinstance(value,bool) or not isinstance(value,(int,float)) or not math.isfinite(value):
        raise VIError(f'VI_SCENE: {key} requires a finite coordinate')
    return value


def scene(nodes,relationships,groups,annotations,*,id='id',label='label',source='source',target='target',x=None,y=None,value=None,layout=None,title=None,selection_group=None,relationship_id=None,**settings):
    from .advanced import _chart
    if (x is None)!=(y is None):raise VIError('VI_SCENE_COORDINATE: supply x and y together')
    if layout not in (None,'none','supplied','layered'):
        raise VIError('VI_SCENE_LAYOUT: group boxes and annotations require supplied or layered layout')
    tables={'nodes':frame(nodes)}
    for name,table in [('relationships',relationships),('groups',groups),('annotations',annotations)]:
        if table is not None:tables[name]=frame(table)
    rows={name:table.to_dicts() for name,table in tables.items()}
    node_rows=rows['nodes'];edge_rows=rows.get('relationships',[])
    mode='supplied' if layout=='none' else layout
    if mode is None:mode='supplied' if all(r.get(x or 'x') is not None and r.get(y or 'y') is not None for r in node_rows) else 'layered'
    def supplied_gap(field, fallback):
        values=sorted({_number(row,field,required=True) for row in node_rows})
        return min((b-a for a,b in zip(values,values[1:])),default=fallback)
    # A default box is presentation in the supplied coordinate system, not
    # 48 arbitrary units over centers such as 0,1,2. Explicit boxes stay exact.
    default_width=supplied_gap(x or 'x',48/.65)*.65 if mode=='supplied' else 48
    default_height=supplied_gap(y or 'y',6/.55)*.55 if mode=='supplied' else 6
    marks={}
    for row in node_rows:
        key=_text(row,id,required=True)
        if key in marks:raise VIError('VI_SCENE: nodes require distinct ids')
        name=_text(row,label,key);w=_number(row,'width',default_width);h=_number(row,'height',default_height)
        if mode=='layered' and row.get('width') is None:w=max(w,len(name)*3.6)
        if w<=0 or h<=0:raise VIError('VI_SCENE: node width and height must be positive')
        marks[key]=dict(id=key,label=name,x=_number(row,x or 'x',0,mode=='supplied'),y=_number(row,y or 'y',0,mode=='supplied'),width=w,height=h,group=_text(row,'group'),fill=_text(row,'fill','#1f4e79'),stroke=_text(row,'stroke','#143652'))
    meta={}
    for row in rows.get('groups',[]):
        key=_text(row,'id',required=True)
        if key in meta:raise VIError('VI_SCENE: groups require distinct ids')
        box=[_number(row,k) for k in ('x','y','width','height')]
        if any(v is not None for v in box) and not all(v is not None for v in box):raise VIError('VI_SCENE: group box needs x, y, width and height')
        if box[2] is not None and (box[2]<=0 or box[3]<=0):raise VIError('VI_SCENE: group dimensions must be positive')
        pad=_number(row,'pad',4)
        if pad<0:raise VIError('VI_SCENE: group pad must be nonnegative')
        meta[key]=dict(id=key,label=_text(row,'label',key),parent=_text(row,'parent'),pad=pad,box=box if box[0] is not None else None,fill=_text(row,'fill','rgba(29,78,137,0.07)'),stroke=_text(row,'stroke','rgba(29,78,137,0.28)'))
    for node in marks.values():
        key=node['group']
        if key is not None and key not in meta:meta[key]=dict(id=key,label=key,parent=None,pad=4,box=None,fill='rgba(29,78,137,0.07)',stroke='rgba(29,78,137,0.28)')
    depths={}
    for key in meta:
        seen=set();parent=key
        while parent is not None:
            if parent in seen:raise VIError('VI_SCENE: group parent cycle')
            if parent not in meta:raise VIError('VI_SCENE: unknown group parent')
            seen.add(parent);parent=meta[parent]['parent']
        depths[key]=len(seen)-1
    edges=[];edge_ids=set()
    for i,row in enumerate(edge_rows):
        key=_text(row,relationship_id or 'id',f'relationship-{i+1}',required=relationship_id is not None)
        if key in edge_ids:raise VIError('VI_SCENE: relationships require distinct ids')
        edge_ids.add(key);a=_text(row,source,required=True);b=_text(row,target,required=True)
        if a not in marks or b not in marks:raise VIError('VI_SCENE: relationship endpoint must identify a supplied node')
        route=_text(row,'route','orthogonal')
        if route not in ('straight','orthogonal','feedback'):raise VIError('VI_SCENE: unknown relationship route')
        width=_number(row,'width',1.5)
        if width<0:raise VIError('VI_SCENE: relationship width must be nonnegative')
        edges.append(dict(id=key,source=a,target=b,label=_text(row,'label',''),route=route,width=width,color=_text(row,'color','#5b6d82')))
    if mode=='layered' and marks:
        adjacency={k:set() for k in marks};targets=set()
        for edge in edges:adjacency[edge['source']].add(edge['target']);targets.add(edge['target'])
        ranks={}
        for root in sorted(set(marks)-targets)+sorted(marks):
            if root in ranks:continue
            ranks[root]=0;queue=deque([root])
            while queue:
                parent=queue.popleft()
                for child in sorted(adjacency[parent]):
                    if child not in ranks:ranks[child]=ranks[parent]+1;queue.append(child)
        step=max(n['width'] for n in marks.values())+48
        for rank in sorted(set(ranks.values())):
            def group_path(key):
                parts=[]
                while key is not None:parts.insert(0,key);key=meta[key]['parent']
                return '/'.join(parts)
            members=sorted((n for n in marks.values() if ranks[n['id']]==rank),key=lambda n:(group_path(n['group']),n['id']))
            cursor=0;centers=[];previous=None
            for i,node in enumerate(members):
                if i and node['group']!=previous:cursor+=7
                centers.append(cursor+node['height']/2);cursor+=node['height']+3.6;previous=node['group']
            mid=(centers[0]-members[0]['height']/2+centers[-1]+members[-1]['height']/2)/2
            for node,center in zip(members,centers):node.update(x=rank*step,y=center-mid)
    boxes={}
    for key in sorted(meta,key=lambda k:(-depths[k],k)):
        group=meta[key]
        if mode=='supplied' and group['box'] is not None:boxes[key]=group['box'];continue
        members=[[n['x'],n['y'],n['width'],n['height']] for n in marks.values() if n['group']==key]
        members += [boxes[k] for k in boxes if meta[k]['parent']==key]
        if not members:continue
        left=min(a-w/2 for a,b,w,h in members)-group['pad'];right=max(a+w/2 for a,b,w,h in members)+group['pad']
        bottom=min(b-h/2 for a,b,w,h in members)-group['pad'];top=max(b+h/2 for a,b,w,h in members)+group['pad']+(4 if mode=='layered' else 0)
        boxes[key]=[(left+right)/2,(bottom+top)/2,right-left,top-bottom]
    def item(key,kind,name,values,**extra):return dict(id=key,viKey=kind+':'+key,viLabel=name,name=kind+':'+key,value=values,**extra)
    node_data=[item(n['id'],'node',n['label'],[n['x'],n['y'],n['width'],n['height'],n['label']],viGroup='group:'+n['group'] if n['group'] else None,itemStyle=dict(color=n['fill'],borderColor=n['stroke'])) for n in marks.values()]
    group_data=[item(k,'group',meta[k]['label'],boxes[k]+[meta[k]['label']],viGroup='group:'+meta[k]['parent'] if meta[k]['parent'] else None,itemStyle=dict(color=meta[k]['fill'],borderColor=meta[k]['stroke'])) for k in sorted(boxes,key=lambda k:(depths[k],k))]
    def boundary(a,b):
        dx=b['x']-a['x'];dy=b['y']-a['y']
        scale=max(abs(dx)/(a['width']/2),abs(dy)/(a['height']/2))
        return [a['x']+dx/scale,a['y']+dy/scale] if scale>=1 else [a['x'],a['y']]
    edge_data=[]
    for edge in edges:
        a=marks[edge['source']];b=marks[edge['target']];code=0;extra=[]
        loop=a is b;feedback=edge['route']=='feedback' or (edge['route']=='orthogonal' and a['x']>b['x'])
        if loop or feedback:
            start=[a['x']+a['width']/2,a['y']] if loop else [a['x'],a['y']+a['height']/2]
            end=[b['x'],b['y']+b['height']/2];gap=max(a['height'],b['height'])*2;code=3 if loop else 4
            extra=[a['x']+a['width']/2+gap,a['y'],a['x'],a['y']+a['height']/2+gap] if loop else [start[0],max(a['y'],b['y'])+gap,end[0],max(a['y'],b['y'])+gap]
        elif edge['route']=='orthogonal':
            dx=b['x']-a['x'];dy=b['y']-a['y']
            if abs(dx)>=abs(dy):
                sign=1 if dx>=0 else -1;start=[a['x']+sign*a['width']/2,a['y']];end=[b['x']-sign*b['width']/2,b['y']];code=1
            else:
                sign=1 if dy>=0 else -1;start=[a['x'],a['y']+sign*a['height']/2];end=[b['x'],b['y']-sign*b['height']/2];code=2
        else:start=boundary(a,b);end=boundary(b,a)
        edge_data.append(item(edge['id'],'relationship',edge['label'] or edge['id'],start+end+[edge['width'],code,edge['label']]+extra,source=edge['source'],target=edge['target'],itemStyle=dict(color=edge['color'])))
    for target_id in {e['target'] for e in edge_data}:
        incoming=[e for e in edge_data if e['target']==target_id]
        if len(incoming)>1:
            for i,edge in enumerate(incoming):edge['viLabelLane']=i-(len(incoming)-1)/2
    notes=[];note_ids=set()
    for row in rows.get('annotations',[]):
        key=_text(row,'id',required=True)
        if key in note_ids:raise VIError('VI_SCENE: annotations require distinct ids')
        note_ids.add(key);text=_text(row,'text',required=True)
        notes.append(item(key,'annotation',text,[_number(row,'x',required=True),_number(row,'y',required=True),text],itemStyle=dict(color=_text(row,'color','#334155'))))
    box_dimensions=[dict(name=k,type='ordinal' if k=='label' else 'float') for k in ('x','y','width','height','label')]
    def series(kind,name,data,z,dimensions,payload):
        return dict(type='custom',id='vi-scene-'+kind,name=name,coordinateSystem='cartesian2d',renderItem='vi.scene.'+dict(nodes='node',edges='edge',groups='group',notes='note')[kind],itemPayload=payload,data=data,z=z,dimensions=dimensions,selectedMode='multiple',emphasis=dict(itemStyle=dict(borderColor='#b45309',borderWidth=2)),select=dict(itemStyle=dict(borderColor='#9a3412',borderWidth=2.5)))
    rendered=[]
    if group_data:rendered.append(series('groups','Groups',group_data,1,box_dimensions,dict(fill='rgba(29,78,137,0.07)',stroke='rgba(29,78,137,0.28)',label='#94a3b8',labelPosition='insideTop' if mode=='layered' else 'top')))
    if edge_data:rendered.append(series('edges','Relationships',edge_data,2,[dict(name=k,type='ordinal' if k=='label' else 'float') for k in ('x1','y1','x2','y2','width','route','label','cpx1','cpy1','cpx2','cpy2')],dict(color='#5b6d82',arrow=True,label='#94a3b8')))
    rendered.append(series('nodes','Nodes',node_data,3,box_dimensions,dict(fill='#1f4e79',stroke='#143652',label='#f8fafc',radius=8)))
    if notes:rendered.append(series('notes','Notes',notes,4,[dict(name=k,type='ordinal' if k=='text' else 'float') for k in ('x','y','text')],dict(color='#94a3b8')))
    extents=[[n['x']-n['width']/2,n['x']+n['width']/2,n['y']-n['height']/2,n['y']+n['height']/2] for n in marks.values()]
    extents += [[a-w/2,a+w/2,b-h/2,b+h/2] for a,b,w,h in boxes.values()]
    extents += [[n['value'][0],n['value'][0],n['value'][1],n['value'][1]] for n in notes]
    extents += [[min(e['value'][7::2]),max(e['value'][7::2]),min(e['value'][8::2]),max(e['value'][8::2])] for e in edge_data if len(e['value'])>=11]
    def limits(lo,hi,unit):
        pad=unit if hi==lo else max((hi-lo)*.08,unit*.25);return [lo-pad,hi+pad]
    xlim=limits(min(e[0] for e in extents),max(e[1] for e in extents),default_width) if extents else [-1,1]
    ylim=limits(min(e[2] for e in extents),max(e[3] for e in extents),default_height) if extents else [-1,1]
    option=dict(grid=dict(left=24,right=24,top=48,bottom=24),xAxis=dict(type='value',min=xlim[0],max=xlim[1],show=False),yAxis=dict(type='value',min=ylim[0],max=ylim[1],show=False),tooltip=dict(trigger='item',confine=True,formatter='{b}'),series=rendered)
    args=dict(nodes={'data_ref':'nodes'},id=id,label=label,source=source,target=target,x=x,y=y,value=value,layout=layout,relationship_id=relationship_id,selection_group=selection_group)
    for name in ('relationships','groups','annotations'):
        if name in tables:args[name]={'data_ref':name}
    chart=_chart(option,'Scene',tables,args=args,title=title,**settings)
    painters=json.loads(files('plotengine').joinpath('assets/scene-painters.json').read_text(encoding='utf-8'))['painters']
    chart._controls['registerSeries']=[dict(name=p['name'],render=library_js(p['render'])) for p in painters]
    if selection_group:chart._controls['group']=selection_group
    return chart
