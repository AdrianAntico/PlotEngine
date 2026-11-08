"""Typed host presentation configuration; resolves into the existing Display engine."""
from dataclasses import dataclass
from typing import Literal, Sequence
from math import isfinite
from ._configuration import ComponentsParams
from copy import deepcopy

def _number(value, name, low, high=2000):
    if type(value) not in (int,float) or not isfinite(value) or not low<=value<=high:
        raise ValueError('DisplayParams.'+name+' requires finite pixels in '+str(low)+'..'+str(high))

@dataclass(frozen=True)
class DisplayBreakpointParams:
    """A maximum container width and complete panel-id row diagram."""
    max_width: int
    layout: Sequence[str]
    def __post_init__(self):
        if type(self.max_width) is not int or not 240<=self.max_width<=10000:raise ValueError('DisplayBreakpointParams.max_width requires an integer in 240..10000')
        _rows(self.layout)
        object.__setattr__(self,'layout',tuple(self.layout))

@dataclass(frozen=True)
class DisplayAspectParams:
    """A stable panel id and positive width/height ratio; never rescales data."""
    id: str
    ratio: float
    def __post_init__(self):
        import re
        if not isinstance(self.id,str) or not re.fullmatch(r'[A-Za-z][A-Za-z0-9_-]*',self.id):raise ValueError('DisplayAspectParams.id requires a letter-led panel id')
        if type(self.ratio) not in (int,float) or not isfinite(self.ratio) or self.ratio<=0:raise ValueError('DisplayAspectParams.ratio must be positive and finite')

def _rows(rows):
    if not isinstance(rows,(list,tuple)) or not rows or any(not isinstance(x,str) or not x.strip() for x in rows):raise ValueError('DisplayParams.layout requires nonempty panel-id row strings')

def _collection(value, cls, name):
    if value is None:return []
    if isinstance(value,cls):return [value]
    if not isinstance(value,ComponentsParams) or any(not isinstance(x,cls) for x in value.items):raise TypeError('DisplayParams.'+name+' requires '+cls.__name__+' values')
    return list(value.items)

@dataclass(frozen=True, kw_only=True)
class DisplayParams:
    """Configure grouped charts using the existing display lifecycle.

    type: single (grouped series), grid (independent panels), tabs, or sections.
    layout: rectangular row strings using stable group/panel ids; dot is empty.
    breakpoints: DisplayBreakpointParams values; aspects: DisplayAspectParams values.
    Grid-only fields refuse on other modes. Omission inherits existing defaults.
    Observations, identity links and analytical operations are never inferred.
    """
    type: Literal['single','grid','tabs','sections']='single'
    columns: int | None=None
    layout: Sequence[str] | None=None
    widths: Sequence[float] | None=None
    breakpoints: DisplayBreakpointParams | ComponentsParams | None=None
    ids: Sequence[str] | None=None
    gap: float | None=None
    min_column: float | None=None
    row_height: float | None=None
    aspects: DisplayAspectParams | ComponentsParams | None=None
    height: float | str | None=None
    label: str | None=None

    def __post_init__(self):
        if self.type not in ('single','grid','tabs','sections'):raise ValueError('DisplayParams.type is single, grid, tabs, or sections')
        spatial=('columns','layout','widths','breakpoints','ids','gap','min_column','row_height','aspects')
        if self.type!='grid' and any(getattr(self,k) is not None for k in spatial):raise ValueError('DisplayParams spatial fields require type=grid')
        if self.type=='single' and (self.height is not None or self.label is not None):raise ValueError('DisplayParams single has no panel height or label')
        if self.label is not None and (self.type!='tabs' or not isinstance(self.label,str) or not self.label.strip()):raise ValueError('DisplayParams.label is a nonempty tab-strip label for type=tabs')
        if self.columns is not None and (type(self.columns) is not int or not 1<=self.columns<=100):raise ValueError('DisplayParams.columns requires an integer in 1..100')
        for k,low in [('gap',0),('min_column',100),('row_height',100)]:
            if getattr(self,k) is not None:_number(getattr(self,k),k,low)
        if self.layout is not None:_rows(self.layout)
        if self.widths is not None and (not isinstance(self.widths,(list,tuple)) or not self.widths or any(type(x) not in (int,float) or not isfinite(x) or x<=0 for x in self.widths)):raise ValueError('DisplayParams.widths requires positive finite weights')
        if self.height is not None:
            import re
            if isinstance(self.height,str):
                if self.height!='auto' and not re.fullmatch(r'[0-9]+(?:\.[0-9]+)?px',self.height):raise ValueError('DisplayParams.height requires auto, positive pixels, or a px string')
                if self.height!='auto' and float(self.height[:-2])<=0:raise ValueError('DisplayParams.height must be positive')
            else:_number(self.height,'height',1,100000)
        if self.ids is not None and not isinstance(self.ids,(list,tuple)):raise ValueError('DisplayParams.ids requires a sequence of panel ids')
        for k in ('layout','widths','ids'):
            v=getattr(self,k)
            if v is not None:object.__setattr__(self,k,tuple(v))
        bp=_collection(self.breakpoints,DisplayBreakpointParams,'breakpoints');ap=_collection(self.aspects,DisplayAspectParams,'aspects')
        if len({b.max_width for b in bp})!=len(bp):raise ValueError('Duplicate DisplayParams breakpoint width')
        if len({a.id for a in ap})!=len(ap):raise ValueError('Duplicate DisplayParams aspect id')
        if self.breakpoints is not None:object.__setattr__(self,'breakpoints',tuple(bp))
        if self.aspects is not None:object.__setattr__(self,'aspects',tuple(ap))
        if self.ids is not None:
            import re
            if not self.ids or any(not isinstance(x,str) or not re.fullmatch(r'[A-Za-z][A-Za-z0-9_-]*',x) for x in self.ids) or len(set(self.ids))!=len(self.ids):raise ValueError('DisplayParams.ids requires unique letter-led ids')

    def _resolve(self):
        out={k:deepcopy(getattr(self,k)) for k in self.__dataclass_fields__ if getattr(self,k) is not None}
        if self.breakpoints is not None:out['breakpoints']={str(b.max_width):list(b.layout) for b in self.breakpoints}
        if self.aspects is not None:out['aspects']={a.id:a.ratio for a in self.aspects}
        return out

def _display_value(value):
    if value is None:return None
    if not isinstance(value,DisplayParams):raise TypeError('DisplayParams requires DisplayParams(...), not a string or anonymous mapping')
    return 'single' if value.type=='single' else value._resolve()

def _layout_collection_value(value,name):
    cls=DisplayBreakpointParams if name=='breakpoints' else DisplayAspectParams
    values=_collection(value,cls,name)
    keys=[v.max_width if name=='breakpoints' else v.id for v in values]
    if len(set(keys))!=len(keys):raise ValueError('Duplicate layout '+name+' key')
    return {str(v.max_width):list(v.layout) for v in values} if name=='breakpoints' else {v.id:v.ratio for v in values}
