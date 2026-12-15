"""Native semantic presentation; native ECharts overrides win."""
from __future__ import annotations
from copy import deepcopy
from functools import lru_cache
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
    legend = dict(type='scroll',left='center',top='auto',bottom=12,textStyle=dict(color=t['ink'],fontFamily=t['font_family'],fontSize=t['font_size']))
    if d['style'] == 'presentation': legend['itemGap'] = 22
    elif d['style'] == 'minimal': legend['itemGap'] = 8
    option = dict(color=d['colors'],backgroundColor=t['paper'],textStyle=face,
                  # Reset generated title effects explicitly: native incremental merges do not
                  # remove a prior theme's glow merely because the next omits it.
                  title=dict(textStyle=merge(dict(textShadowBlur=0,textShadowColor='transparent',
                      textShadowOffsetX=0,textShadowOffsetY=0),face),
                      subtextStyle=dict(color=t['subtext'],fontFamily=t['font_family'])),
                  legend=legend,tooltip=dict(backgroundColor=t['tooltip'],textStyle=face),
                  toolbox=dict(show=True,right=20,top=18,itemSize=15,
                      feature=dict(saveAsImage=dict(title='Save image',pixelRatio=2))),
                  xAxis=deepcopy(axis),yAxis=deepcopy(axis))
    if d['spacing']!='normal':
        gap=24 if d['spacing']=='compact' else 64
        option['grid']={k:gap for k in ('top','right','bottom','left')}
    if d['interaction']=='quiet':
        option['tooltip']['show']=False
        option['animation']=False
        option['dataZoom']=[]
        option['toolbox']=dict(show=False)
    if d['fill']=='gradient':
        option['color'] = [dict(type='linear',x=0,y=0,x2=0,y2=1,colorStops=[dict(offset=0,color=c),dict(offset=1,color=t['paper'])]) for c in d['colors']]
    return merge(option,d['native'])

class DesignRegistry:
    """The existing plotengine.designs 1.0 portable contract."""
    def __init__(self, entries: dict | None = None):
        entries=deepcopy(entries or {})
        try:json.dumps(entries,allow_nan=False)
        except (TypeError,ValueError) as e:raise VIError('VI_DESIGN: registry definitions require finite portable JSON; put callbacks in chart native options') from e
        if 'contract' in entries:
            if entries['contract']!='plotengine.designs' or entries.get('version')!='1.0':raise VIError('VI_DESIGN: unsupported registry contract')
            records=entries.get('entries') or {}
        else:
            records={k:dict(name=k,kind='preset',version='1.0',settings={a:b for a,b in v.items() if a!='native'},native=v.get('native',{})) for k,v in entries.items()}
        self._records={};self._entries={}
        for name,record in records.items():
            if record.get('name')!=name or record.get('kind') not in ('theme','style','preset','project','user') or not isinstance(record.get('version'),str):raise VIError('VI_DESIGN: malformed registry entry')
            value=deepcopy(record.get('settings') or {})
            base=deepcopy(record.get('native') or {})
            if record['kind']=='theme':
                for setting,path in [('colors',('color',)),('font_family',('textStyle','fontFamily')),('font_size',('textStyle','fontSize'))]:
                    inherited=base
                    for part in path:inherited=inherited.get(part) if isinstance(inherited,dict) else None
                    if setting not in value and inherited is not None:value[setting]=inherited
                if value.get('colors'):base['color']=value['colors']
                for setting,key in [('font_family','fontFamily'),('font_size','fontSize')]:
                    if value.get(setting) is not None:base.setdefault('textStyle',{})[key]=value[setting]
            if record['kind']=='theme':
                # ECharts theme-definition nodes belong to registerTheme, never
                # to an ordinary option or supplied-frame presentation patch.
                base={k:v for k,v in base.items() if k not in ('categoryAxis','valueAxis','timeAxis','logAxis','line','bar','scatter','pie','candlestick','graph','map','gauge','boxplot','radar','funnel','sankey','treemap','sunburst','heatmap','parallel','tree','themeName','dataZoom','visualMap')}
            value['native']=merge(base,value.get('native') or {})
            self._entries[name]=design(**value);self._records[name]=deepcopy(record)
    def register(self,name: str,value: dict | None=None,*,kind: str | None=None,version: str='1.0',replace: bool=False,native: dict | None=None,extends: str | None=None,**settings: Any) -> 'DesignRegistry':
        if kind is None:kind=self.inspect(extends)['kind'] if extends is not None else 'preset'
        if not name or kind not in ('theme','style','preset','project','user') or not version:raise VIError('VI_DESIGN: valid name/kind/version required')
        if name in self._records and not replace:raise VIError('VI_DESIGN: name exists; use replace=True explicitly')
        authored=deepcopy(value if value is not None else settings)
        extension=deepcopy(native or {})
        if extends is not None:
            parent=self.inspect(extends)
            authored=merge(parent.get('settings') or {},authored)
            extension=merge(parent.get('native') or {},extension)
        design(**authored)
        extension=merge(authored.pop('native',{}),extension)
        value=authored
        payload=self.to_dict();payload['entries'][name]=dict(name=name,kind=kind,version=version,settings=value,native=extension)
        return DesignRegistry(payload)
    def __contains__(self,name: str) -> bool:
        return name in self._records

    def get(self,name: str) -> dict:
        if name not in self._entries:raise VIError(f'VI_DESIGN: unknown registered name {name!r}')
        return deepcopy(self._entries[name])
    def inspect(self,name: str | None=None) -> dict:
        if name is None:return deepcopy(self._records)
        return deepcopy(self._read_record(name))
    def _read_record(self,name):
        # Internal read-only use. Never expose these nested objects to callers.
        if name not in self:raise VIError(f'VI_DESIGN: unknown registered name {name!r}')
        return self._records[name]
    def _serialization_view(self) -> dict:
        # The JSON writer only reads the records. Public callers receive a copy.
        return dict(contract='plotengine.designs', version='1.0', entries=self._records)

    def to_dict(self) -> dict:
        return deepcopy(self._serialization_view())
    def export(self,path: str | Path) -> None:
        Path(path).write_text(json.dumps(self._serialization_view(),indent=2),encoding='utf-8')
    @classmethod
    def open(cls,path: str | Path) -> 'DesignRegistry':
        return cls(json.loads(Path(path).read_text(encoding='utf-8')))


def designs() -> DesignRegistry:
    """Curated native ECharts themes in the existing portable design registry."""
    return DesignRegistry.open(Path(__file__).parent/'assets'/'curated-designs.json')


@lru_cache(maxsize=1)
def _chart_defaults():
    # Only charts use this installed catalog. Public designs() and file-backed
    # registries retain their existing ownership and reload behavior.
    return designs()


def options(**fields: Any) -> dict:
    """Build literal native paths; conflicting object/index paths refuse as VI_OPTIONS."""
    import re
    import itertools
    parsed=[];containers={};leaves=set()
    for path,value in fields.items():
        if not re.fullmatch(r'[A-Za-z_][A-Za-z0-9_]*(?:\[[0-9]+\])?(?:\.[A-Za-z_][A-Za-z0-9_]*(?:\[[0-9]+\])?)*',path):raise VIError('VI_OPTIONS: invalid native path '+path)
        parts=[re.fullmatch(r'([A-Za-z_][A-Za-z0-9_]*)(?:\[([0-9]+)\])?',p).groups() for p in path.split('.')]
        tokens=tuple(itertools.chain.from_iterable((key,) if index is None else (key,int(index)) for key,index in parts))
        for i,token in enumerate(tokens):
            prefix=tokens[:i];kind=list if isinstance(token,int) else dict
            if prefix in leaves:raise VIError('VI_OPTIONS: overlapping native paths')
            if prefix in containers and containers[prefix] is not kind:raise VIError('VI_OPTIONS: conflicting object/index native paths')
            containers[prefix]=kind
        if tokens in leaves or tokens in containers:raise VIError('VI_OPTIONS: overlapping native paths')
        leaves.add(tokens);parsed.append((parts,value))
    out={}
    for parts,value in parsed:
        node=out
        for i,(key,index) in enumerate(parts):
            if key in ('__proto__','constructor','prototype'):raise VIError('VI_OPTIONS: unsafe key')
            final=i==len(parts)-1
            if index is None:
                if final:node[key]=deepcopy(value)
                else:node=node.setdefault(key,{})
            else:
                array=node.setdefault(key,[]);at=int(index)
                while len(array)<=at:array.append({})
                if final:array[at]=deepcopy(value)
                else:node=array[at]
    return out


def option_keys(component: str | None=None, *, series_type: str | None=None) -> list[str]:
    """Compact keys from the same pinned ECharts schema used by R vi_config_keys."""
    from functools import lru_cache
    schema=_option_schema()
    if series_type is not None:
        name=schema['series_types'].get(series_type)
        if name is None:raise VIError('VI_OPTIONS: unknown series type')
        return sorted(schema['nodes'][name].get('keys',{}))
    root=schema['nodes'][schema['root']]['keys']
    if component is None:return sorted(root)
    if component not in root:raise VIError('VI_OPTIONS: unknown root component')
    spec=root[component];names=spec.get('refs',[])+([spec['node']] if spec.get('node') else [])
    return sorted({k for n in names if n in schema['nodes'] for k in schema['nodes'][n].get('keys',{})})


from functools import lru_cache
@lru_cache(maxsize=1)
def _option_schema():
    return json.loads((Path(__file__).parent/'assets'/'echarts-option-6.1.0.json').read_text(encoding='utf-8'))


def _area_paint(color: str, fill: str):
    """A native vertical fade; coordinates and supplied data remain untouched."""
    if fill!='gradient' or not isinstance(color,str) or len(color)!=7 or not color.startswith('#'):return color
    rgb=[int(color[k:k+2],16) for k in (1,3,5)]
    return dict(type='linear',x=0,y=0,x2=0,y2=1,colorStops=[dict(offset=0,color=color),dict(offset=1,color='rgba('+','.join(str(v) for v in rgb)+',0)')])


def _bar_depth(color: str):
    """Lightened top to the theme color. Bin geometry stays the supplied columns."""
    if not (isinstance(color,str) and len(color)==7 and color.startswith('#')):return color
    rgb=[int(color[k:k+2],16) for k in (1,3,5)]
    light='#'+''.join(f'{round(v+(255-v)*.28):02x}' for v in rgb)
    return dict(type='linear',x=0,y=0,x2=0,y2=1,colorStops=[dict(offset=0,color=light),dict(offset=1,color=color)])


def _rgba(color: str, alpha: float):
    if not (isinstance(color,str) and len(color)==7 and color.startswith('#')):return color
    rgb=[int(color[k:k+2],16) for k in (1,3,5)]
    return f'rgba({rgb[0]},{rgb[1]},{rgb[2]},{alpha})'


def point_palette(colors, paper, kind, explicit: bool=False) -> list:
    """Display colors for a supplied point channel. Domains stay with the column."""
    colors=[c for c in list(colors or []) if isinstance(c,str) and c]
    if not colors: colors=['#2458a6']
    if explicit or kind=='piecewise': return colors
    import re
    color=colors[0]
    if isinstance(paper,str) and re.fullmatch(r'#[0-9a-fA-F]{6}', paper) and re.fullmatch(r'#[0-9a-fA-F]{6}', color):
        low='#'+''.join(f'{round(int(paper[i:i+2],16)*.82+int(color[i:i+2],16)*.18):02x}' for i in (1,3,5))
        return [low, color]
    return [color]


def _paper_luminance(color: str) -> float:
    rgb=[int(color[i:i+2],16)/255 for i in (1,3,5)]
    return sum(w*(v/12.92 if v<=.04045 else ((v+.055)/1.055)**2.4) for w,v in zip((.2126,.7152,.0722),rgb))


def _intensity_palette(option: dict, colors: list, *, explicit: bool=False) -> dict:
    """Style the existing generated sequential scale without touching its domain."""
    if not isinstance(option.get('visualMap'),dict) or not colors:return option
    import re
    color=colors[0];paper=option.get('backgroundColor','#ffffff')
    patch=dict(textStyle=option.get('textStyle',{}))
    if isinstance(color,str) and isinstance(paper,str) and re.fullmatch(r'#[0-9a-fA-F]{6}',color) and re.fullmatch(r'#[0-9a-fA-F]{6}',paper):
        # A light page runs from a pale mix of the paper to the accent.
        # A dark page keeps the stronger 40/60 mix so the field stays visible.
        paper_weight=0.78 if _paper_luminance(paper)>=0.6 else 0.40
        low='#'+''.join(f'{round(int(paper[i:i+2],16)*paper_weight+int(color[i:i+2],16)*(1-paper_weight)):02x}' for i in (1,3,5))
        patch['inRange']=dict(color=[low,color])
    if explicit:patch['inRange']=dict(color=list(colors))
    return merge(option,dict(visualMap=patch))


def candle_marks(paper, colors) -> dict:
    """Rise and fall compare supplied close with open. Display tokens, not a return."""
    solids=[c for c in (colors or []) if isinstance(c, str) and len(c)==7 and c.startswith('#')]
    key=(paper or '').lower()
    if key=='#ffffff' and solids and solids[0].lower()=='#223047':
        return dict(color='#FFFFFF', color0='#223047', borderColor='#223047', borderColor0='#223047', borderWidth=1.5)
    curated={
        '#f5f8fc': ('#2458a6', ('#128C83', '#E58B42')),
        '#fcf8f0': ('#773f66', ('#277A78', '#773F66')),
        '#101a2e': ('#63d5ff', ('#5DE4C7', '#FFBC70')),
        '#08242c': ('#57f2cf', ('#57F2CF', '#F98DB8')),
        '#251e1a': ('#eaa76c', ('#8FD3CD', '#EAA76C')),
    }
    if key in curated and solids and solids[0].lower()==curated[key][0]:
        rise, fall=curated[key][1]
    elif len(solids)>=3:
        rise, fall=solids[2], solids[1]
    elif len(solids)>=2:
        rise, fall=solids[1], solids[0]
    elif len(solids)==1:
        rise, fall=solids[0], '#c43b52'
    else:
        rise, fall='#128C83', '#E58B42'
    return dict(color=rise, color0=fall, borderColor=rise, borderColor0=fall, borderWidth=1.25)


def paint_candles(option: dict, colors, paper, native=None) -> dict:
    """Theme body colors. An authored itemStyle key stays. Values are not rewritten."""
    if not any(isinstance(s, dict) and s.get('type')=='candlestick' for s in option.get('series') or []):
        return option
    native_series=(native or {}).get('series')
    native_one=native_series[0] if isinstance(native_series, list) and native_series else native_series if isinstance(native_series, dict) else {}
    authored=(native_one.get('itemStyle') if isinstance(native_one, dict) else None) or {}
    marks=candle_marks(paper, colors)
    out=dict(option)
    series=[]
    for item in option.get('series') or []:
        if not isinstance(item, dict) or item.get('type')!='candlestick':
            series.append(item)
            continue
        style=dict(item.get('itemStyle') or {})
        for key, value in marks.items():
            if key not in authored:
                style[key]=value
        series.append(merge(item, dict(itemStyle=style)))
    out['series']=series
    box=out.get('toolbox')
    if isinstance(box, dict) and box.get('show') is not False:
        feature=dict(box.get('feature') or {})
        restore=feature.pop('restore', None) or dict(title='Reset view')
        feature['restore']=restore
        out['toolbox']=dict(box, feature=feature)
    return out


def paint_pie(option: dict, colors, native: dict | None=None) -> dict:
    """Solid category colors and a paper gap. Supplied slice values stay on the series."""
    series=option.get('series') or []
    if not any(isinstance(s, dict) and s.get('type')=='pie' for s in series):
        return option
    native=native or {}
    out=dict(option)
    if isinstance(colors, str):
        colors=[colors]
    solids=[c for c in list(colors or []) if isinstance(c, str) and c]
    if solids and 'color' not in native:
        out['color']=solids
    native_series=native.get('series')
    paper=out.get('backgroundColor')
    ink=(out.get('textStyle') or {}).get('color') if isinstance(out.get('textStyle'), dict) else None
    painted=[]
    for i, old in enumerate(series):
        if not isinstance(old, dict) or old.get('type')!='pie':
            painted.append(old)
            continue
        part=native_series if isinstance(native_series, dict) else native_series[i] if isinstance(native_series, list) and i < len(native_series) and isinstance(native_series[i], dict) else {}
        item=part.get('itemStyle') or {}
        label=part.get('label') or {}
        patch={}
        if 'borderColor' not in item and isinstance(paper, str) and paper:
            patch['itemStyle']=dict(borderColor=paper)
        if 'color' not in label and isinstance(ink, str) and ink:
            patch['label']=dict(color=ink)
        painted.append(merge(old, patch) if patch else old)
    out['series']=painted
    return out


def _mix_hex(paper: str, color: str, amount: float) -> str:
    def ok(value):
        return isinstance(value, str) and len(value)==7 and value.startswith('#')
    if not ok(paper) or not ok(color):
        return '#64748b'
    def channel(value, index):
        return int(value[index:index+2], 16)
    return '#'+''.join(f'{round(channel(paper, i)*(1-amount)+channel(color, i)*amount):02x}' for i in (1, 3, 5))


def _interval_native_media(option: dict, native: dict | None=None) -> dict:
    """Resolve existing generated interval media beneath explicit native geometry."""
    native=native or {}
    grid=native.get('grid')
    if 'media' in native or not isinstance(grid,dict) or not isinstance(option.get('media'),list):
        return option
    out=dict(option)
    out['media']=[dict(branch,option=merge(branch.get('option') or {},dict(grid=grid))) for branch in option['media']]
    return out


def paint_intervals(option: dict, colors, native: dict | None=None) -> dict:
    """Theme the supplied-interval painter. Estimates and endpoints stay on the rows."""
    series=option.get('series') if isinstance(option, dict) else None
    if not isinstance(series, list) or not any(isinstance(s, dict) and s.get('id')=='vi:interval' for s in series):
        return option
    solids=[c for c in list(colors or []) if isinstance(c, str) and len(c)==7 and c.startswith('#')]
    accent=solids[0] if solids else '#2458A6'
    paper=option.get('backgroundColor') if isinstance(option.get('backgroundColor'), str) else '#ffffff'
    native=native or {}
    native_series=native.get('series')
    def authored(index):
        part=native_series if isinstance(native_series, dict) else native_series[index] if isinstance(native_series, list) and index < len(native_series) and isinstance(native_series[index], dict) else {}
        if not isinstance(part, dict):
            return None
        return (part.get('itemStyle') or {}).get('color') or (part.get('lineStyle') or {}).get('color')
    out=dict(option)
    out['series']=[dict(s) if isinstance(s, dict) else s for s in series]
    y_axis=out.get('yAxis') if isinstance(out.get('yAxis'), dict) else {}
    labels=list(y_axis.get('data') or [])
    longest=max((len(str(value)) for value in labels), default=0)
    ref_words=None
    for index, old in enumerate(out['series']):
        if not isinstance(old, dict) or authored(index) is not None:
            continue
        if old.get('id')=='vi:interval':
            item=dict(old.get('itemStyle') or {})
            item['color']=accent
            item.setdefault('borderColor', paper if isinstance(paper, str) else '#ffffff')
            item['borderWidth']=2
            out['series'][index]=merge(old, dict(itemStyle=item))
        elif old.get('id')=='vi:reference':
            mark=dict(old.get('markLine') or {})
            style=dict(mark.get('lineStyle') or {})
            label=dict(mark.get('label') or {})
            formatter=label.get('formatter')
            if style.get('color') in (None, '#64748b'):
                style['color']=_mix_hex(paper, accent, 0.55)
                style['type']='dashed'
                style['width']=1.25
                mark['lineStyle']=style
                if isinstance(formatter, str) and formatter.startswith('Reference '):
                    label['show']=False
                    mark['label']=label
                    ref_words=formatter
                out['series'][index]=merge(old, dict(markLine=mark))
    if ref_words:
        title=out.get('title')
        if isinstance(title, str):
            title=dict(text=title)
        if not isinstance(title, dict):
            title={}
        sub=title.get('subtext')
        if not isinstance(sub, str) or 'Reference' not in sub:
            title['subtext']=(sub+' \u00b7 '+ref_words) if isinstance(sub, str) and sub else 'supplied interval; level unspecified \u00b7 '+ref_words
            style=dict(title.get('subtextStyle') or {})
            style.setdefault('fontSize', 13)
            style.setdefault('width', 560)
            style['overflow']='break'
            title['subtextStyle']=style
            out['title']=title
    if isinstance(out.get('yAxis'), dict):
        y=dict(out['yAxis'])
        y['splitLine']=merge(y.get('splitLine') or {}, dict(show=True, lineStyle=dict(color='rgba(100,116,139,0.28)', type='dashed', width=1)))
        if 'inverse' not in y:
            y['inverse']=True
        if longest>16:
            label=dict(y.get('axisLabel') or {})
            label['overflow']='break'
            label['width']=132 if longest>28 else 108
            label['lineHeight']=16
            label['fontSize']=12
            y['axisLabel']=label
        out['yAxis']=y
    x_axis=out.get('xAxis') if isinstance(out.get('xAxis'), dict) else None
    x_native=native.get('xAxis') if isinstance(native.get('xAxis'), dict) else {}
    if isinstance(x_axis, dict) and x_axis.get('name') and 'nameTextStyle' not in x_native:
        x=dict(x_axis)
        face=dict(x.get('nameTextStyle') or {})
        face.setdefault('color', '#f8fafc' if _paper_dark(paper) else '#172033')
        face.setdefault('fontSize', 13)
        face.setdefault('fontWeight', '600')
        x['nameTextStyle']=face
        out['xAxis']=x
    interval_index=next((i for i,s in enumerate(out['series']) if isinstance(s, dict) and s.get('id')=='vi:interval'), None)
    interval=out['series'][interval_index] if interval_index is not None else None
    interval_rows=list(interval.get('data') or []) if isinstance(interval, dict) else []
    show_table=interval is not None and authored(interval_index) is None and 0<len(interval_rows)<=8 and 'graphic' not in native
    if show_table:
        from .core import library_js
        palette=json.dumps(solids or [accent])
        painter=(
            "function(p,api){var palette=__PALETTE__;var ink=api.visual('color')||'#2563eb';var n=p.dataInsideLength;"
            "if(typeof n!=='number'||!isFinite(n))n=1;if(palette.length&&n<=8)ink=palette[p.dataIndex%palette.length];"
            "var w=3.1,cap=7,r=6.5;if(n>80){w=1.2;cap=3;r=3;}else if(n>24){w=1.7;cap=4;r=4;}else if(n>8){w=2.35;cap=5.5;r=5;}"
            "var c=api.value(1),a=api.coord([api.value(2),c]),b=api.coord([api.value(3),c]),m=api.coord([api.value(0),c]);"
            "var shaft={stroke:ink,lineWidth:w,lineCap:'round'};"
            "return {type:'group',children:[{type:'line',shape:{x1:a[0],y1:a[1],x2:b[0],y2:b[1]},style:shaft},"
            "{type:'line',shape:{x1:a[0],y1:a[1]-cap,x2:a[0],y2:a[1]+cap},style:shaft},"
            "{type:'line',shape:{x1:b[0],y1:b[1]-cap,x2:b[0],y2:b[1]+cap},style:shaft},"
            "{type:'circle',shape:{cx:m[0],cy:m[1],r:r},style:{fill:ink}}]};}"
        ).replace('__PALETTE__', palette)
        interval['renderItem']=library_js(painter)
        out['graphic']=_interval_inspector(interval_rows, solids or [accent], accent, paper)
    grid_native=native.get('grid') if isinstance(native.get('grid'), dict) else {}
    grid=dict(out.get('grid') or {})
    if 'left' not in grid_native and grid.get('left') in (None, 100):
        grid['left']=16 if longest>16 else 12
    if 'containLabel' not in grid_native:
        grid['containLabel']=True
    if 'top' not in grid_native and grid.get('top') in (None, 65):
        grid['top']=108 if ref_words else 88
    if 'bottom' not in grid_native and grid.get('bottom') in (None, 60):
        grid['bottom']=48
    if show_table and 'right' not in grid_native:
        # The existing generated inspector owns real horizontal space. Generic
        # theme margins are not an authored chart rectangle and must not let
        # the table cover supplied intervals. Explicit native geometry wins.
        inspector=out['graphic'][0]['children'][0]['shape']['width']
        current=grid.get('right')
        grid['right']=max(current,inspector+40) if isinstance(current,(int,float)) and not isinstance(current,bool) else inspector+40
    out['grid']=grid
    if not out.get('media') and 'media' not in native:
        narrow=dict(
            grid=dict(top=128 if ref_words else 96, bottom=44, left=8, right=12, containLabel=True),
            title=dict(subtextStyle=dict(width=240, overflow='break', fontSize=12)),
            graphic=[],
        )
        if longest>16:
            narrow['yAxis']=dict(axisLabel=dict(
                width=112 if longest>28 else 96, overflow='break', fontSize=12, lineHeight=15,
            ))
        out['media']=[dict(query=dict(maxWidth=420), option=narrow)]
    if show_table and 'media' not in native:
        existing=list(out.get('media') or [])
        if not any(isinstance(item, dict) and (item.get('query') or {}).get('maxWidth')==980 for item in existing):
            drop=dict(query=dict(maxWidth=980), option=dict(grid=dict(right=28, containLabel=True), graphic=[]))
            out['media']=[drop]+existing
        # Keep the supplied-row inspector visible below narrow plots. Native
        # anchors are explicit in both layouts so a resize restores the same group.
        compact=_interval_inspector(interval_rows,solids or [accent],accent,paper,compact=True)
        compact_height=compact[0]['children'][0]['shape']['height']
        for branch in out['media']:
            if isinstance(branch,dict) and isinstance(branch.get('option'),dict) and branch['option'].get('graphic')==[]:
                branch['option']['graphic']=dict(elements=deepcopy(compact))
                branch['option'].setdefault('grid',{})['bottom']=compact_height+40
        defaults=[i for i,item in enumerate(out['media']) if isinstance(item,dict) and not item.get('query')]
        # Queryless native media defaults do not expand graphic-element shorthand.
        # Supply an explicit component so its elements survive native merging.
        fallback=dict(option=dict(grid=deepcopy(out['grid']),graphic=dict(elements=deepcopy(out['graphic']))))
        if not defaults:
            # Native media does not restore every unmatched field implicitly.
            out['media'].append(fallback)
        else:
            for i in defaults:
                if set(out['media'][i].get('option') or {})=={'grid','graphic'}:
                    out['media'][i]=fallback
    return _interval_native_media(out,native)


def _paper_dark(paper: str) -> bool:
    if not (isinstance(paper, str) and len(paper)==7 and paper.startswith('#')):
        return False
    channels=[int(paper[i:i+2], 16) for i in (1, 3, 5)]
    return (0.2126*channels[0]+0.7152*channels[1]+0.0722*channels[2]) < 140


def _interval_inspector(rows, colors, accent, paper='#ffffff', compact=False):
    import math
    def shown(value):
        if value is None:
            return 'missing'
        if isinstance(value, float) and value==0.0 and math.copysign(1.0, value)<0:
            return '-0'
        if value==0:
            return '0'
        return format(value, '.6g')
    parsed=[]
    for item in rows:
        value=item.get('value') if isinstance(item, dict) else item
        if not isinstance(value, (list, tuple)) or len(value)<4:
            continue
        parsed.append(value)
    if not parsed:
        return []
    dark=_paper_dark(paper)
    quiet='#cbd5e1' if dark else '#5c6b80'
    ink='#f8fafc' if dark else '#172033'
    row_h=20 if compact else 28
    body=52 if compact else 68
    height=body+len(parsed)*row_h+(12 if compact else 16)
    width=330 if compact else 430
    wash=_rgba(accent, 0.16 if dark else 0.06)
    stroke=_rgba(accent, 0.42 if dark else 0.24)
    children=[
        dict(type='rect', silent=True, z=1, shape=dict(x=0, y=0, width=width, height=height, r=16), style=dict(fill=wash, stroke=stroke, lineWidth=1.25)),
        dict(type='text', silent=True, z=3, left=16, top=14, style=dict(text='Supplied rows', fill=ink, fontSize=14, fontWeight='700')),
    ]
    for text, x in (('id', 34), ('estimate', 120 if compact else 168), ('lower', 190 if compact else 268), ('upper', 260 if compact else 348)):
        children.append(dict(type='text', silent=True, z=3, left=x, top=32 if compact else 44, style=dict(text=text, fill=quiet, fontSize=11, fontWeight='700')))
    for i, value in enumerate(parsed):
        y=body+(i*row_h)
        color=(colors or [accent])[i % len(colors or [accent])]
        children.append(dict(type='circle', silent=True, z=3, left=12, top=y, shape=dict(cx=5, cy=8, r=4.5), style=dict(fill=color)))
        for text, x in ((str(value[1]), 34), (shown(value[0]), 120 if compact else 168), (shown(value[2]), 190 if compact else 268), (shown(value[3]), 260 if compact else 348)):
            style=dict(text=text, fill=ink if x==34 else quiet, fontSize=12 if compact else 13, fontWeight='650' if x==34 else '560')
            if compact and x==34:style.update(width=80,overflow='truncate')
            children.append(dict(type='text', silent=True, z=3, left=x, top=y, style=style))
    return [dict(id='pe:forest-supplied-rows',type='group',left='center' if compact else 'auto',right='auto' if compact else 20,top='auto' if compact else 96,bottom=14 if compact else 'auto',silent=True,z=2,ignore=False,children=children)]


def _spatial_light(paper: str, dark: bool) -> dict:
    """Near-white key so theme depth does not repaint the data ramp. Ink stays flat."""
    key = paper.lower() if isinstance(paper, str) else ""
    table = {
        "#f5f8fc": dict(main="#f7fbff", ambient="#d5e2f2", main_i=1.02, amb_i=0.66, alpha=34, beta=46, rough=0.58),
        "#fcf8f0": dict(main="#fff4e4", ambient="#eadcc8", main_i=1.08, amb_i=0.56, alpha=30, beta=52, rough=0.52),
        "#ffffff": dict(main="#f4f4f4", ambient="#ececec", main_i=0.72, amb_i=0.82, alpha=52, beta=18, rough=0.86),
        "#101a2e": dict(main="#eef3ff", ambient="#31445f", main_i=1.36, amb_i=0.46, alpha=48, beta=26, rough=0.32),
        "#08242c": dict(main="#f3fffb", ambient="#1a4450", main_i=1.32, amb_i=0.44, alpha=42, beta=34, rough=0.36),
        "#251e1a": dict(main="#fff1e2", ambient="#4d3b30", main_i=1.34, amb_i=0.44, alpha=32, beta=50, rough=0.4),
    }
    if key in table:
        return table[key]
    if dark:
        return dict(main="#f8fafc", ambient="#8ea4bd", main_i=1.2, amb_i=0.58, alpha=46, beta=30, rough=0.36)
    return dict(main="#fffdf8", ambient="#f3ece2", main_i=1.08, amb_i=0.5, alpha=36, beta=42, rough=0.42)


def _spatial_ramp(vmin, vmax, accent, second, paper):
    """Neutral sits on zero when the domain crosses it. One-sided data stays sequential."""
    sequential=[_mix_hex(paper, accent, t) for t in (0.22, 0.42, 0.62, 0.82, 1)]
    if isinstance(vmin, bool) or isinstance(vmax, bool):
        return sequential
    if not isinstance(vmin, (int, float)) or not isinstance(vmax, (int, float)):
        return sequential
    if not (vmin < 0 < vmax):
        return sequential
    low, high, neutral = second, accent, '#e7e1d6'
    if isinstance(paper, str) and paper.lower()=='#ffffff':
        low=_mix_hex(paper, second, 0.92)
        high=_mix_hex(paper, accent, 1)
        neutral='#fbfbfb'
    span=float(vmax)-float(vmin)
    if span<=0:
        return sequential
    f=(0-float(vmin))/span
    out=[]
    for i in range(11):
        t=i/10
        if t<=f:
            out.append(_mix_hex(low, neutral, 1 if f<=0 else t/f))
        else:
            out.append(_mix_hex(neutral, high, 1 if f>=1 else (t-f)/(1-f)))
    return out


def paint_cartesian3d(option: dict, colors, paper, dark: bool=False, family: str | None=None) -> dict:
    """Theme a supplied Cartesian GL scene. Coordinates, order, and magnitudes stay put."""
    if not isinstance(option, dict) or 'grid3D' not in option:
        return option
    import math
    solids=[c for c in list(colors or []) if isinstance(c, str) and c.startswith('#')]
    accent=solids[0] if solids else '#2458A6'
    second=solids[1] if len(solids)>1 else accent
    if not isinstance(paper, str) or not paper:
        paper='#0f172a' if dark else '#F5F8FC'
    out=dict(option)
    series=[dict(s) if isinstance(s, dict) else s for s in (option.get('series') or [])]
    def points_of(row):
        if isinstance(row, dict):
            row=row.get('value')
        if isinstance(row, (list, tuple)) and row and isinstance(row[0], (list, tuple)):
            return [p for p in row if isinstance(p, (list, tuple))]
        if isinstance(row, (list, tuple)) and len(row)>=3 and not isinstance(row[0], (list, tuple)):
            return [row]
        return []
    xs=[]; ys=[]; zs=[]
    for s in series:
        if not isinstance(s, dict) or not isinstance(s.get('data'), list):
            continue
        for row in s['data']:
            for pt in points_of(row):
                if len(pt)>=3:
                    xs.append(pt[0]); ys.append(pt[1]); zs.append(pt[2])
    def span(vals):
        finite=[v for v in vals if isinstance(v, (int, float)) and not isinstance(v, bool) and math.isfinite(v)]
        if len(finite)<2: return None
        return max(finite)-min(finite)
    spans=(span(xs), span(ys), span(zs))
    grid=dict(option.get('grid3D') or {})
    if all(item is not None for item in spans):
        longest=max(spans) or 1e-12
        def side(item):
            return int(max(48, min(140, round(max(item, longest*0.34)/longest*120))))
        grid.setdefault('boxWidth', side(spans[0]))
        grid.setdefault('boxDepth', side(spans[1]))
        grid.setdefault('boxHeight', side(spans[2]))
    else:
        grid.setdefault('boxWidth', 120); grid.setdefault('boxDepth', 120); grid.setdefault('boxHeight', 84)
    kinds={s.get('type') for s in series if isinstance(s, dict)}
    view=dict(grid.get('viewControl') or {})
    for key,value in dict(projection='perspective', autoRotate=False, damping=0.82,
            rotateSensitivity=1, zoomSensitivity=1, panSensitivity=1,
            alpha=24, beta=40, minDistance=40, maxDistance=480).items():
        view.setdefault(key, value)
    view.setdefault('distance', 260)
    depth = grid.get('boxDepth') or 120
    view.setdefault('center', [0, -round(0.34 * depth), 0])
    grid['viewControl']=view
    # A surface shadowing itself draws a crease that is not in the data.
    # An explicit light.main.shadow in native is overlaid after this paint.
    shadow=False
    grid['environment']=paper
    tone=_spatial_light(paper, dark)
    grid['light']=dict(
        main=dict(intensity=tone['main_i'], shadow=shadow, shadowQuality='medium', alpha=tone['alpha'], beta=tone['beta'], color=tone['main']),
        ambient=dict(intensity=tone['amb_i'], color=tone['ambient']))
    pointer=dict(grid.get('axisPointer') or {})
    pointer.setdefault('show', True)
    pointer['lineStyle']=dict(pointer.get('lineStyle') or {})
    pointer['lineStyle'].setdefault('color', accent)
    pointer['lineStyle'].setdefault('width', 1.15)
    grid['axisPointer']=pointer
    grid.setdefault('top', 48); grid.setdefault('bottom', 40); grid.setdefault('left', 88)
    grid.setdefault('right', 112 if 'surface' in kinds else 56)
    out['grid3D']=grid
    out['backgroundColor']=out.get('backgroundColor') or paper
    out['animation']=False
    tip=dict(out.get('tooltip') or {})
    tip.setdefault('show', True); tip.setdefault('trigger', 'item'); tip.setdefault('confine', True)
    out['tooltip']=tip
    ink='#f1f5f9' if dark else '#172D4A'
    for key in ('xAxis3D', 'yAxis3D', 'zAxis3D'):
        if not isinstance(out.get(key), dict):
            continue
        ax=dict(out[key])
        ax.setdefault('type', 'value'); ax.setdefault('scale', True); ax.setdefault('nameGap', 18); ax.setdefault('nameLocation', 'middle')
        label=dict(ax.get('axisLabel') or {}); label.setdefault('margin', 12); label.setdefault('hideOverlap', True)
        if label.get('fontSize') in (None, 13):
            label['fontSize']=16
        label.setdefault('fontWeight', '600')
        ax['axisLabel']=label
        face=dict(ax.get('nameTextStyle') or {}); face.setdefault('fontWeight', '650'); face.setdefault('color', ink)
        if face.get('fontSize') in (None, 13):
            face['fontSize']=18
        ax['nameTextStyle']=face
        line=dict(ax.get('axisLine') or {}); style=dict(line.get('lineStyle') or {}); style.setdefault('color', '#94a3b8'); style.setdefault('width', 1.15)
        line['lineStyle']=style; ax['axisLine']=line
        split=dict(ax.get('splitLine') or {}); split.setdefault('show', True)
        split_style=dict(split.get('lineStyle') or {})
        split_style.setdefault('color', 'rgba(148,163,184,0.35)' if dark else 'rgba(92,107,128,0.28)')
        split['lineStyle']=split_style; ax['splitLine']=split
        out[key]=ax
    def generated_line(s):
        sid=s.get('id') or ''
        return isinstance(sid, str) and (sid=='vi:geometry' or sid.startswith('vector-') or sid.startswith('vector:'))
    for s in series:
        if not isinstance(s, dict):
            continue
        kind=s.get('type')
        if kind=='surface':
            # Generated lambert becomes the realistic default. An explicit color stays.
            # echarts-gl keeps one normal per triangle. On a coarse supplied saddle
            # the fold reads as a dark crease. Vertices are not added to hide it.
            if s.get('shading') in (None, 'lambert') and s.get('id') in ('vi:geometry', 'supplied-surface', None):
                s['shading']='realistic'
                s['realisticMaterial']=dict(roughness=tone['rough'], metalness=0)
            elif s.get('shading')=='realistic' and not isinstance(s.get('realisticMaterial'), dict):
                s['realisticMaterial']=dict(roughness=tone['rough'], metalness=0)
            wire=dict(s.get('wireframe') or {})
            wire.setdefault('show', True)
            wire_line=dict((wire.get('lineStyle') or {}))
            if wire_line.get('color') in (None, 'rgba(71,85,105,0.28)', 'rgba(71,85,105,0.42)'):
                wire_line['color']='rgba(226,232,240,0.28)' if dark else 'rgba(23,45,74,0.22)'
                wire_line['width']=0.9
            wire['lineStyle']=wire_line
            s['wireframe']=wire
        elif kind=='scatter3D' and s.get('id')=='vi:geometry':
            count=len(s.get('data') or [])
            item=dict(s.get('itemStyle') or {})
            item['color']=accent
            item.setdefault('opacity', 0.9 if count<=80 else 0.55 if count<=2000 else 0.32)
            item.setdefault('borderWidth', 0.6)
            item.setdefault('borderColor', paper)
            s['itemStyle']=item
            s.setdefault('selectedMode', 'single')
        elif kind=='line3D' and generated_line(s):
            line=dict(s.get('lineStyle') or {})
            line['color']=accent
            count=len(s.get('data') or [])
            if s.get('id')=='vi:geometry' and 'width' not in line:
                line['width']=3.2 if count<=40 else 2.2 if count<=200 else 1.3
            s['lineStyle']=line
        elif s.get('id')=='supplied-vector-ends':
            s['itemStyle']=dict(color=second, opacity=1)
            s['symbol']='diamond'
        elif s.get('id')=='supplied-vector-origins':
            s['itemStyle']=dict(color=accent, opacity=0.72)
            s['symbol']='circle'
        elif s.get('id')=='supplied-path-starts':
            s['itemStyle']=dict(color=accent, borderColor=paper, borderWidth=1.4, opacity=1)
            s['symbol']='circle'
        elif s.get('id')=='supplied-path-ends':
            s['itemStyle']=dict(color=second, opacity=1)
            s['symbol']='diamond'
    ids={s.get('id') for s in series if isinstance(s, dict)}
    if family in ('vi_path_3d', 'Path3D') or any(isinstance(s, dict) and s.get('type')=='line3D' and s.get('id')=='vi:geometry' for s in series):
        path=next((s for s in series if isinstance(s, dict) and s.get('type')=='line3D' and s.get('id')=='vi:geometry'), None)
        rows=list(path.get('data') or []) if isinstance(path, dict) else []
        if rows and 'supplied-path-ends' not in ids:
            def vertex(row):
                if isinstance(row, (list, tuple)) and len(row)>=3:
                    return [row[0], row[1], row[2]]
                return None
            start=vertex(rows[0]); end=vertex(rows[-1])
            mark=10 if len(rows)<=40 else 6
            if start is not None:
                series.append(dict(id='supplied-path-starts', name='Starts', type='scatter3D', coordinateSystem='cartesian3D', symbol='circle', symbolSize=mark, data=[start], itemStyle=dict(color=accent, borderColor=paper, borderWidth=1.4, opacity=1), animation=False))
            if end is not None:
                series.append(dict(id='supplied-path-ends', name='Ends', type='scatter3D', coordinateSystem='cartesian3D', symbol='diamond', symbolSize=mark+2, data=[end], itemStyle=dict(color=second, opacity=1), animation=False))
    if 'surface' in kinds and not isinstance(out.get('visualMap'), (dict, list)):
        surface=next(s for s in series if isinstance(s, dict) and s.get('type')=='surface')
        finite=[]
        for row in surface.get('data') or []:
            if isinstance(row, (list, tuple)) and len(row)>=3 and isinstance(row[2], (int, float)) and not isinstance(row[2], bool) and math.isfinite(row[2]):
                finite.append(row[2])
        if len(finite)>=2 and min(finite)!=max(finite):
            def scale_text(v):
                if isinstance(v, float) and v.is_integer():
                    return str(int(v))
                return format(v, '.6g')
            out['visualMap']=dict(show=True, dimension=2, seriesIndex=0, min=min(finite), max=max(finite),
                calculable=False, orient='vertical', right=18, top='middle', itemWidth=18, itemHeight=240,
                text=[scale_text(max(finite)), scale_text(min(finite))],
                inRange=dict(color=_spatial_ramp(min(finite), max(finite), accent, second, paper)),
                textStyle=dict(color=ink, fontSize=15, fontWeight='650'))
            grid['right']=112
            out['grid3D']=grid
    elif isinstance(out.get('visualMap'), dict):
        scale=dict(out['visualMap'])
        ramp=dict(scale.get('inRange') or {})
        ramp['color']=_spatial_ramp(scale.get('min'), scale.get('max'), accent, second, paper)
        scale['inRange']=ramp
        scale['textStyle']=dict(scale.get('textStyle') or {})
        scale['textStyle']['color']=ink
        scale['textStyle'].setdefault('fontSize', 15)
        scale['textStyle'].setdefault('fontWeight', '650')
        if scale.get('itemWidth') in (None, 14):
            scale['itemWidth']=18
        if scale.get('itemHeight') in (None, 168):
            scale['itemHeight']=240
        out['visualMap']=scale
    if not isinstance(out.get('media'), list):
        phone_option = dict(grid3D=dict(
            boxWidth=72, boxDepth=72, boxHeight=50, left=24, right=24, top=58, bottom=48,
            viewControl=dict(distance=220)))
        # A media visualMap creates a color bar. Restyle one that already exists.
        if isinstance(out.get('visualMap'), (dict, list)):
            phone_option['visualMap'] = dict(
                orient='horizontal', left='center', right='auto', top=42, bottom='auto',
                itemWidth=8, itemHeight=120)
        out['media'] = [
            dict(query=dict(maxWidth=1100), option=dict(grid3D=dict(viewControl=dict(distance=230)))),
            dict(query=dict(maxWidth=700), option=dict(grid3D=dict(
                boxWidth=90, boxDepth=90, boxHeight=64, left=72, right=108, top=56, bottom=48,
                viewControl=dict(distance=280)))),
            dict(query=dict(maxWidth=420), option=phone_option),
        ]
    reading=dict(out.get('textStyle') or {})
    if reading.get('fontSize') in (None, 13):
        reading['fontSize']=16
    out['textStyle']=reading
    out['viSpatialPlate']=True
    out['viSpatialScale']=isinstance(out.get('visualMap'), (dict, list))
    if out['viSpatialScale']:
        zax=out.get('zAxis3D') if isinstance(out.get('zAxis3D'), dict) else {}
        zname=zax.get('name') if isinstance(zax, dict) else None
        if isinstance(zname, str) and zname:
            out['viScaleName']=zname
    out['series']=series
    return out


def _solid_colors(colors) -> list:
    solids=[]
    for color in colors or []:
        if isinstance(color, str) and color.startswith('#') and len(color) in (4, 7):
            solids.append(color)
        elif isinstance(color, dict):
            stops=color.get('colorStops') or []
            if stops and isinstance(stops[0], dict) and isinstance(stops[0].get('color'), str):
                solids.append(stops[0]['color'])
    return solids or ['#2458A6']


def _native_series_at(native, index):
    series=(native or {}).get('series') if isinstance(native, dict) else None
    if isinstance(series, dict):
        return series if index==0 else {}
    if isinstance(series, list) and index < len(series) and isinstance(series[index], dict):
        return series[index]
    return {}


def _hex_rgb(color):
    if not isinstance(color, str):
        return None
    text=color.strip()
    if len(text)==4 and text.startswith('#'):
        text='#'+''.join(ch*2 for ch in text[1:])
    if len(text)!=7 or not text.startswith('#'):
        return None
    try:
        return tuple(int(text[i:i+2], 16) for i in (1, 3, 5))
    except ValueError:
        return None


def _rgb_hex(rgb) -> str:
    return '#%02x%02x%02x' % tuple(max(0, min(255, round(v))) for v in rgb)


def _mix_hex(paper, accent, t):
    a, b=_hex_rgb(paper), _hex_rgb(accent)
    if not a or not b:
        return accent or paper
    return _rgb_hex(tuple(a[i]*(1-t)+b[i]*t for i in range(3)))


def _sibling_hex(parent, index, n):
    rgb=_hex_rgb(parent)
    if not rgb:
        return parent
    h, s, v=colorsys.rgb_to_hsv(*(c/255 for c in rgb))
    span=0 if n<=1 else 0.045 if n<=4 else 0.07 if n<=8 else 0.1
    offset=0 if n<=1 else (index-(n+1)/2)/(n-1)*span
    sat=max(0.38, s-0.07)
    val=max(0.46, v-0.12) if v>=0.8 else min(0.94, v+0.14)
    return _rgb_hex(tuple(c*255 for c in colorsys.hsv_to_rgb((h+offset)%1, sat, val)))


def _paint_sunburst_nodes(nodes, palette, paper, mode, parent=None):
    if isinstance(nodes, dict):
        return _paint_sunburst_nodes([nodes], palette, paper, mode, parent)[0]
    out=[]
    n=len(nodes)
    for i, node in enumerate(nodes):
        if not isinstance(node, dict):
            out.append(node)
            continue
        style=dict(node.get('itemStyle') or {})
        explicit=style.get('color') is not None and not style.get('viGenerated')
        if explicit:
            col=style.get('color')
        elif mode=='quiet':
            col=_mix_hex(paper, palette[0], 0.22)
        elif mode=='palette':
            col=palette[(i)%len(palette)]
        else:
            col=_sibling_hex(parent, i+1, n)
        if not explicit:
            style['color']=col
            style.setdefault('borderColor', paper)
            style['borderWidth']=1 if mode=='inherit' else 2
            style['viGenerated']=True
            node=dict(node, itemStyle=style)
        children=node.get('children')
        if isinstance(children, list) and children:
            child='palette' if mode=='quiet' else 'inherit'
            node=dict(node, children=_paint_sunburst_nodes(children, palette, paper, child, col))
        out.append(node)
    return out


def _partition_levels(kind, colors, paper, min_angle, roots):
    def ring(width, gap=None):
        style=dict(borderWidth=width, borderColor=paper)
        if gap is not None:
            style['gapWidth']=gap
        return style
    if kind=='treemap':
        return [
            dict(itemStyle=ring(0, 3), color=list(colors)),
            dict(itemStyle=ring(2, 2), color=list(colors)),
            dict(itemStyle=ring(1, 2), color=list(colors)),
            dict(colorSaturation=[0.35, 0.65], itemStyle=ring(1, 1)),
        ]
    # Upright names stay readable. Tangential rotation turned short labels into marks.
    branch=lambda rotate, angle: dict(rotate=0, align='center', minAngle=angle, overflow='truncate')
    inherit=lambda rotate, sat: dict(colorSaturation=sat, itemStyle=ring(1), label=branch(rotate, min_angle))
    if roots>1:
        return [
            dict(color=list(colors), itemStyle=ring(2), label=branch('tangential', min_angle)),
            inherit('tangential', [0.45, 0.78]),
            inherit('radial', [0.35, 0.68]),
            inherit('radial', [0.28, 0.58]),
        ]
    return [
        dict(itemStyle=ring(2), label=dict(rotate=0, minAngle=0, fontWeight='700', overflow='truncate')),
        dict(color=list(colors), itemStyle=ring(2), label=branch('tangential', min_angle)),
        inherit('radial', [0.4, 0.72]),
        inherit('radial', [0.3, 0.58]),
    ]


def paint_supplied_families(option: dict, colors, paper, ink, native=None) -> dict:
    """Theme paint for supplied funnel, gauge, histogram, and hierarchy charts.

    Node values, stage values, and bin counts stay on the series. Color is display.
    """
    if not isinstance(option, dict):
        return option
    palette=_solid_colors(colors)
    ink=ink if isinstance(ink, str) and ink else '#172033'
    paper=paper if isinstance(paper, str) and paper else '#ffffff'
    series=option.get('series')
    if not isinstance(series, list):
        return option
    painted=[]
    changed=False
    for i, item in enumerate(series):
        if not isinstance(item, dict):
            painted.append(item)
            continue
        kind=item.get('type')
        authored=_native_series_at(native, i)
        if kind=='funnel':
            style=dict(item.get('itemStyle') or {})
            if 'borderColor' not in (authored.get('itemStyle') or {}):
                style['borderColor']=paper
                item=dict(item, itemStyle=style)
                changed=True
        elif kind=='gauge':
            if 'color' not in ((authored.get('progress') or {}).get('itemStyle') or {}):
                progress=dict(item.get('progress') or {})
                progress['itemStyle']=dict(progress.get('itemStyle') or {}, color=palette[0])
                axis=dict(item.get('axisLine') or {})
                line=dict(axis.get('lineStyle') or {})
                if 'color' not in ((authored.get('axisLine') or {}).get('lineStyle') or {}):
                    # Gauge axis color is a fraction stop. A plain string does not draw the domain.
                    line['color']=[[1, _mix_hex(paper, palette[0], 0.28)]]
                axis['lineStyle']=line
                detail=dict(item.get('detail') or {})
                if 'color' not in (authored.get('detail') or {}):
                    detail['color']=ink
                anchor=dict(item.get('anchor') or {})
                anchor_style=dict(anchor.get('itemStyle') or {})
                anchor_authored=((authored.get('anchor') or {}).get('itemStyle') or {})
                if 'color' not in anchor_authored:
                    anchor_style['color']=paper
                    anchor_style['borderColor']=palette[0]
                    anchor_style.setdefault('borderWidth', 2)
                anchor['itemStyle']=anchor_style
                pointer=dict(item.get('pointer') or {})
                if 'color' not in ((authored.get('pointer') or {}).get('itemStyle') or {}):
                    pointer['itemStyle']=dict(pointer.get('itemStyle') or {}, color=ink)
                axis_label=dict(item.get('axisLabel') or {})
                if 'color' not in (authored.get('axisLabel') or {}):
                    axis_label['color']=ink
                gauge_title=dict(item.get('title') or {})
                if 'color' not in (authored.get('title') or {}):
                    gauge_title['color']=ink
                item=dict(item, progress=progress, axisLine=axis, detail=detail, anchor=anchor, pointer=pointer, axisLabel=axis_label, title=gauge_title)
                changed=True
        elif kind=='custom' and item.get('id')=='vi:histogram':
            if 'color' not in (authored.get('itemStyle') or {}):
                item=dict(item, itemStyle=dict(item.get('itemStyle') or {}, color=palette[0], borderColor=palette[0]))
                changed=True
        elif kind in ('treemap', 'sunburst') and item.get('id') in ('vi:treemap', 'vi:sunburst'):
            if 'levels' not in authored:
                roots=len(item.get('data') or []) if isinstance(item.get('data'), list) else 1
                angle=item.get('minAngle') or (item.get('label') or {}).get('minAngle') or 6
                item=dict(item, levels=_partition_levels(kind, palette, paper, angle, roots))
                changed=True
            label=dict(item.get('label') or {})
            # Small hierarchical labels cross many fill colors. A native paper
            # backplate keeps the theme's ink contrast predictable; explicit
            # native label properties and levels remain authoritative.
            defaults=(dict(color=ink,textBorderColor=paper,textBorderWidth=3) if kind=='treemap' else dict(color=ink,backgroundColor=paper,padding=[2,3],borderRadius=3,textBorderWidth=0))
            for key,value in defaults.items():
                if key not in (authored.get('label') or {}):label[key]=value
            item=dict(item,label=label)
            changed=True
            if kind=='treemap':
                upper=dict(item.get('upperLabel') or {})
                if 'color' not in (authored.get('upperLabel') or {}):
                    upper['color']=ink
                    upper.setdefault('textBorderColor', paper)
                    upper.setdefault('textBorderWidth', 3)
                crumb=dict(item.get('breadcrumb') or {})
                crumb_item=dict(crumb.get('itemStyle') or {})
                text=dict(crumb_item.get('textStyle') or {})
                if 'color' not in text:
                    text['color']=ink
                    crumb_item['textStyle']=text
                    crumb['itemStyle']=crumb_item
                item=dict(item, upperLabel=upper, breadcrumb=crumb)
                changed=True
            elif 'color' not in (authored.get('itemStyle') or {}) and isinstance(item.get('data'), list):
                mode='palette' if len(item['data'])>1 else 'quiet' if item['data'] and item['data'][0].get('children') else 'palette'
                item=dict(item, data=_paint_sunburst_nodes(item['data'], palette, paper, mode, None))
                changed=True
        painted.append(item)
    if not changed:
        return option
    return dict(option, series=painted)


def palette_series(option: dict, colors: list, *, fill: str='flat', recipe: dict | None=None, intensity_explicit: bool=False) -> dict:
    """Repaint generated presentation only; authored native overrides merge later."""
    if not isinstance(colors,(list,tuple)) or not colors:return option
    out=dict(option);out['series']=list(option.get('series',[]));recipe=recipe or {}
    out=paint_pie(out, colors, recipe.get('native') or {})
    if recipe.get('family')=='Heatmap':out=_intensity_palette(out,colors,explicit=intensity_explicit)
    # A supplied color channel owns point color. Theme and palette edits repaint
    # that ramp and leave its domain, categories, and size channel alone.
    color_indexes=set();vm=out.get('visualMap')
    map_list=[vm] if isinstance(vm,dict) else list(vm) if isinstance(vm,list) else []
    if any(isinstance(m,dict) and m.get('id')=='vi-color' for m in map_list) and not (recipe.get('args') or {}).get('color_scale'):
        out['visualMap']=deepcopy(vm)
        map_list=[out['visualMap']] if isinstance(out['visualMap'],dict) else list(out['visualMap'])
        for entry in map_list:
            if isinstance(entry,dict) and entry.get('id')=='vi-color':
                entry['inRange']=dict(color=point_palette(colors,out.get('backgroundColor','#ffffff'),entry.get('type'),explicit=intensity_explicit))
    for entry in map_list:
        if not isinstance(entry,dict) or entry.get('id') not in ('vi-color','vi-theme-value'):continue
        idx=entry.get('seriesIndex')
        if isinstance(idx,int):color_indexes.add(idx)
        elif isinstance(idx,list):color_indexes.update(i for i in idx if isinstance(i,int))
    mapped=recipe.get('mapping',{}).get('YVar',[]);base_count=1 if isinstance(mapped,str) else len(mapped)
    for i,old in enumerate(out['series']):
        kind=old.get('type')
        if kind not in ('bar','line','scatter','scatter3D','line3D','boxplot'):continue
        # Explicit layer colors remain above a general palette preference.
        authored=False;area_authored=False
        sid=old.get('id','').split(':')
        if len(sid)>2 and sid[0]=='vi' and sid[2].isdigit():
            j=int(sid[2])-base_count
            layers=recipe.get('layers') or []
            if 0<=j<len(layers):
                layer=layers[j];native=layer.get('options',layer.get('native',{})) or {}
                area_authored='color' in (native.get('areaStyle') or {})
                authored=bool(layer.get('color')) or bool((native.get('itemStyle') or {}).get('color')) or bool((native.get('lineStyle') or {}).get('color'))
        native_series=(recipe.get('native') or {}).get('series')
        explicit_border=False
        if isinstance(native_series, dict):
            explicit_border='borderColor' in (native_series.get('itemStyle') or {})
        elif isinstance(native_series, list) and i < len(native_series) and isinstance(native_series[i], dict):
            explicit_border='borderColor' in (native_series[i].get('itemStyle') or {})
        paper=out.get('backgroundColor')
        stroke=kind=='scatter' and isinstance(paper, str) and paper and not explicit_border
        if authored or i in color_indexes:
            if stroke:out['series'][i]=merge(old, dict(itemStyle=dict(borderColor=paper)))
            continue
        color=colors[i%len(colors)];paint=color
        histogram=recipe.get('family')=='Distribution' and (recipe.get('args') or {}).get('kind')=='histogram' and kind=='bar'
        if kind=='bar' and isinstance(color,str) and len(color)==7 and color.startswith('#') and (fill=='gradient' or histogram):
            paint=_bar_depth(color)
        if kind=='boxplot':
            patch=dict(itemStyle=dict(color=_rgba(color,0.48),borderColor=color,borderWidth=1.5))
        else:
            patch=dict(itemStyle=dict(color=paint))
            if stroke:patch['itemStyle']['borderColor']=paper
            if kind in ('line','line3D'):patch['lineStyle']=dict(color=color)
            if kind=='line' and 'areaStyle' in old and not area_authored:
                density=recipe.get('family')=='Distribution' and (recipe.get('args') or {}).get('kind')=='density'
                patch['areaStyle']=dict(color=color if density else _area_paint(color,fill))
        out['series'][i]=merge(old,patch)
    out=paint_intervals(out, colors, (recipe or {}).get('native') or {})
    if any(isinstance(s, dict) and s.get('type')=='candlestick' for s in out.get('series') or []):
        out=paint_candles(out, colors, out.get('backgroundColor') or '#F5F8FC', (recipe or {}).get('native') or {})
    if isinstance(out, dict) and 'grid3D' in out:
        paper=out.get('backgroundColor') if isinstance(out.get('backgroundColor'), str) else '#ffffff'
        family=(recipe or {}).get('family')
        out=paint_cartesian3d(out, colors, paper, _paper_dark(paper), family)
    face=out.get('textStyle') if isinstance(out.get('textStyle'), dict) else {}
    out=paint_supplied_families(out, colors, out.get('backgroundColor'), face.get('color'), (recipe or {}).get('native') or {})
    return out


def native_overlay(option: dict, patch: dict, *, copy_on_write: bool=False) -> dict:
    """Existing native component intent: partial objects preserve untouched components.

    Explicit empty arrays clear; ordinary leaf/data arrays remain exact replacements.
    Complete native Chart(option) construction and live replaceMerge are unchanged.
    """
    def combine(base, supplied):
        if not copy_on_write:return merge(base,supplied)
        if not isinstance(base,dict) or not isinstance(supplied,dict):return deepcopy(supplied)
        out=dict(base)
        for key,value in supplied.items():
            out[key]=combine(base[key],value) if key in base and isinstance(base[key],dict) and isinstance(value,dict) else deepcopy(value)
        return out
    if not patch:return option
    schema=_option_schema();root=schema['nodes'][schema['root']]['keys']
    components={k for k,v in root.items() if v.get('component_array')}
    components.update(('series','xAxis3D','yAxis3D','zAxis3D','grid3D'))
    # Media/timeline option arrays are complete option collections, not native
    # component instances; native OptionManager replaces their queried list.
    components.difference_update(('media','options'))
    out=dict(option)
    # The heatmap category window is a disabled placeholder. The widget fits it
    # only while grid.viCategoryAuto stays on. An authored dataZoom turns that
    # fitter off, so merging onto the placeholder keeps a locked 20-category
    # window. The authored collection replaces that placeholder.
    def generated_category_window(source):
        grid=source.get('grid');zooms=source.get('dataZoom')
        if not isinstance(grid,dict) or grid.get('viCategoryAuto') is not True:return False
        if not isinstance(zooms,list) or not zooms:return False
        return all(isinstance(z,dict) and str(z.get('id','')).startswith('vi-category-') for z in zooms)
    authored=patch.get('dataZoom')
    authored_items=authored if isinstance(authored,list) else [authored] if isinstance(authored,dict) else []
    existing_ids={z.get('id') for z in (option.get('dataZoom') or []) if isinstance(z,dict)}
    # Naming the generated windows updates those windows. A new collection replaces them.
    addresses_generated=bool(authored_items) and all(isinstance(z,dict) and z.get('id') in existing_ids for z in authored_items)
    release_category_zoom=generated_category_window(option) and bool(authored_items) and not addresses_generated
    for key,value in patch.items():
        if release_category_zoom and key=='dataZoom':
            incoming=deepcopy(value if isinstance(value,list) else [value])
            out['dataZoom']=incoming if isinstance(value,list) or isinstance(option.get('dataZoom'),list) else incoming[0]
            continue
        if key not in components or not isinstance(value,(dict,list)):
            out=combine(out,{key:value});continue
        if isinstance(value,list) and not value:out[key]=[];continue
        old=out.get(key);was_list=isinstance(old,list)
        existing=list(old) if was_list else [old] if isinstance(old,dict) else []
        incoming=value if isinstance(value,list) else [value]
        for i,part in enumerate(incoming):
            at=None
            if isinstance(part,dict):
                for identity in (('id',) if 'id' in part else ('name',)):
                    if identity in part:
                        hits=[j for j,x in enumerate(existing) if isinstance(x,dict) and x.get(identity)==part[identity]]
                        if len(hits)==1:at=hits[0];break
            if at is None:
                structural=key in ('series','dataset','xAxis','yAxis','radiusAxis','angleAxis','singleAxis','parallelAxis','xAxis3D','yAxis3D','zAxis3D')
                named_new=isinstance(part,dict) and 'id' in part and any(isinstance(x,dict) and 'id' in x for x in existing)
                at=len(existing) if named_new and not structural else i
            while len(existing)<=at:existing.append({})
            existing[at]=combine(existing[at],part) if isinstance(existing[at],dict) and isinstance(part,dict) else deepcopy(part)
        out[key]=existing if was_list or isinstance(value,list) else existing[0]
    if release_category_zoom and isinstance(out.get('grid'),dict):
        out['grid']=dict(out['grid'],viCategoryAuto=False)
    return out


class Theme:
    """A reusable immutable value backed by VI's existing portable design contract."""
    __slots__ = ('_name', '_registry')
    def __init__(self, name, registry):
        object.__setattr__(self, '_name', name)
        object.__setattr__(self, '_registry', DesignRegistry(registry.to_dict()))
    def __setattr__(self, name, value):
        raise AttributeError('Theme is immutable; derive another with Theme(..., extends=theme)')
    @property
    def name(self): return self._name
    def inspect(self): return self._registry.inspect(self.name)
    def save(self, path, *, overwrite=False):
        if type(overwrite) is not bool:raise VIError('VI_SAVE: overwrite requires a boolean')
        path=Path(path)
        if path.exists() and not overwrite:raise VIError('VI_SAVE: file exists; choose overwrite=True')
        payload=self._registry.to_dict();payload['entries']={self.name:self.inspect()}
        path.write_text(json.dumps(payload,indent=2),encoding='utf-8')
        return path

def theme(name='studio', *, extends=None, colors=None, font_family=None, font_size=None,
          mode=None, style=None, fill=None, contrast=None, spacing=None, labels=None,
          interaction=None, native=None, background=None, foreground=None, grid_color=None,
          grid_type=None, title_size=None, line_width=None, corner_radius=None, selection_color=None):
    """Inspect, derive or reopen one theme. Pass the returned value as theme=."""
    if native is not None and not isinstance(native,dict):raise VIError('VI_THEME: native requires an object')
    from .theme_tokens import token_patch, option_tokens
    semantic=token_patch(background=background,foreground=foreground,grid_color=grid_color,grid_type=grid_type,
        title_size=title_size,line_width=line_width,corner_radius=corner_radius,selection_color=selection_color,
        font_family=font_family,font_size=font_size)
    if semantic:native=merge(semantic,native or {})
    if isinstance(name,Theme):
        if any(v is not None for v in (extends,colors,font_family,font_size,mode,style,fill,contrast,spacing,labels,interaction,native)):raise VIError('VI_THEME: supply the parent once')
        return name
    if not isinstance(name,(str,Path)) or not str(name):raise VIError('VI_THEME: a theme name or JSON path is required')
    name=str(name)
    settings={k:v for k,v in dict(colors=colors,font_family=font_family,font_size=font_size,mode=mode,
        style=style,fill=fill,contrast=contrast,spacing=spacing,labels=labels,interaction=interaction).items() if v is not None}
    if name.lower().endswith('.json'):
        if settings or extends is not None or native is not None:raise VIError('VI_THEME: reopen a file, then derive a named theme')
        registry=DesignRegistry.open(name);entries=registry.inspect()
        if len(entries)!=1:raise VIError('VI_THEME: a reusable theme file must contain exactly one entry')
        return Theme(next(iter(entries)),registry)
    registry=extends._registry if isinstance(extends,Theme) else designs()
    parent=extends.name if isinstance(extends,Theme) else extends
    if parent is None and not settings and native is None:
        registry.get(name);return Theme(name,registry)
    parent=parent or (name if name in registry.inspect() else 'studio')
    if native:
        inherited=registry.inspect(parent).get('settings',{}).get('native',{})
        settings['native']=merge(inherited,option_tokens(native))
    registry=registry.register(name,value=settings,extends=parent,replace=name in registry.inspect(),native=native)
    return Theme(name,registry)

def _theme_design(value, design_value=None, registry=None):
    if value is None:return design_value,registry
    if design_value is not None:raise VIError('VI_THEME: supply theme or design, not both')
    if not isinstance(value,Theme):
        if isinstance(value, str) and not value.lower().endswith('.json'):
            if registry is None:
                curated = _chart_defaults()
                if value in curated._records:
                    return value, curated
            elif value in registry.inspect():
                return value, registry
        value=theme(value)
    payload=designs().to_dict()
    if registry is not None:payload['entries'].update(registry.to_dict()['entries'])
    payload['entries'].update(value._registry.to_dict()['entries'])
    return value.name,DesignRegistry(payload)
