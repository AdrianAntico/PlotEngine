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
           harmony: str = 'preferred', font_family: str | None = None, font_size: int | None = None,
           fill: str = 'flat', contrast: str = 'standard', spacing: str = 'normal', labels: str = 'auto',
           interaction: str = 'interactive', presentation: str | None = None, native: dict | None = None) -> dict:
    if mode not in ('light','dark') or style not in ('minimal','professional','scientific','presentation'):
        raise VIError('VI_DESIGN: unsupported mode/style')
    fill=presentation if presentation is not None else fill
    if fill not in ('flat','gradient'):
        raise VIError('VI_DESIGN: presentation is flat or gradient')
    if contrast not in ('standard','high') or spacing not in ('normal','compact','roomy') or labels not in ('auto','none','all') or interaction not in ('interactive','quiet'):
        raise VIError('VI_DESIGN: unsupported semantic preference')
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
    # Shared canvas type: scientific Georgia, presentation size, otherwise the UI face.
    if not font_family:
        font_family = 'Georgia, serif' if style == 'scientific' else 'system-ui, sans-serif'
    if not isinstance(font_size, int) or isinstance(font_size, bool) or font_size < 8 or font_size > 72:
        font_size = 18 if style == 'presentation' else 13
    return dict(mode=mode,style=style,colors=palette,harmony=harmony,font_family=font_family,
                font_size=font_size,fill=fill,contrast=contrast,spacing=spacing,labels=labels,
                interaction=interaction,native=deepcopy(native or {}))

def theme_name(mode: str | None) -> str:
    return 'vi-dark' if mode == 'dark' else 'vi'

_DESIGN_KEYS = {'mode','style','colors','harmony','font_family','font_size','fill','contrast','spacing','labels','interaction','native'}

def _resolve(value: dict | None) -> dict:
    if not value:
        return design()
    # design() already expanded harmony. Resolving that record again would reseed it.
    if set(value) == _DESIGN_KEYS:
        return deepcopy(value)
    return design(**value)

def tokens(value: dict | None = None) -> dict:
    """Canvas, ink, and axis tokens shared with the R design and designPatch."""
    d = _resolve(value)
    dark = d['mode'] == 'dark'
    high = d.get('contrast') == 'high'
    if high:
        ink = '#ffffff' if dark else '#000000'
        axis_line = '#e2e8f0' if dark else '#334155'
    else:
        ink = '#f1f5f9' if dark else '#14253d'
        axis_line = '#94a3b8'
    return dict(mode=d['mode'],style=d['style'],font_family=d['font_family'],font_size=d['font_size'],
                ink=ink,paper='#0f172a' if dark else '#ffffff',
                subtext='#e2e8f0' if dark else '#52657a',tooltip='#172337' if dark else '#ffffff',
                axis_line=axis_line,split='#4b6078' if dark else '#e2e8f0',
                split_type='solid' if d['style']=='scientific' else 'dashed',show_split=d['style']!='minimal',design=d)

def design_option(value: dict | None) -> dict:
    t = tokens(value); d = t['design']
    face = dict(color=t['ink'],fontFamily=t['font_family'],fontSize=t['font_size'])
    axis = dict(axisLabel=dict(color=t['ink'],fontFamily=t['font_family'],fontSize=t['font_size']),
                nameTextStyle=dict(color=t['ink'],fontFamily=t['font_family'],fontSize=t['font_size']),
                axisLine=dict(lineStyle=dict(color=t['axis_line'])),
                splitLine=dict(show=t['show_split'],lineStyle=dict(color=t['split'],type=t['split_type'])))
    legend = dict(textStyle=dict(color=t['ink'],fontFamily=t['font_family'],fontSize=t['font_size']))
    if d['style'] == 'presentation': legend['itemGap'] = 22
    elif d['style'] == 'minimal': legend['itemGap'] = 8
    option = dict(color=d['colors'],backgroundColor=t['paper'],textStyle=face,
                  title=dict(textStyle=face,subtextStyle=dict(color=t['subtext'],fontFamily=t['font_family'])),
                  legend=legend,tooltip=dict(backgroundColor=t['tooltip'],textStyle=face),
                  xAxis=deepcopy(axis),yAxis=deepcopy(axis))
    if d['spacing']!='normal':
        gap=24 if d['spacing']=='compact' else 64
        option['grid']={k:gap for k in ('top','right','bottom','left')}
    if d['interaction']=='quiet':
        option['tooltip']['show']=False
        option['animation']=False
        option['dataZoom']=[]
    if d['fill']=='gradient':
        option['color'] = [dict(type='linear',x=0,y=0,x2=0,y2=1,colorStops=[dict(offset=0,color=c),dict(offset=1,color=t['paper'])]) for c in d['colors']]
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
