"""Immutable typed projections of the existing pinned configuration authority."""
from __future__ import annotations
from collections.abc import Mapping
from types import MappingProxyType
from importlib.resources import files
import json,math,keyword
class _Unset:
    def __repr__(self):return 'UNSET'
UNSET=_Unset()
SCHEMA=json.loads(files('plotengine.assets').joinpath('echarts-option-6.1.0.json').read_text(encoding='utf-8'))
PUBLIC=SCHEMA['public_api']['constructors']
class Configuration:
    __slots__=('_name','_values')
    def _initialize(self,name,values):
        object.__setattr__(self,'_name',name)
        object.__setattr__(self,'_values',MappingProxyType(_configuration(name,values)))
    def __setattr__(self,name,value):raise TypeError('PlotEngine configuration values are immutable')
    def __repr__(self):return self._name+'('+', '.join(k+'='+repr(v) for k,v in self._values.items())+')'
    def native(self):
        rec=PUBLIC[self._name];out={}
        for k,v in self._values.items():
            if k in rec['targets']:continue
            path=rec.get('mappings',{}).get(k,rec.get('components',{}).get(k,k)).split('.')
            dest=out
            for part in path[:-1]:dest=dest.setdefault(part,{})
            if len(path)>1:dest.setdefault(path[-1],_native(v))
            else:dest[path[-1]]=_native(v)
        return out

def _native(value):
    if isinstance(value,Configuration):return value.native()
    if isinstance(value,(list,tuple)):return [_native(x) for x in value]
    if isinstance(value,Mapping):return {k:_native(v) for k,v in value.items()}
    return value

def _kinds(spec):
    kinds=set(spec.get('kinds',[]))
    if spec.get('array') or spec.get('nested'):kinds.add('array')
    for ref in spec.get('refs',[]):
        node=SCHEMA['nodes'].get(ref,{})
        kinds.update(node.get('primitives',[]))
        if node.get('keys'):kinds.add('object')
        if node.get('array') or node.get('nested'):kinds.add('array')
    if spec.get('node'):kinds.add('object')
    return kinds

def _configuration(name,values):
    rec=PUBLIC[name];out={}
    for public_key,value in values.items():
        if value is UNSET:continue
        key=public_key[:-1] if public_key.endswith('_') and keyword.iskeyword(public_key[:-1]) else public_key
        if key in rec['targets']:
            if key in ('series','axis') and (not isinstance(value,str) or not value):raise ValueError(name+'.'+key+' requires a nonempty target')
            if key=='index' and (type(value) is not int or value<0):raise ValueError('AxisStyle.index is a zero-based nonnegative integer')
        elif key in rec.get('components',{}):
            if not isinstance(value,Configuration):raise TypeError(name+'.'+key+' requires a typed '+key+' value')
        else:
            if key not in rec['properties']:raise TypeError('Unknown '+name+' property '+key)
            if value is not None:
                spec=rec['properties'][key];kinds=_kinds(spec)
                actual='boolean' if type(value) is bool else 'number' if isinstance(value,(int,float)) else 'string' if isinstance(value,str) else 'object' if isinstance(value,Configuration) else 'array' if isinstance(value,(list,tuple)) else 'function' if callable(value) else 'other'
                if isinstance(value,Mapping):
                    if not all(isinstance(v,Configuration) for v in value.values()):raise TypeError(name+'.'+key+' requires typed nested values, not an opaque dictionary')
                    actual='object'
                if not spec.get('any') and kinds and actual not in kinds:raise TypeError(name+'.'+key+' expects '+', '.join(sorted(kinds)))
                if actual=='number' and not math.isfinite(value):raise ValueError(name+'.'+key+' must be finite')
                if key=='opacity' and actual=='number' and not 0<=value<=1:raise ValueError(name+'.opacity must be in [0,1]')
                if name.endswith('LineStyle') and key=='type' and isinstance(value,str) and value not in ('solid','dashed','dotted'):raise ValueError(name+'.type requires solid, dashed, dotted or numeric dash lengths')
        out[key]=value
    if name=='SeriesStyle' and 'series' not in out:raise ValueError('SeriesStyle requires an exact id or unambiguous name')
    return out
