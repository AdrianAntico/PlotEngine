"""Normalize explicit public Params/JS arguments into the existing native compiler.

No observations are traversed here: model/domain arguments pass through unchanged.
"""
from collections.abc import Mapping
from ._configuration import Configuration,ComponentsParams,NamedComponentsParams,SCHEMA,UNSET,perTarget,_native
from .core import JS

def _contains(value,types):
    if isinstance(value,types):return True
    if isinstance(value,perTarget):return _contains(value.values,types)
    if isinstance(value,Mapping):return any(_contains(v,types) for v in value.values())
    return isinstance(value,(list,tuple)) and any(_contains(v,types) for v in value)

def _typed(value,name,field):
    if value is None:return True
    if isinstance(value,Configuration):
        if value._name != name:
            return False
        group = value._values.get('__collection')
        if isinstance(group, NamedComponentsParams):
            return field.get('record', False)
        if isinstance(group, ComponentsParams):
            return field.get('array') or field.get('collection') == 'ComponentsParams'
        return True
    if isinstance(value,perTarget):return all(_typed(v,name,field) for v in (value.values.values() if isinstance(value.values,Mapping) else value.values))
    return False

def _expand_marks(config):
    """Infer count only from positional assignments, never from native data arrays."""
    from ._configuration import _resolve_target

    def lengths(node):
        for child in node._values.values():
            if isinstance(child, perTarget):
                if isinstance(child.values, Mapping):
                    raise ValueError("Repeated marks require positional columns, not named targets")
                yield len(child.values)
            elif isinstance(child, Configuration):
                yield from lengths(child)

    sizes = set(lengths(config))
    if not sizes:
        return config
    if len(sizes) != 1:
        raise ValueError("Repeated mark columns must have equal lengths")
    indices = range(sizes.pop())
    return list(ComponentsParams(items=[_resolve_target(config, indices, i) for i in indices]).items)


def _lower_typed(value):
    if isinstance(value,perTarget):
        source=value.values
        return perTarget({k:_lower_typed(v) for k,v in source.items()} if isinstance(source,Mapping) else [_lower_typed(v) for v in source])
    if isinstance(value,Configuration) and '__collection' in value._values:
        value = value._values['__collection']
    if isinstance(value,NamedComponentsParams):return dict(zip(value.names,value.items))
    if isinstance(value,ComponentsParams):return list(value.items)
    if isinstance(value,Configuration) and value._name=='dataZoom':return list(value._values['__parts'])
    return value

def _javascript(value):
    if value is None or isinstance(value,JS):return True
    if isinstance(value,perTarget):return _javascript(value.values)
    if isinstance(value,Mapping):return all(_javascript(v) for v in value.values())
    return isinstance(value,(list,tuple)) and all(_javascript(v) for v in value)

def _config(name,fields):
    obj=Configuration();obj._initialize(name,fields);return obj

def _public_values(operation,values):
    kind,name=operation.split(':',1)
    interface=SCHEMA['public_api']['interface']['constructors' if kind=='config' else 'operations'][name]
    if kind == 'config':
        for key, cls in (('ComponentsParams', ComponentsParams), ('NamedComponentsParams', NamedComponentsParams)):
            group = values.get(key, UNSET)
            if group is UNSET:
                continue
            if key not in interface or not isinstance(group, cls):
                raise TypeError(f'{key} requires {key}(...)')
            if any(k != key and v is not UNSET for k,v in values.items()):
                raise TypeError(f'Supply {key} alone, without individual settings')
            if any(not isinstance(x,Configuration) or x._name != name or '__collection' in x._values for x in group.items):
                raise TypeError(f'{key} requires matching individual {name[0].upper()+name[1:]}Params values')
            return {'__collection': group}
    out={};assigned={};presentation={};shortcut=UNSET
    for key,value in values.items():
        if value is UNSET:continue
        public=key[:-1] if key.endswith('_') and key[:-1] in interface else key
        field=interface.get(public)
        if field is None:raise TypeError('Unknown public '+name+' argument '+key)
        native=field['native'];mode=field['kind']
        if mode=='display':
            from .display_params import _display_value
            out[native]=_display_value(value);continue
        if mode=='guide':
            from .guide_params import _guide_value
            out[native]=_guide_value(value);continue
        if mode=='model':
            if native in ('breakpoints','aspects'):
                from .display_params import _layout_collection_value
                value=_layout_collection_value(value,native)
            out[native]=value;continue
        if mode=='title':
            if value is not None and not isinstance(value,str):raise TypeError('title requires a string; use TitleParams for typed configuration')
            shortcut=value;continue
        if kind=='config' and name=='axis' and mode=='params' and isinstance(value,(list,tuple)) and not isinstance(value,ComponentsParams):
            ctor=field['constructor']
            if not value or any(not isinstance(item,Configuration) or '__collection' in item._values or item._name!=ctor for item in value):raise TypeError(public+' requires one '+public+' value per axis')
            out[native]=list(value);assigned[native]=public;continue
        if mode=='params' and not _typed(value,field['constructor'],field):raise TypeError(public+' requires matching '+public+' values with its declared cardinality')
        # The axis router forwards public values to the concrete role constructor.
        if mode=='params' and name!='axis':
            value=_lower_typed(value)
            if field.get('array') and isinstance(value, Configuration):
                # Targeted edits belong to the chart's identity resolver. Only
                # native construction creates new series from aligned columns.
                ctor = field['constructor']
                if (ctor in ('graphic', 'links', 'edges', 'colorStops', 'visualMap')
                        or (ctor == 'data' and name in ('markLine', 'markPoint', 'markArea'))
                        or (ctor == 'series' and name == 'NativeChart' and 'target' not in value._values)):
                    value = _expand_marks(value)
                if ctor == 'data' and name in ('markLine', 'markPoint', 'markArea') and isinstance(value, Configuration):
                    value = [value]
        if mode=='js' and not _javascript(value):raise TypeError(public+' requires JS(...); callback trust is still required')
        if mode=='ordinary' and isinstance(value,Mapping) and any(f.get('kind')=='params' and f['native']==native for f in interface.values()) and native not in ('data','source','value','dimensions','encode'):
            shapes=SCHEMA['public_api']['constructors'].get(name,{}).get('properties',{}).get(native,{}).get('accepted_shapes') or []
            # A declared record (magicType title keys, icon maps) is ordinary data.
            # A mapping with no record shape is a configuration object and stays refused.
            if not any(isinstance(shape,Mapping) and 'record' in shape for shape in shapes):raise TypeError(public+' configuration objects require its named Params constructor')
        if mode=='ordinary' and _contains(value,(Configuration,ComponentsParams,JS)):raise TypeError(public+' is an ordinary value; use its Params or JS argument')
        if native in assigned:raise ValueError(assigned[native]+' and '+public+' are mutually exclusive')
        assigned[native]=public
        if field.get('role_collision'):presentation[native]=value
        else:out[native]=value
    if shortcut is not UNSET:
        existing=out.get('title',UNSET)
        if existing is UNSET:out['title']=None if shortcut is None else _config('title',{'text':shortcut})
        elif shortcut is None or existing is None:
            if shortcut is not None or existing is not None:raise ValueError('title clear conflicts with TitleParams')
        elif not isinstance(existing,Configuration):raise ValueError('title shortcut cannot compose with a TitleParams collection')
        else:
            fields=dict(existing._values)
            if 'text' in fields and fields['text']!=shortcut:raise ValueError('title conflicts with TitleParams.text')
            fields['text']=shortcut;out['title']=_config('title',fields)
    if presentation:out['_params_presentation']=presentation
    return out
