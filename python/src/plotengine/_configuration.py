"""Immutable typed projections of the existing pinned configuration authority."""
from __future__ import annotations
from collections.abc import Mapping
from types import MappingProxyType
from importlib.resources import files
import json,math,keyword
from datetime import date,datetime
from typing import TypeAlias,Sequence,Union
class _Unset:
    def __repr__(self):return 'UNSET'
UNSET=_Unset()
from .design import _option_schema
SCHEMA=_option_schema()
PUBLIC=SCHEMA['public_api']['constructors']
from .core import JS  # Resolve public NativeValue annotations, including perTarget.
class Configuration:
    __slots__=('_name','_values')
    def _initialize(self,name,values):
        object.__setattr__(self,'_name',name)
        object.__setattr__(self,'_values',MappingProxyType(values if '__collection' in values else _configuration(name,values)))
    def __setattr__(self,name,value):raise TypeError('PlotEngine configuration values are immutable')
    def __repr__(self):return (self._name[0].upper()+self._name[1:]+'Params')+'('+', '.join(k+'='+repr(v) for k,v in self._values.items())+')'
    def native(self):
        group = self._values.get('__collection')
        if group is not None:
            values = [item.native() for item in group.items]
            return dict(zip(group.names, values)) if isinstance(group, NamedComponentsParams) else values
        if self._name=='dataZoom' and '__parts' in self._values:return _native(self._values['__parts'])
        rec=PUBLIC[self._name];out={}
        for k,v in self._values.items():
            if k in rec['targets']:continue
            path=rec.get('mappings',{}).get(k,rec.get('components',{}).get(k,k)).split('.')
            dest=out
            for part in path[:-1]:dest=dest.setdefault(part,{})
            if len(path)>1:dest.setdefault(path[-1],_native(v))
            else:dest[path[-1]]=_native(v)
        if self._name in ('insideZoom','sliderZoom'):out['type']='inside' if self._name=='insideZoom' else 'slider'
        return out

class ComponentsParams:
    """ComponentsParams is an immutable ordered collection of typed configurations.

    Pass individual typed arguments or items=[...] for a computed sequence.
    Native id fields identify components; order is exactly argument order.
    Duplicate authored ids refuse; omitted ids retain native positional semantics.
    Empty collections explicitly retire array components. Mixed types refuse at
    the enclosing parameter, which declares the supported component type.
    """
    __slots__=('items',)
    def __init__(self, *components: Configuration, items: Sequence[Configuration] = UNSET) -> None:
        if items is UNSET:
            items = components
        elif components or not isinstance(items, (list, tuple)):
            raise TypeError('Use either typed arguments or items=[...]')
        from .display_params import DisplayBreakpointParams,DisplayAspectParams
        if any(not isinstance(v,(Configuration,DisplayBreakpointParams,DisplayAspectParams)) for v in items):raise TypeError('ComponentsParams accepts typed Params values, not lists/dictionaries')
        ids=[v._values.get('id') for v in items if isinstance(v,Configuration) and v._values.get('id') is not None]
        if len(set(ids))!=len(ids):raise ValueError('ComponentsParams duplicate native id')
        object.__setattr__(self,'items',tuple(items))
    def __setattr__(self,name,value):raise TypeError('ComponentsParams is immutable')
    def __deepcopy__(self,memo):return self

class NamedComponentsParams:
    """NamedComponentsParams holds typed named records, e.g. rich text styles. Names are exact native keys.

    names: unique nonempty strings in explicit order.
    ComponentsParams: matching typed values with the same count, no recycling.
    This is a record, not an ECharts component array; keys never become ids.
    """
    __slots__=('names','items')
    def __init__(self, *, names: Sequence[str], ComponentsParams: ComponentsParams):
        if not isinstance(names,(list,tuple)) or any(not isinstance(n,str) or not n for n in names) or len(set(names))!=len(names):raise ValueError('NamedComponentsParams names must be unique nonempty strings')
        if not isinstance(ComponentsParams,globals()['ComponentsParams']) or len(names)!=len(ComponentsParams.items):raise ValueError('NamedComponentsParams names and typed components require equal lengths')
        object.__setattr__(self,'names',tuple(names));object.__setattr__(self,'items',ComponentsParams.items)
    def __setattr__(self,name,value):raise TypeError('NamedComponentsParams is immutable')
    def __deepcopy__(self,memo):return self

def _zoom_initialize(self,InsideZoomParams,SliderZoomParams,components):
    parts=[]
    for v,name in [(InsideZoomParams,'insideZoom'),(SliderZoomParams,'sliderZoom')]:
        if v is UNSET or v is None:continue
        label='InsideZoomParams' if name=='insideZoom' else 'SliderZoomParams'
        if not isinstance(v,Configuration) or v._name!=name:raise TypeError('DataZoomParams.'+label+' requires '+label)
        parts.append(v)
    if components is not UNSET and components is not None:
        if not isinstance(components,ComponentsParams):raise TypeError('DataZoomParams.ComponentsParams requires ComponentsParams(...)')
        if any(not isinstance(v,Configuration) or v._name not in ('insideZoom','sliderZoom') for v in components.items):raise TypeError('DataZoomParams components require InsideZoomParams or SliderZoomParams')
        parts.extend(components.items)
    ComponentsParams(*parts)  # Validate exact authored identities across named/additional children.
    object.__setattr__(self,'_name','dataZoom')
    object.__setattr__(self,'_values',MappingProxyType({'__parts':tuple(parts)}))

class perTarget:
    """Explicit per-target values for native array/object unions.

    values: complete positional list/tuple, or selective target-name dictionary.
    An entry of None explicitly clears only that target. Native arrays otherwise
    retain their ECharts meaning. Series uses this with target=[...]. AxisParams
    uses a positional perTarget when one sequence is both a native array and one
    value per axis.
    """
    __slots__=('values',)
    def __init__(self, values: Sequence[NativeValue] | Mapping[str, NativeValue]) -> None:
        if not isinstance(values,(list,tuple,Mapping)) or not values:
            raise ValueError('perTarget requires nonempty positional or named values')
        if isinstance(values,Mapping) and any(not isinstance(k,str) or not k for k in values):
            raise ValueError('perTarget names must be nonempty target identities')
        object.__setattr__(self,'values',_freeze(values))
    def __setattr__(self,name,value):raise TypeError('perTarget values are immutable')


def _assignment(value,spec,key):
    if isinstance(value,perTarget):return value
    if not isinstance(value,(list,tuple,Mapping)):return None
    if key in ('data','source','value','coord','dimensions','encode'):return None
    shapes=spec.get('accepted_shapes',[])
    scalar=[s for s in shapes if s.get('kind') in ('number','integer','string','boolean','date','function','host_object') or 'literal' in s]
    arrays=[s for s in shapes if 'array' in s or 'tuple' in s]
    if not scalar:return None
    if isinstance(value,Mapping):
        if any('record' in shape for shape in shapes) or not value:return None
        # If the values also form one valid native array, require explicit
        # perTarget rather than guessing whether the names are target keys.
        if arrays and _shape_matches(list(value.values()),arrays):return None
        candidates=value.values()
    elif isinstance(value,(list,tuple)) and not arrays:candidates=value
    else:return None
    if not all(v is None or _shape_matches(v,scalar) for v in candidates):return None
    return perTarget(value)


def _has_assignments(value):
    if isinstance(value,perTarget):return True
    if isinstance(value,Configuration):return any(_has_assignments(v) for v in value._values.values())
    return False


def _resolve_target(config,targets,at):
    if not _has_assignments(config):return config
    values={}
    for key,value in config._values.items():
        if isinstance(value,perTarget):
            source=value.values
            if isinstance(source,Mapping):
                unknown=set(source)-set(targets)
                if unknown:raise ValueError('Unknown selective targets: '+', '.join(sorted(unknown)))
                if targets[at] not in source:continue
                value=source[targets[at]]
            else:
                if len(source)!=len(targets):raise ValueError('Positional values require complete target coverage; no recycling')
                value=source[at]
        elif isinstance(value,Configuration):value=_resolve_target(value,targets,at)
        # A selective nested object with no authored fields is omission.
        if isinstance(value,Configuration) and not value._values:continue
        values[key]=value
    resolved=Configuration();resolved._initialize(config._name,values);return resolved


NativeValue: TypeAlias = Union[str,float,bool,None,date,datetime,Configuration,'JS',Sequence['NativeValue'],Mapping[str,'NativeValue']]

def _portable_native_value(value,depth=0):
    from .core import JS
    if depth>40:return False
    if isinstance(value,JS):return True
    if value is None or isinstance(value,(str,bool,date,datetime)):return True
    if type(value) in (int,float):return math.isfinite(value)
    if isinstance(value,Configuration):return _portable_native_value(value.native(),depth+1)
    if isinstance(value,(list,tuple)):return all(_portable_native_value(v,depth+1) for v in value)
    if isinstance(value,Mapping):return all(isinstance(k,str) and _portable_native_value(v,depth+1) for k,v in value.items())
    return False

def _native(value):
    if isinstance(value,perTarget):raise ValueError('Per-target values require an explicit multiple series target')
    if isinstance(value,(date,datetime)):return value.isoformat()
    if isinstance(value,Configuration):return value.native()
    if isinstance(value,(list,tuple)):return [_native(x) for x in value]
    if isinstance(value,Mapping):return {k:_native(v) for k,v in value.items()}
    return value

def _kinds(spec):
    kinds=set(spec.get('kinds',[]))
    for shape in spec.get('accepted_shapes',[]):
        for group in shape.get('intersection',[]):kinds.update(_kinds({'accepted_shapes':group}))
        if shape.get('kind') in ('number','string','boolean','function','date'):kinds.add(shape['kind'])
        if shape.get('kind')=='host_object':kinds.add('function')
        if shape.get('kind')=='native_value':kinds.update(('number','string','boolean','object','array','date','function'))
        if 'literal' in shape:kinds.add('boolean' if type(shape['literal']) is bool else 'string' if isinstance(shape['literal'],str) else 'number')
        if 'array' in shape or 'tuple' in shape:kinds.add('array')
        if 'node' in shape or 'record' in shape:kinds.add('object')
    if spec.get('array') or spec.get('nested'):kinds.add('array')
    for ref in spec.get('refs',[]):
        node=SCHEMA['nodes'].get(ref,{})
        kinds.update(node.get('primitives',[]))
        if node.get('keys'):kinds.add('object')
        if node.get('array') or node.get('nested'):kinds.add('array')
    if spec.get('node'):kinds.add('object')
    return kinds

def _freeze(value):
    if isinstance(value,Configuration):return value
    if isinstance(value,Mapping):return MappingProxyType({k:_freeze(v) for k,v in value.items()})
    if isinstance(value,(list,tuple)):return tuple(_freeze(v) for v in value)
    return value

def _nested_compatible(value,spec,*,element=False):
    """TypeScript's structural object compatibility, against pinned native nodes."""
    if not isinstance(value,Configuration):return True
    refs=spec.get('array_refs',[]) if element else spec.get('refs',[])
    refs=list(refs)+([spec['node']] if spec.get('node') else [])
    candidates=[SCHEMA['nodes'][r] for r in refs if r in SCHEMA['nodes'] and SCHEMA['nodes'][r].get('keys')]
    if not candidates:return True  # Native opaque/undeclared union: audit separately.
    actual={PUBLIC[value._name].get('mappings',{}).get(k,k).split('.')[0] for k in value._values if k not in PUBLIC[value._name]['targets']}
    return any(node.get('open') or node.get('native_index_signature') or set(actual)<=set(node['keys']) for node in candidates)


def _shape_matches(value,shapes,*,missing=False,depth=0):
    from .core import JS
    if depth>40:return False
    def match(shape):
        if 'unresolved' in shape:return True
        if shape.get('never'):return False
        if 'intersection' in shape:return all(_shape_matches(value,group,missing=missing,depth=depth+1) for group in shape['intersection'])
        if shape.get('kind')=='native_value':return _portable_native_value(value)
        if value is None:return missing or shape.get('kind')=='null'
        if 'literal' in shape:
            literal=shape['literal']
            return type(value) is type(literal) and value==literal or type(value) in (int,float) and type(literal) in (int,float) and value==literal
        kind=shape.get('kind')
        if kind=='host_object':return isinstance(value,JS)
        if kind=='integer':return type(value) in (int,float) and math.isfinite(value) and value==int(value) and value>=shape.get('minimum',-math.inf)
        if kind=='date':return isinstance(value,(date,datetime))
        if kind=='number':return type(value) in (int,float) and math.isfinite(value)
        if kind=='boolean':return type(value) is bool
        if kind=='string':return isinstance(value,str)
        if kind=='function':return isinstance(value,JS)
        if 'record' in shape:
            record_value=value.native() if isinstance(value,Configuration) else value
            return isinstance(record_value,Mapping) and ('keys' not in shape or set(record_value)<=set(shape['keys'])) and all(isinstance(k,str) and _shape_matches(v,shape['record'],missing=missing,depth=depth+1) for k,v in record_value.items())
        if 'array' in shape:
            return isinstance(value,(list,tuple)) and all(_shape_matches(v,shape['array'],missing=missing,depth=depth+1) for v in value)
        if 'tuple' in shape:
            if not isinstance(value,(list,tuple)):return False
            fields=shape['tuple'];minimum=sum(not f['optional'] and not f['rest'] for f in fields)
            if len(value)<minimum or len(value)>len(fields) and not any(f['rest'] for f in fields):return False
            for i,field in enumerate(fields):
                if field['rest']:return _shape_matches(list(value[i:]),field['shapes'],missing=missing,depth=depth+1)
                if i>=len(value):return field['optional']
                if not _shape_matches(value[i],field['shapes'],missing=missing,depth=depth+1):return False
            return True
        if 'node' in shape:
            node=SCHEMA['nodes'].get(shape['node'],{})
            actual=value.native() if isinstance(value,Configuration) else value
            if not isinstance(actual,Mapping):return False
            if not node.get('open') and not node.get('native_index_signature') and set(actual)-set(node.get('keys',{})):return False
            for key,v in actual.items():
                expected=node.get('keys',{}).get(key,{})
                nested=expected.get('accepted_shapes')
                if v is not None and nested and not _shape_matches(v,nested,missing=missing or key in ('data','source','coord'),depth=depth+1):return False
            return True
        return False
    return any(match(shape) for shape in shapes)


def _axis_role_class(native):
    from . import styles
    return getattr(styles,native[0].upper()+native[1:]+'Params')

def _axis_author_kind(value):
    """Choose ordinary, typed, or JS authoring for one native axis property."""
    from .core import JS
    if isinstance(value,JS):return 'js'
    if isinstance(value,Configuration) or isinstance(value,ComponentsParams):return 'params'
    if isinstance(value,(list,tuple)) and value and not isinstance(value,(str,bytes)):
        if all(isinstance(item,JS) for item in value):return 'js'
        if all(isinstance(item,Configuration) for item in value):return 'params'
    return 'ordinary'

def _axis_public_name(native,key,value=UNSET):
    """Public argument for a native key. Ordinary and typed fields can share it."""
    matches=[(label,field) for label,field in SCHEMA['public_api']['interface']['constructors'][native].items() if field.get('native')==key]
    if not matches:return key
    want=_axis_author_kind(value) if value is not UNSET else 'ordinary'
    if want=='params':
        items=list(value.items) if isinstance(value,ComponentsParams) else list(value) if isinstance(value,(list,tuple)) and not isinstance(value,Configuration) else [value]
        names={item._name for item in items if isinstance(item,Configuration)}
        for label,field in matches:
            if field['kind']=='params' and field.get('constructor') in names:return label
    for label,field in matches:
        if field['kind']==want:return label
    return matches[0][0]

def _axis_tokens(value):
    if isinstance(value,str):value=[value]
    elif isinstance(value,(list,tuple)):value=list(value)
    else:raise TypeError('AxisParams.axis requires axis types such as "y" or ["y", "y", "x"]')
    if not value:raise ValueError('AxisParams.axis requires at least one axis type')
    targets=SCHEMA['axis_targets']
    roles=[]
    for token in value:
        if not isinstance(token,str) or not token or token not in targets:raise ValueError('AxisParams.axis type must be one of '+', '.join(targets)+'; received '+repr(token))
        roles.append(targets[token])
    return roles

def _axis_missing(value):
    if value is None:return True
    if isinstance(value,float) and not math.isfinite(value):return True
    if isinstance(value,str) and value=='':return False
    return False

def _axis_vector(value):
    from .core import JS
    if isinstance(value,(str,bytes,Configuration,JS)):return False
    return isinstance(value,(list,tuple))

def _axis_accepts(role,props):
    """A value is native only when the role constructor keeps it as one value.

    A list of scalars can also be stored as a series per-target assignment.
    That storage is not a native array and must not count as a broadcast.
    """
    try:child=_axis_role_class(role)(**props)
    except (TypeError,ValueError):return False
    return not _has_assignments(child)

def _expand_axis(values):
    """Split one AxisParams call into role constructors.

    Repeated axis types number from zero. Scalars broadcast. A vector must
    have one entry per target. A native array stays one value unless every
    target is given its own array. Ambiguous values refuse.
    """
    if 'axis' not in values:raise ValueError('AxisParams.axis requires the axis types to configure, for example axis=["y", "y", "x"]')
    roles=_axis_tokens(values['axis']);n=len(roles)
    explicit=values.get('index',UNSET)
    if explicit is UNSET:indexes=[]
    else:
        if n==1 and type(explicit) is int and not isinstance(explicit,bool):indexes=[explicit]
        elif _axis_vector(explicit):
            if len(explicit)!=n or any(type(item) is not int or isinstance(item,bool) or item<0 for item in explicit):raise ValueError('AxisParams.index requires one zero-based integer per axis target')
            indexes=list(explicit)
        else:raise ValueError('AxisParams.index requires one zero-based integer per axis target')
        explicit=True
    if not indexes:
        counts={};indexes=[]
        for role in roles:
            indexes.append(counts.get(role,0));counts[role]=counts.get(role,0)+1
    seen=set()
    for role,index in zip(roles,indexes):
        if (role,index) in seen:raise ValueError('duplicate '+role+' index '+str(index))
        seen.add((role,index))
    supplied={k:v for k,v in values.items() if k not in ('axis','index')}
    id_values=supplied.get('id',UNSET)
    if id_values is not UNSET:
        ids=list(id_values) if _axis_vector(id_values) else [id_values]*n
        if len(ids)!=n or any(not isinstance(item,str) or not item for item in ids):raise ValueError('AxisParams.id requires one nonempty id per axis when any id is supplied')
        if len(set(ids))!=len(ids):raise ValueError('AxisParams.id values must be unique')
    assigned=[{} for _ in roles]
    for key,value in supplied.items():
        public=_axis_public_name(roles[0],key,value)
        if isinstance(value,perTarget):
            items=value.values
            if isinstance(items,Mapping):raise ValueError('AxisParams.'+public+' perTarget values are positional, one complete value per axis target')
            items=list(items)
            if len(items)!=n or any(_axis_missing(item) for item in items):raise ValueError('AxisParams.'+public+' perTarget requires one value per axis target, with no missing values')
            for role,index,item,bucket in zip(roles,indexes,items,assigned):
                if not _axis_accepts(role,{_axis_public_name(role,key,item):item,'index':index}):raise ValueError('AxisParams.'+public+' is not valid for every targeted axis')
                bucket[key]=item
            continue
        # A single None clears that property on every target. A missing element does not.
        if _axis_vector(value):
            if any(_axis_missing(item) for item in value):raise ValueError('AxisParams.'+public+' contains a missing value. Omission leaves a property unchanged.')
        elif value is None:
            for bucket in assigned:bucket[key]=None
            continue
        elif _axis_missing(value):raise ValueError('AxisParams.'+public+' is missing. Omission leaves a property unchanged.')
        per_axis=False;broadcast=False
        if _axis_vector(value):
            if any(_axis_missing(item) for item in value):raise ValueError('AxisParams.'+public+' contains a missing value')
            if len(value)==n:per_axis=all(_axis_accepts(role,{_axis_public_name(role,key,item):item, 'index':index}) for role,index,item in zip(roles,indexes,value))
            broadcast=all(_axis_accepts(role,{_axis_public_name(role,key,value):value, 'index':index}) for role,index in zip(roles,indexes))
            if per_axis and broadcast:raise ValueError('AxisParams.'+public+' is ambiguous between one native array and one value per axis. Pass one array to broadcast it, or perTarget(values=...) with one value per axis.')
            if not per_axis and not broadcast:raise ValueError('AxisParams.'+public+' does not match '+str(n)+' axis targets, and it is not one native value for every targeted axis')
        else:
            broadcast=all(_axis_accepts(role,{_axis_public_name(role,key,value):value, 'index':index}) for role,index in zip(roles,indexes))
            if not broadcast:raise ValueError('AxisParams.'+public+' is not valid for every targeted axis')
        if per_axis:
            for bucket,item in zip(assigned,value):bucket[key]=item
        else:
            for bucket in assigned:bucket[key]=value
    grouped={}
    for role,index,props in zip(roles,indexes,assigned):
        public={_axis_public_name(role,key,item):item for key,item in props.items()}
        public['index']=index
        child=_axis_role_class(role)(**public)
        slot=grouped.get(role)
        if slot is None:grouped[role]=child
        elif isinstance(slot,list):slot.append(child)
        else:grouped[role]=[slot,child]
    return grouped

def _configuration(name,values):
    from .core import JS
    rec=PUBLIC[name];out={}
    if name=='axis':
        return _expand_axis(values)
    if name=='series' and values.get('type',UNSET) not in (UNSET,None):
        kind=values['type'];node=SCHEMA['series_types'].get(kind) if isinstance(kind,str) else None
        if node is None:raise ValueError('series type is not an installed native series')
        bad={k for k,v in values.items() if v is not UNSET}-set(SCHEMA['nodes'][node]['keys'])-set(rec['targets'])
        if bad:raise ValueError('series type '+kind+' properties not applicable: '+','.join(sorted(bad)))
        rec=dict(rec,properties=SCHEMA['nodes'][node]['keys'])
    for public_key,value in values.items():
        if value is UNSET:continue
        key=public_key[:-1] if public_key.endswith('_') and keyword.iskeyword(public_key[:-1]) else public_key
        if key in rec['targets']:
            if key=='target' and name=='series' and isinstance(value,(list,tuple)):
                if not value or any(not isinstance(x,str) or not x for x in value) or len(set(value))!=len(value):raise ValueError('series targets must be nonempty distinct exact identities')
            elif key in ('target','axis') and (not isinstance(value,str) or not value):raise ValueError(name+'.'+key+' requires a nonempty target')
            if key=='index' and (type(value) is not int or value<0):raise ValueError('axis.index is a zero-based nonnegative integer')
        elif key in rec.get('components',{}):
            if value is not None and (not isinstance(value,Configuration) or value._name!=key):raise TypeError(name+'.'+key+' requires a typed '+key+' value')
        else:
            if key not in rec['properties']:raise TypeError('Unknown '+name+' property '+key)
            if value is not None:
                spec=rec['properties'][key];kinds=_kinds(spec)
                assignment=_assignment(value,spec,key)
                if assignment is not None:
                    candidates=assignment.values.values() if isinstance(assignment.values,Mapping) else assignment.values
                    for candidate in candidates:_configuration(name,{key:candidate})
                    out[key]=assignment
                    continue
                if isinstance(value,Configuration) and _has_assignments(value):
                    if not _nested_compatible(value,spec):raise TypeError(name+'.'+key+' requires a structurally compatible native configuration')
                    out[key]=value
                    continue
                nested=value.values() if isinstance(value,Mapping) else value if isinstance(value,(list,tuple)) else [value]
                nested_spec=dict(spec,refs=[spec['object_values_ref']]) if spec.get('object_values_ref') and isinstance(value,Mapping) else spec
                if any(not _nested_compatible(v,nested_spec,element=isinstance(value,(list,tuple))) for v in nested):raise TypeError(name+'.'+key+' requires a structurally compatible native configuration')
                actual='date' if isinstance(value,(date,datetime)) else 'boolean' if type(value) is bool else 'number' if isinstance(value,(int,float)) else 'string' if isinstance(value,str) else 'object' if isinstance(value,Configuration) else 'array' if isinstance(value,(list,tuple)) else 'function' if isinstance(value,JS) else 'other'
                if isinstance(value,Mapping):
                    if not any('record' in x or x.get('kind')=='native_value' and key in ('data','source','value') for x in spec.get('accepted_shapes',[])) and not all(isinstance(v,Configuration) for v in value.values()):raise TypeError(name+'.'+key+' requires typed nested values, not an opaque dictionary')
                    actual='object'
                domains=spec.get('value_domains',{})
                if domains and not spec.get('any') and actual not in domains:raise TypeError(name+'.'+key+' native declared types: '+', '.join(sorted(domains)))
                if actual=='array' and key not in ('data','source','encode','dimensions') and any(isinstance(x,Mapping) and not isinstance(x,Configuration) for x in value):raise TypeError(name+'.'+key+' requires typed nested object constructors')
                if not spec.get('any') and kinds and actual not in kinds:raise TypeError(name+'.'+key+' expects '+', '.join(sorted(kinds)))
                domain=spec.get('value_domains',{}).get(actual)
                if domain is not None and value not in domain:
                    alternatives=['a finite number' if k=='number' else ('a '+k+' value' if values is None else repr(values)) for k,values in sorted(spec.get('value_domains',{}).items())]
                    raise ValueError(name+'.'+key+' native accepted values: '+' or '.join(alternatives))
                if spec.get('accepted_shapes') and not _shape_matches(value,spec['accepted_shapes'],missing=key in ('data','source','coord')):raise ValueError(name+'.'+key+' violates native union/array/tuple element types')
                if actual=='number' and not math.isfinite(value):raise ValueError(name+'.'+key+' must be finite')
                if key=='opacity' and actual=='number' and not 0<=value<=1:raise ValueError(name+'.opacity must be in [0,1]')
        out[key]=_freeze(value)
    return out

# Ordinary public values deliberately exclude configuration and executable JS.
OrdinaryValue: TypeAlias = Union[None,bool,int,float,str,date,datetime,Sequence["OrdinaryValue"],Mapping[str,"OrdinaryValue"]]
