"""Explicit presentation-column bindings; existing guide compiler remains authoritative."""
from dataclasses import dataclass
from typing import Sequence
@dataclass(frozen=True,kw_only=True)
class GuideParams:
    """GuideParams binds the first supplied row per state: heading/text columns, xlim/ylim column pairs,
    point=(x column,y column,text column). Arrays name supplied columns only.
    No estimate, interpolation, missing-value replacement or new state authority.
    """
    heading: str | None=None
    text: str | None=None
    xlim: Sequence[str] | None=None
    ylim: Sequence[str] | None=None
    point: Sequence[str] | None=None
    def __post_init__(self):
        if all(getattr(self,k) is None for k in self.__dataclass_fields__):raise ValueError('GuideParams requires at least one supplied role')
        for k in self.__dataclass_fields__:
            v=getattr(self,k)
            if v is None:continue
            if k in ('heading','text'):
                if not isinstance(v,str) or not v:raise ValueError('GuideParams text roles name one column')
            else:
                if not isinstance(v,(list,tuple)) or len(v)!=(3 if k=='point' else 2) or any(not isinstance(n,str) or not n for n in v):raise ValueError('GuideParams limits/point require exact supplied column tuples')
                object.__setattr__(self,k,tuple(v))
def _guide_value(value):
    if value is None:return None
    if not isinstance(value,GuideParams):raise TypeError('GuideParams requires GuideParams(...), not an anonymous mapping')
    return {k:list(v) if isinstance(v,tuple) else v for k in value.__dataclass_fields__ if (v:=getattr(value,k)) is not None}
