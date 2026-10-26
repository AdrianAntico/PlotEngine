"""Retained Python chart lifecycle. Rendering and live application are explicit."""
from __future__ import annotations
from copy import deepcopy
from dataclasses import dataclass
import json
from pathlib import Path
from typing import Any
from zipfile import ZipFile, ZIP_DEFLATED, BadZipFile
import polars as pl
from ._data import VIError, encode_frame, decode_frame
from .design import merge, design_option, DesignRegistry

@dataclass(frozen=True)
class JS:
    """Explicit trusted JavaScript expression. Ordinary strings are never executed."""
    javascript: str


def dumps(value: Any) -> str:
    def default(v):
        if isinstance(v, JS): return {'javascript':v.javascript}
        raise TypeError(f'VI_JSON: unsupported {type(v).__name__}')
    return json.dumps(value,default=default,ensure_ascii=False,allow_nan=False,separators=(',',':')).replace('<','\u003c').replace('\u2028','\u2028').replace('\u2029','\u2029')

_UNSET = object()

def _axes(option: dict, patch: dict) -> dict:
    out = dict(option)
    for k,v in patch.items():
        if k in ('xAxis','yAxis') and k not in out and any(t in out for t in ('xAxis3D','yAxis3D')): continue
        if k in ('xAxis','yAxis') and isinstance(out.get(k),list) and isinstance(v,dict): out[k]=[merge(a,v) for a in out[k]]
        elif isinstance(out.get(k),dict) and isinstance(v,dict): out[k]=merge(out[k],v)
        else: out[k]=deepcopy(v)
    return out

class Chart:
    """Immutable edits produce retained charts; they do not update a live browser."""
    def __init__(self, option: dict, *, controls: dict | None = None, metadata: dict | None = None,
                 recipe: dict | None = None, datasets: dict[str,pl.DataFrame] | None = None,
                 frames: dict | None = None, width: str | int = '100%', height: str | int = 460,
                 designs: DesignRegistry | None = None):
        if not isinstance(option,dict): raise VIError('VI_OPTION: native option object required')
        self._option=option; self._controls=controls or {}; self._metadata=metadata or {}
        self._recipe=recipe; self._datasets=datasets or {};self._frames=frames
        self._frame_ops=[]
        self.width=width;self.height=height;self._designs=designs or DesignRegistry()
    @property
    def option(self) -> dict: return deepcopy(self._option)
    @property
    def metadata(self) -> dict: return deepcopy(self._metadata)
    def inspect(self) -> dict:
        return dict(family=self._recipe.get('family','native') if self._recipe else 'native',binding='retained; no live browser update',
                    series=[dict(id=s.get('id'),type=s.get('type')) for s in self._option.get('series',[])],
                    datasets={k:{'rows':v.height,'schema':{n:str(t) for n,t in v.schema.items()}} for k,v in self._datasets.items()},
                    metadata=self.metadata,frames=len(self._frames['frames']) if self._frames else 0)
    def customize(self, *, title: Any = _UNSET, x_label: Any = _UNSET, y_label: Any = _UNSET,
                  secondary_label: Any = _UNSET, legend: Any = _UNSET, tooltip: Any = _UNSET,
                  palette: Any = _UNSET, font_size: Any = _UNSET, font_family: Any = _UNSET,
                  background: Any = _UNSET, foreground: Any = _UNSET, padding: Any = _UNSET,
                  labels: Any = _UNSET, zoom: Any = _UNSET, xlim: Any = _UNSET, ylim: Any = _UNSET,
                  x_formatter: Any = _UNSET, y_formatter: Any = _UNSET, description: Any = _UNSET,
                  design: Any = _UNSET, on_click: Any = _UNSET, on_hover: Any = _UNSET,
                  native: dict | None = None) -> 'Chart':
        values={k:v for k,v in locals().items() if k not in ('self','native') and v is not _UNSET}
        patch={}; controls=dict(self._controls)
        if 'design' in values:
            d=values['design'];d=self._designs.get(d) if isinstance(d,str) else d
            patch=design_option(d)
        if title is not _UNSET: patch=merge(patch,{'title':{'text':title or ''}})
        for n,k in [('x_label','xAxis'),('y_label','yAxis'),('x_formatter','xAxis'),('y_formatter','yAxis')]:
            if n in values:
                p={'name':values[n] or ''} if n.endswith('label') else {'axisLabel':{'formatter':values[n]}}
                patch=merge(patch,{k:p})
                if k+'3D' in self._option: patch[k+'3D']=deepcopy(p)
        for n,key in [('font_size','fontSize'),('font_family','fontFamily'),('foreground','color')]:
            if n in values: patch.setdefault('textStyle',{})[key]=values[n]
        if foreground is not _UNSET:
            for axis in ('xAxis','yAxis','xAxis3D','yAxis3D','zAxis3D'):
                if axis in self._option: patch[axis]=merge(patch.get(axis,{}),dict(axisLabel=dict(color=foreground),nameTextStyle=dict(color=foreground)))
        for n,key in [('legend','legend'),('tooltip','tooltip'),('background','backgroundColor'),('palette','color')]:
            if n in values: patch[key]={'show':bool(values[n])} if n in ('legend','tooltip') else values[n]
        if padding is not _UNSET:
            if isinstance(padding,(int,float)): patch['grid']={k:padding for k in ('top','right','bottom','left')}
            elif isinstance(padding,dict): patch['grid']=padding
            else: raise VIError('VI_PADDING: supply a number or named grid padding')
        for n,axis in [('xlim','xAxis'),('ylim','yAxis')]:
            if n in values:
                v=values[n]
                if v is not None and len(v)!=2: raise VIError('VI_LIMITS: supply two limits or None')
                patch[axis]=merge(patch.get(axis,{}),dict(min=v[0] if v else None,max=v[1] if v else None))
        if description is not _UNSET: patch['aria']=dict(enabled=True,label=dict(description=description or ''))
        if zoom is not _UNSET: patch['dataZoom']=[dict(type='inside'),dict(type='slider')] if zoom else []
        out=_axes(self._option,patch)
        if labels is not _UNSET:
            out['series']=[merge(s,dict(label=dict(show=bool(labels)))) for s in out.get('series',[])]
        if secondary_label is not _UNSET:
            axes=out.get('yAxis',{});axes=axes if isinstance(axes,list) else [axes]
            if len(axes)<2: axes=[*axes,dict(type='value')]
            out['yAxis']=[axes[0],merge(axes[1],dict(name=secondary_label or '')),*axes[2:]]
        for n,event in [('on_click','click'),('on_hover','mouseover')]:
            if n in values:
                fn=values[n]
                if fn is not None and not isinstance(fn,JS): raise VIError('VI_CALLBACK: wrap trusted JavaScript with vi.JS')
                controls['on']=[v for v in controls.get('on',[]) if v['event']!=event]
                if fn is not None: controls['on'].append(dict(event=event,handler=fn,query=None))
        out=merge(out,merge(self._recipe.get('native',{}) if self._recipe else {},native or {}))
        recipe=deepcopy(self._recipe)
        if recipe:
            recipe['args']=merge(recipe.get('args',{}),{k:v for k,v in values.items() if k!='design'})
            if 'design' in values:
                if isinstance(values['design'],str): recipe['design']=values['design'];recipe['style']={}
                else: recipe['design']=None;recipe['style']=deepcopy(values['design'] or {})
            recipe['native']=merge(recipe.get('native',{}),native or {})
        result=Chart(out,controls=controls,metadata=self._metadata,recipe=recipe,datasets=self._datasets,frames=self._frames,width=self.width,height=self.height,designs=self._designs)
        if self._frames:
            if native and any(k in native for k in ('dataset','series')):raise VIError('VI_FRAME_STYLE: rebuild supplied frames for native data/series changes')
            ops=[]
            def delta(a,b,path):
                if a is b:return
                if path and path[0] in ('dataset',):return
                if len(path)>2 and path[0]=='series' and path[2] in ('data','encode','datasetIndex','id','type'):return
                if isinstance(a,dict) and isinstance(b,dict):
                    for k in set(a)|set(b):
                        if k not in b:ops.append(dict(path=path+[k],remove=True))
                        else:delta(a.get(k),b[k],path+[k])
                elif isinstance(a,list) and isinstance(b,list) and len(a)==len(b):
                    for i,(x,y) in enumerate(zip(a,b)):delta(x,y,path+[str(i)])
                elif a!=b:ops.append(dict(path=path,value=b,remove=False))
            delta(self._option,out,[])
            prior=list(self._frame_ops)
            for op in ops:
                prior=[old for old in prior if old['path'][:len(op['path'])]!=op['path']];prior.append(op)
            result._frame_ops=prior
        return result
    def to_spec(self) -> dict:
        value=deepcopy(self._recipe) if self._recipe else dict(contract='visualizationintelligence.spec',version='1.0',family='native',native=self.option,interactions=deepcopy(self._controls))
        args=value.get('args',{})
        if 'tooltip' in args:value['native']=merge(value.get('native',{}),{'tooltip':{'show':args.pop('tooltip')}})
        for name,prefix in [('xlim','x'),('ylim','y')]:
            if name in args:
                limits=args.pop(name);args[prefix+'_min']=limits[0] if limits else None;args[prefix+'_max']=limits[1] if limits else None
        return json.loads(dumps(value))
    def update(self, data: Any = None, **settings: Any) -> 'Chart':
        if data is None: return self.customize(**settings)
        if not self._recipe or not self._recipe.get('data'): raise VIError('VI_UPDATE: retained recipe has no primary data mapping')
        from .spec import from_spec
        from ._data import frame
        datasets=dict(self._datasets);datasets[self._recipe['data']]=frame(data)
        return from_spec(self.to_spec(),datasets,designs=self._designs).customize(**settings)
    def save(self, path: str | Path, *, overwrite: bool = False) -> Path:
        path=Path(path)
        if path.exists() and not overwrite: raise FileExistsError(path)
        path.parent.mkdir(parents=True,exist_ok=True)
        # Storage envelope only: authoritative spec remains the shared 1.0 contract.
        payload={'spec':self.to_spec(),'designs':self._designs._entries,'width':self.width,'height':self.height,
                 'datasets':{k:encode_frame(v) for k,v in self._datasets.items()}}
        import os,tempfile
        fd,tmp=tempfile.mkstemp(dir=path.parent,suffix='.vi.tmp');os.close(fd)
        try:
            with ZipFile(tmp,'w',ZIP_DEFLATED) as z: z.writestr('visualization.json',dumps(payload))
            os.replace(tmp,path)
        finally:
            if Path(tmp).exists(): Path(tmp).unlink()
        return path
    def to_html(self, *, inline: bool = True) -> str:
        from .display import html_document
        return html_document(self,inline=inline)
    def export(self, path: str | Path, *, overwrite: bool = False) -> Path:
        from .display import export
        return export(self,path,overwrite=overwrite)
    def show(self) -> None:
        import webbrowser,tempfile
        path=Path(tempfile.mkdtemp(prefix='vi-'))/'index.html';self.export(path);webbrowser.open(path.as_uri())
    def _repr_html_(self) -> str:
        from html import escape
        return '<iframe title="VisualizationIntelligence interactive visualization" style="border:0;width:100%;height:'+str(self.height if isinstance(self.height,int) else 500)+'px" srcdoc="'+escape(self.to_html(),quote=True)+'"></iframe>'
    def serve(self, *, port: int = 0, host: str = '127.0.0.1'):
        from .live import LiveSession
        return LiveSession(self,port=port,host=host)

def open_chart(path: str | Path) -> Chart:
    from .spec import from_spec
    try:
        with ZipFile(path) as z: p=json.loads(z.read('visualization.json'))
    except (ValueError,KeyError,OSError,BadZipFile) as e: raise VIError('VI_OPEN: expected an editable VI archive, not an exported HTML snapshot') from e
    chart=from_spec(p['spec'],{k:decode_frame(v) for k,v in p['datasets'].items()},designs=DesignRegistry(p['designs']))
    chart.width=p.get('width','100%');chart.height=p.get('height',460);return chart
