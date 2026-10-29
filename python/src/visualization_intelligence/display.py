"""Offline browser/notebook presentation over the canonical VI renderer."""
from __future__ import annotations
from importlib.resources import files
from html import escape
from pathlib import Path
from tempfile import NamedTemporaryFile
import hashlib
import os
from .core import Chart,dumps,eval_paths
from .experience import Composition
from ._data import VIError

_BASE=['python-mount.js','echarts.min.js','vi-selection.js','vi-live.js','vi-player.js','visualizationintelligence.js']

def chart_payload(chart: Chart) -> dict:
    if isinstance(chart,Composition):raise VIError('VI_LIVE: update individual chart indices with update_many; replacing the DOM composition is not supported')
    out=dict(option=chart._option,controls=chart._controls,metadata=chart._metadata)
    if chart._frames:out['frames']=chart._frames
    if getattr(chart,'_selection_keys',None) is not None:out['view_state']=dict(version=1,selection=list(chart._selection_keys))
    if getattr(chart,'_frame_ops',None):out['frame_ops']=chart._frame_ops
    out['evals']=eval_paths(out)
    return out

def _page_ink(chart: Chart) -> tuple[str,str]:
    papers=[]
    def walk(node):
        if isinstance(node, Composition):
            for child in node.charts: walk(child)
            return
        bg=node._option.get('backgroundColor')
        if isinstance(bg,str): papers.append(bg.lower())
    walk(chart)
    if papers and all(item=='#0f172a' for item in papers): return '#0f172a','#f1f5f9'
    return '#ffffff','#14253d'

def _document(chart: Chart, *, inline: bool=True,live: str | None=None,leaf_overrides: list[Chart] | None=None) -> tuple[str,list[str]]:
    records=[];count=0;groups=0
    def node(c):
        nonlocal count,groups
        if isinstance(c,Composition):
            # Allocate the existing DOM composition identity before recursion.
            # Leaf counts are not unique identities for nested tab containers.
            group=groups;groups+=1
            children=[]
            for i,(title,child) in enumerate(zip(c.titles,c.charts)):
                body=node(child);panel=f'vi-panel-{group}-{i}'
                if c.kind=='sections':children.append('<details open><summary>'+escape(title)+'</summary>'+body+'</details>')
                elif c.kind=='tabs':children.append((panel,title,body))
                else:children.append('<section aria-label="'+escape(title,quote=True)+'">'+body+'</section>')
            if c.kind=='tabs':
                tabid='vi-tabs-'+str(group)
                buttons=''.join('<button role="tab" id="'+tabid+'-'+str(i)+'" aria-controls="'+pid+'" aria-selected="'+str(i==0).lower()+'" tabindex="'+('0' if i==0 else '-1')+'">'+escape(t)+'</button>' for i,(pid,t,_) in enumerate(children))
                panels=''.join('<section role="tabpanel" aria-labelledby="'+tabid+'-'+str(i)+'" id="'+pid+'"'+(' hidden' if i else '')+'>'+body+'</section>' for i,(pid,_,body) in enumerate(children))
                return '<div data-vi-tabs><div role="tablist" aria-label="'+escape(c.label,quote=True)+'">'+buttons+'</div>'+panels+'</div>'
            return '<div class="vi-board" style="--vi-columns:'+str(c.columns)+'">'+''.join(children)+'</div>' if c.kind=='board' else ''.join(children)
        if leaf_overrides is not None:
            if count>=len(leaf_overrides):raise VIError('VI_LIVE: mounted leaf count mismatch')
            c=leaf_overrides[count]
        ident='vi-python-'+str(count);count+=1;records.append(dict(id=ident,value=chart_payload(c)))
        h=str(c.height)+'px' if isinstance(c.height,(int,float)) else str(c.height)
        w=str(c.width)+'px' if isinstance(c.width,(int,float)) else str(c.width)
        return '<div class="visualizationintelligence" id="'+ident+'" style="width:'+escape(w,quote=True)+';height:'+escape(h,quote=True)+';min-width:0" role="img" aria-label="'+escape(str(c._option.get('title',{}).get('text') or 'Interactive analytical visualization'),quote=True)+'"></div>'
    body=node(chart)
    if leaf_overrides is not None and count!=len(leaf_overrides):raise VIError('VI_LIVE: mounted leaf count mismatch')
    scripts=list(_BASE)
    if any(any(str(s.get('type','')).endswith('3D') or s.get('type')=='surface' for s in r['value']['option'].get('series',[])) for r in records):scripts.insert(2,'echarts-gl.min.js')
    tags=[]
    for name in scripts:
        asset=files(__package__).joinpath('assets/'+name)
        if inline:tags.append('<script>'+asset.read_text(encoding='utf-8').replace('</script',r'<\/script')+'</script>')
        else:tags.append('<script src="assets/'+name+'"></script>')
    payload=dumps(dict(charts=records,live=live),host_trust=True)
    paper,ink=_page_ink(chart)
    css='body{margin:12px;font:13px/1.45 system-ui,sans-serif;color:%s;background:%s}*{box-sizing:border-box}[hidden]{display:none!important}.vi-board{display:grid;grid-template-columns:repeat(var(--vi-columns),minmax(0,1fr));gap:16px}.vi-board>section{min-width:0}button,summary{min-height:36px;cursor:pointer}button:focus-visible,summary:focus-visible{outline:3px solid #2563eb;outline-offset:2px}[role=tablist]{display:flex;flex-wrap:wrap;gap:8px;margin-bottom:10px}[role=tab]{border:1px solid #64748b;background:white;border-radius:6px;padding:8px 14px}[role=tab][aria-selected=true]{background:#1d4ed8;color:white}details{margin-bottom:12px}summary{padding:8px}@media(max-width:650px){.vi-board{grid-template-columns:1fr}}@media(pointer:coarse){button,summary{min-height:44px;min-width:44px}}' % (ink,paper)
    return '<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>VisualizationIntelligence</title><link rel="icon" href="data:,"><style>'+css+'</style>'+''.join(tags)+'</head><body>'+body+'<script type="application/json" id="vi-python-data">'+payload+'</script></body></html>',scripts

def html_document(chart: Chart, *, inline: bool=True) -> str:
    if not inline:raise VIError('VI_HTML: use export(directory) to write external offline assets')
    return _document(chart,inline=True)[0]

def export(chart: Chart,path: str | Path,*,overwrite: bool=False) -> Path:
    path=Path(path);inline=path.suffix.lower()=='.html'
    index=path if inline else path/'index.html'
    if index.exists() and not overwrite:raise FileExistsError(index)
    index.parent.mkdir(parents=True,exist_ok=True)
    html,scripts=_document(chart,inline=inline)
    if not inline:
        assetdir=index.parent/'assets';assetdir.mkdir(exist_ok=True)
        for name in scripts:
            data=files(__package__).joinpath('assets/'+name).read_bytes();dest=assetdir/name
            if dest.exists() and dest.read_bytes()!=data:raise VIError('VI_EXPORT: existing assets differ; use a fresh output directory')
            if not dest.exists():dest.write_bytes(data)
    with NamedTemporaryFile('w',encoding='utf-8',dir=index.parent,delete=False,suffix='.tmp') as f:f.write(html);tmp=f.name
    try:os.replace(tmp,index)
    finally:
        if Path(tmp).exists():Path(tmp).unlink()
    return index
