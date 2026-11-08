"""Native circular relationship layout of supplied nonnegative edge masses."""
import math
from ._data import frame,columns,identity,transport,VIError
from .advanced import _chart
from .core import library_js

def Chord(nodes,relationships,*,id='id',label='label',source='source',target='target',value='value',relationship_id=None,title=None,**settings):
    """Draw supplied edge masses; native angles are display layout, not node estimates.

    Explicit relationship IDs distinguish parallel edges. No missing cells are filled.
    Native topology needs node/edge records; original columnar tables remain retained.
    """
    from .group_display import refuse_partition
    refuse_partition(settings.pop('group',None),settings.pop('display',None),'Chord')
    n=frame(nodes);e=frame(relationships);columns(n,[id]);columns(e,[source,target,value]);ids=n[id].to_list()
    if not ids or any(not isinstance(x,str) or not x for x in ids) or len(set(ids))!=len(ids):raise VIError('VI_CHORD_ID: distinct nonempty text node ids required')
    if label not in n.columns:label=id
    names=n[label].to_list()
    if any(not isinstance(x,str) for x in names):raise VIError('VI_CHORD_LABEL: supplied text labels required')
    src=e[source].to_list();dst=e[target].to_list();known=set(ids)
    if any(x not in known for x in src+dst):raise VIError('VI_RELATIONSHIP: every endpoint must identify a supplied node')
    if not e[value].dtype.is_numeric():raise VIError('VI_CHORD_VALUE: finite nonnegative supplied masses required')
    weights=transport(e,[value])[0][value]
    if not weights or any(v is None or not math.isfinite(v) or v<0 for v in weights) or not any(v>0 for v in weights):raise VIError('VI_CHORD_VALUE: finite nonnegative supplied masses and one positive mass required')
    role=relationship_id or ('id' if 'id' in e.columns else None);keys=identity(e,[role] if role else [source,target],kind='relationship')
    if len(set(keys))!=len(keys):raise VIError('VI_RELATIONSHIP_IDENTITY: distinct relationship IDs required for parallel edges')
    if role and e[role].null_count():raise VIError('VI_RELATIONSHIP_IDENTITY: missing relationship IDs are unsupported')
    nk=identity(n,[id]);marks=[dict(id=v,name=names[i],viKey=nk[i]) for i,v in enumerate(ids)]
    links=[dict(id=keys[i],viKey=keys[i],source=a,target=b,value=weights[i],viLabel=str(e[role][i]) if role else a+' -> '+b) for i,(a,b) in enumerate(zip(src,dst))]
    option=dict(tooltip=dict(trigger='item',confine=True,formatter=library_js('function(p){return VIGraphRelations.tooltip(p);}')),series=[dict(id='vi:chord',type='chord',selectedMode='multiple',data=marks,links=links)])
    args=dict(nodes={'data_ref':'nodes'},relationships={'data_ref':'relationships'},id=id,label=label,source=source,target=target,value=value,relationship_id=relationship_id)
    c=_chart(option,'Chord',{'nodes':n,'relationships':e},args=args,title=title,**settings)
    c._metadata['geometry']=dict(type='chord',angles='native display layout from supplied edge masses',node_totals='not asserted; node hover names only',input_order='retained')
    return c
