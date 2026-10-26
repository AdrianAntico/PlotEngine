"""Native semantic presentation; native ECharts overrides win."""
from __future__ import annotations
from copy import deepcopy
import colorsys
import json
from pathlib import Path
from typing import Any
from ._data import VIError

PALETTE = ['#2563eb','#f59e0b','#10b981','#ef4444','#8b5cf6','#06b6d4']

def merge(base: dict, patch: dict) -> dict:
    out = dict(base)
    for k, v in patch.items():
        if k in ('__proto__','constructor','prototype'):
            raise VIError('VI_NATIVE: unsafe object key')
        out[k] = merge(out[k], v) if isinstance(out.get(k), dict) and isinstance(v, dict) else deepcopy(v)
    return out

def design(*, mode: str = 'light', style: str = 'professional', colors: list[str] | str | None = None,
           harmony: str = 'contrasting', font_family: str = 'Arial, sans-serif', font_size: int = 14,
           presentation: str = 'flat', native: dict | None = None) -> dict:
    if mode not in ('light','dark') or style not in ('minimal','professional','scientific','presentation'):
        raise VIError('VI_DESIGN: unsupported mode/style')
    if presentation not in ('flat','gradient'):
        raise VIError('VI_DESIGN: presentation is flat or gradient')
    palette = [colors] if isinstance(colors, str) else list(colors or PALETTE)
    if not palette: raise VIError('VI_DESIGN: nonempty colors required')
    if harmony not in ('monochromatic','analogous','complementary','contrasting'):
        raise VIError('VI_DESIGN: unknown harmony')
    if colors and harmony != 'contrasting':
        c = palette[0].lstrip('#')
        if len(c) != 6: raise VIError('VI_DESIGN: harmony requires a #RRGGBB seed')
        h,l,s = colorsys.rgb_to_hls(*(int(c[i:i+2],16)/255 for i in (0,2,4)))
        offsets = {'monochromatic':[0]*5,'analogous':[-.12,-.06,0,.06,.12],'complementary':[0,.5,.02,.52,.04]}[harmony]
        palette = ['#%02x%02x%02x' % tuple(round(v*255) for v in colorsys.hls_to_rgb((h+d)%1, (.25+.13*i) if harmony=='monochromatic' else l, s)) for i,d in enumerate(offsets)]
    return dict(mode=mode,style=style,colors=palette,harmony=harmony,font_family=font_family,
                font_size=font_size,presentation=presentation,native=deepcopy(native or {}))

def design_option(value: dict | None) -> dict:
    d = design(**value) if value else design(); dark = d['mode']=='dark'
    ink = '#e5edf9' if dark else '#27364b'; paper = '#111827' if dark else '#ffffff'
    axis = dict(axisLabel=dict(color=ink),nameTextStyle=dict(color=ink),axisLine=dict(lineStyle=dict(color='#64748b')),
                splitLine=dict(show=d['style']!='minimal',lineStyle=dict(color='#334155' if dark else '#e2e8f0')))
    option = dict(color=d['colors'],backgroundColor=paper,textStyle=dict(color=ink,fontFamily=d['font_family'],fontSize=d['font_size']),
                  title=dict(textStyle=dict(color=ink)),legend=dict(textStyle=dict(color=ink)),tooltip=dict(backgroundColor=paper,textStyle=dict(color=ink)),
                  xAxis=deepcopy(axis),yAxis=deepcopy(axis))
    if d['presentation']=='gradient':
        option['color'] = [dict(type='linear',x=0,y=0,x2=0,y2=1,colorStops=[dict(offset=0,color=c),dict(offset=1,color=paper)]) for c in d['colors']]
    return merge(option,d['native'])

class DesignRegistry:
    def __init__(self, entries: dict | None = None): self._entries = deepcopy(entries or {})
    def register(self, name: str, value: dict | None = None, **settings: Any) -> 'DesignRegistry':
        if not name: raise VIError('VI_DESIGN: name required')
        out = DesignRegistry(self._entries); out._entries[name] = design(**(value or settings)); return out
    def get(self, name: str) -> dict:
        if name not in self._entries: raise VIError(f'VI_DESIGN: unknown registered name {name!r}')
        return deepcopy(self._entries[name])
    def export(self, path: str | Path) -> None:
        Path(path).write_text(json.dumps(self._entries,indent=2),encoding='utf-8')
    @classmethod
    def open(cls, path: str | Path) -> 'DesignRegistry':
        entries=json.loads(Path(path).read_text(encoding='utf-8'))
        return cls({k:design(**v) for k,v in entries.items()})
