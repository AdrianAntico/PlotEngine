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
           harmony: str = 'preferred', font_family: str = 'Arial, sans-serif', font_size: int = 14,
           fill: str = 'flat', contrast: str = 'standard', spacing: str = 'normal', labels: str = 'auto', interaction: str = 'interactive', presentation: str | None = None, native: dict | None = None) -> dict:
    if mode not in ('light','dark') or style not in ('minimal','professional','scientific','presentation'):
        raise VIError('VI_DESIGN: unsupported mode/style')
    fill=presentation if presentation is not None else fill
    if fill not in ('flat','gradient'):
        raise VIError('VI_DESIGN: presentation is flat or gradient')
    palette = [colors] if isinstance(colors, str) else list(colors or PALETTE)
    if not palette: raise VIError('VI_DESIGN: nonempty colors required')
    if harmony not in ('preferred','monochromatic','analogous','complementary','contrasting'):
        raise VIError('VI_DESIGN: unknown harmony')
    if colors and harmony not in ('preferred','contrasting'):
        c = palette[0].lstrip('#')
        if len(c) != 6: raise VIError('VI_DESIGN: harmony requires a #RRGGBB seed')
        h,l,s = colorsys.rgb_to_hls(*(int(c[i:i+2],16)/255 for i in (0,2,4)))
        offsets = {'monochromatic':[0]*5,'analogous':[-.12,-.06,0,.06,.12],'complementary':[0,.5,.02,.52,.04]}[harmony]
        palette = ['#%02x%02x%02x' % tuple(round(v*255) for v in colorsys.hls_to_rgb((h+d)%1, (.25+.13*i) if harmony=='monochromatic' else l, s)) for i,d in enumerate(offsets)]
    return dict(mode=mode,style=style,colors=palette,harmony=harmony,font_family=font_family or 'Arial, sans-serif',
                font_size=font_size or 14,fill=fill,contrast=contrast,spacing=spacing,labels=labels,interaction=interaction,native=deepcopy(native or {}))

def design_option(value: dict | None) -> dict:
    d = design(**value) if value else design(); dark = d['mode']=='dark'
    ink = '#e5edf9' if dark else '#27364b'; paper = '#111827' if dark else '#ffffff'
    axis = dict(axisLabel=dict(color=ink),nameTextStyle=dict(color=ink),axisLine=dict(lineStyle=dict(color='#64748b')),
                splitLine=dict(show=d['style']!='minimal',lineStyle=dict(color='#334155' if dark else '#e2e8f0')))
    option = dict(color=d['colors'],backgroundColor=paper,textStyle=dict(color=ink,fontFamily=d['font_family'],fontSize=d['font_size']),
                  title=dict(textStyle=dict(color=ink)),legend=dict(textStyle=dict(color=ink)),tooltip=dict(backgroundColor=paper,textStyle=dict(color=ink)),
                  xAxis=deepcopy(axis),yAxis=deepcopy(axis))
    if d['contrast'] not in ('standard','high') or d['spacing'] not in ('normal','compact','roomy') or d['labels'] not in ('auto','none','all') or d['interaction'] not in ('interactive','quiet'):raise VIError('VI_DESIGN: unsupported semantic preference')
    if d['contrast']=='high':option['textStyle']['color']='#ffffff' if dark else '#000000'
    if d['spacing']!='normal':option['grid']={k:(35 if d['spacing']=='compact' else 90) for k in ('top','right','bottom','left')}
    if d['interaction']=='quiet':option['tooltip']['show']=False;option['dataZoom']=[]
    if d['fill']=='gradient':
        option['color'] = [dict(type='linear',x=0,y=0,x2=0,y2=1,colorStops=[dict(offset=0,color=c),dict(offset=1,color=paper)]) for c in d['colors']]
    return merge(option,d['native'])

class DesignRegistry:
    """The existing visualizationintelligence.designs 1.0 portable contract."""
    def __init__(self, entries: dict | None = None):
        entries=deepcopy(entries or {})
        try:json.dumps(entries,allow_nan=False)
        except (TypeError,ValueError) as e:raise VIError('VI_DESIGN: registry definitions require finite portable JSON; put callbacks in chart native options') from e
        if 'contract' in entries:
            if entries['contract']!='visualizationintelligence.designs' or entries.get('version')!='1.0':raise VIError('VI_DESIGN: unsupported registry contract')
            records=entries.get('entries') or {}
        else:
            records={k:dict(name=k,kind='preset',version='1.0',settings={a:b for a,b in v.items() if a!='native'},native=v.get('native',{})) for k,v in entries.items()}
        self._records={};self._entries={}
        for name,record in records.items():
            if record.get('name')!=name or record.get('kind') not in ('theme','style','preset','project','user') or not isinstance(record.get('version'),str):raise VIError('VI_DESIGN: malformed registry entry')
            value=dict(record.get('settings') or {});value['native']=merge(value.get('native') or {},record.get('native') or {})
            self._entries[name]=design(**value);self._records[name]=deepcopy(record)
    def register(self,name: str,value: dict | None=None,*,kind: str='preset',version: str='1.0',replace: bool=False,native: dict | None=None,**settings: Any) -> 'DesignRegistry':
        if not name or kind not in ('theme','style','preset','project','user') or not version:raise VIError('VI_DESIGN: valid name/kind/version required')
        if name in self._records and not replace:raise VIError('VI_DESIGN: name exists; use replace=True explicitly')
        value=design(**(value or settings));extension=merge(value.pop('native'),native or {})
        payload=self.to_dict();payload['entries'][name]=dict(name=name,kind=kind,version=version,settings=value,native=extension)
        return DesignRegistry(payload)
    def get(self,name: str) -> dict:
        if name not in self._entries:raise VIError(f'VI_DESIGN: unknown registered name {name!r}')
        return deepcopy(self._entries[name])
    def inspect(self,name: str | None=None) -> dict:
        if name is None:return deepcopy(self._records)
        self.get(name);return deepcopy(self._records[name])
    def to_dict(self) -> dict:
        return dict(contract='visualizationintelligence.designs',version='1.0',entries=deepcopy(self._records))
    def export(self,path: str | Path) -> None:
        Path(path).write_text(json.dumps(self.to_dict(),indent=2),encoding='utf-8')
    @classmethod
    def open(cls,path: str | Path) -> 'DesignRegistry':
        return cls(json.loads(Path(path).read_text(encoding='utf-8')))
