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
from ._panels import ReaderPanel
from ._data import VIError

_BASE=['vi-layout.js','python-mount.js','echarts.min.js','vi-selection.js','vi-live.js','vi-player.js','vi-resize.js', 'vi-table.js', 'plotengine.js']

def chart_payload(chart: Chart) -> dict:
    if isinstance(chart,Composition):raise VIError('VI_LIVE: update individual chart indices with update_many; replacing the DOM composition is not supported')
    out=dict(option=chart._option,controls=chart._controls,metadata=chart._metadata)
    if chart._frames:out['frames']=chart._frames
    if getattr(chart,'_selection_keys',None) is not None:out['view_state']=dict(version=1,selection=list(chart._selection_keys))
    if getattr(chart,'_frame_ops',None):out['frame_ops']=chart._frame_ops
    out['evals']=eval_paths(out)
    return out

def _page_style(chart: Chart) -> str:
    """Ephemeral chrome from existing native appearance, never scientific state."""
    import re
    leaves=[]
    def walk(node):
        if isinstance(node,Composition):
            for child in node.charts:walk(child)
        elif not isinstance(node,ReaderPanel):leaves.append(node._option)
    walk(chart)
    def color(value,fallback):
        if isinstance(value,str) and re.fullmatch(r'#[0-9a-fA-F]{6}',value):return value
        return fallback
    option=leaves[0] if leaves else {}
    papers=[color(o.get('backgroundColor'),'#ffffff') for o in leaves]
    paper=max(dict.fromkeys(papers),key=papers.count) if papers else '#ffffff'
    option=next((o for o,p in zip(leaves,papers) if p==paper),option)
    rgb=lambda c:tuple(int(c[i:i+2],16) for i in (1,3,5))
    dark=sum(v*w for v,w in zip(rgb(paper),(.299,.587,.114)))<140
    ink=color(option.get('textStyle',{}).get('color'),'#edf3fc' if dark else '#172d4a')
    palette=option.get('color') or ['#2563eb'];accent=palette[0] if isinstance(palette,list) else palette
    if isinstance(accent,dict):accent=(accent.get('colorStops') or [{}])[0].get('color')
    accent=color(accent,'#7dd3fc' if dark else '#2458a6')
    def blend(a,b,t):return '#'+''.join(f'{round(x*(1-t)+y*t):02x}' for x,y in zip(rgb(a),rgb(b)))
    font=option.get('textStyle',{}).get('fontFamily','system-ui,sans-serif')
    if not isinstance(font,str) or not re.fullmatch(r'[a-zA-Z0-9 ,_\-]+',font):font='system-ui,sans-serif'
    active='#101a2e' if sum(v*w for v,w in zip(rgb(accent),(.299,.587,.114)))>160 else '#ffffff'
    values={'canvas':blend(paper,'#000000' if dark else ink,.14 if dark else .035),'surface':paper,'ink':ink,'muted':blend(paper,ink,.68),'border':blend(paper,ink,.17),'soft':blend(paper,ink,.055),'accent':accent,'active-ink':active,'font':font}
    return ';'.join('--vi-'+k+':'+v for k,v in values.items())

_COMPOSITION_BEHAVIOR = """
document.querySelectorAll('[data-vi-tabs]').forEach(function(root){
  var buttons=[].slice.call(root.querySelectorAll('[role=tab]')).filter(function(b){return b.closest('[data-vi-tabs]')===root;});
  var panels=[].slice.call(root.querySelectorAll('[role=tabpanel]')).filter(function(p){return p.closest('[data-vi-tabs]')===root;});
  function show(index){
    buttons.forEach(function(b,i){var on=i===index;b.setAttribute('aria-selected',on?'true':'false');b.tabIndex=on?0:-1;});
    panels.forEach(function(p,i){p.hidden=i!==index;});
    if(panels[index]) void panels[index].offsetWidth;
    window.dispatchEvent(new Event('resize'));
  }
  buttons.forEach(function(b,i){
    b.addEventListener('click',function(){show(i);});
    b.addEventListener('keydown',function(e){
      var next=null;
      if(e.key==='ArrowRight') next=(i+1)%buttons.length;
      else if(e.key==='ArrowLeft') next=(i+buttons.length-1)%buttons.length;
      else if(e.key==='Home') next=0;
      else if(e.key==='End') next=buttons.length-1;
      if(next!==null){e.preventDefault();show(next);buttons[next].focus();}
    });
  });
});
document.querySelectorAll('details').forEach(function(node){
  node.addEventListener('toggle',function(){void node.offsetWidth;window.dispatchEvent(new Event('resize'));});
});
"""

def _page_ink(chart: Chart) -> tuple[str,str]:
    values=dict(pair.split(':',1) for pair in _page_style(chart).split(';'))
    return values['--vi-canvas'],values['--vi-ink']

def _css_length(value, fallback: str) -> str:
    if isinstance(value, bool):
        return fallback
    if isinstance(value, (int, float)):
        return (str(int(value)) if value == int(value) else str(value)) + 'px'
    if value is None or value in ('', 'auto', '100%'):
        return fallback
    return str(value)

def _standalone_shell(chart: Chart, inner: str, resize: str = 'standalone') -> str:
    """Initial presentation box only. The chart element itself stays at 100%."""
    width=_css_length(getattr(chart, 'width', None), '100%')
    height=_css_length(getattr(chart, 'height', None), '460px')
    return '<div class="vi-resize-host" data-vi-resize="'+resize+'" style="position:relative;box-sizing:border-box;width:'+escape(width,quote=True)+';height:'+escape(height,quote=True)+';min-width:160px;min-height:120px;border:1px solid #2458a659;border-radius:12px">'+inner+'</div>'

def _compose(chart: Chart, *, leaf_overrides: list[Chart] | None=None, id_prefix: str='vi-python-', documents=None) -> tuple[str,list[dict],list[str]]:
    records=[];count=0;groups=0;layout_css=[]
    def node(c,fill=False):
        nonlocal count,groups
        if isinstance(c, ReaderPanel):
            if isinstance(documents, _BundleDocuments):
                return documents.render(c)
            return c.markup(documents)
        if isinstance(c,Composition):
            # Allocate the existing DOM composition identity before recursion.
            # Leaf counts are not unique identities for nested tab containers.
            group=groups;groups+=1
            children=[]
            for i,(title,child) in enumerate(zip(c.titles,c.charts)):
                body=node(child,fill=c.kind=='board');panel=f'vi-panel-{group}-{i}'
                ratio=c._placement_args['aspects'].get(c.ids[i])
                if ratio is not None:body='<div class="vi-layout-viewport" style="aspect-ratio:'+str(ratio)+'">'+body+'</div>'
                if c.kind=='sections':
                    if not isinstance(child, Composition):
                        body='<div class="vi-resize-section" style="position:relative;height:'+_css_length(getattr(child,'height',None),'460px')+'">'+body+'</div>'
                    children.append('<details open><summary>'+escape(title)+'</summary>'+body+'</details>')
                elif c.kind=='tabs':children.append((panel,title,body,_css_length(None if isinstance(child, Composition) else getattr(child,'height',None),'460px')))
                else:
                    if c.partitioned:
                        from ._layout import height_hint
                        heading=panel+'-group';minimum=0 if ratio is not None else (c.height if type(c.height) in (int,float) else height_hint(child))
                        header='<h3 class="vi-partition-header" id="'+heading+'" dir="auto">'+escape(title)+'</h3>'
                        body=header+'<div class="vi-layout-viewport vi-partition-body" style="min-height:'+str(minimum)+'px">'+body+'</div>'
                        attrs=' class="vi-partition" aria-labelledby="'+heading+'" style="'+escape(_page_style(c if isinstance(child,ReaderPanel) else child),quote=True)+'"'
                    else:attrs=' aria-label="'+escape(title,quote=True)+'"'
                    children.append('<section data-vi-panel="'+c.ids[i]+'"'+attrs+'>'+body+'</section>')
            if c.kind=='tabs':
                tabid='vi-tabs-'+str(group)
                buttons=''.join('<button role="tab" id="'+tabid+'-'+str(i)+'" aria-controls="'+pid+'" aria-selected="'+str(i==0).lower()+'" tabindex="'+('0' if i==0 else '-1')+'">'+escape(t)+'</button>' for i,(pid,t,*_) in enumerate(children))
                panels=''.join('<section role="tabpanel" aria-labelledby="'+tabid+'-'+str(i)+'" id="'+pid+'" style="position:relative;height:'+hint+'"'+(' hidden' if i else '')+'>'+body+'</section>' for i,(pid,_,body,hint) in enumerate(children))
                return '<div data-vi-tabs style="'+escape(_page_style(c),quote=True)+'"><div role="tablist" aria-label="'+escape(c.label,quote=True)+'">'+buttons+'</div>'+panels+'</div>'
            if c.kind=='board':
                from ._layout import board_css,height_hint
                key='vi-layout-'+str(group);container='viContainer'+str(group)
                heights=[c.height if type(c.height) in (int,float) else height_hint(x) for x in c.charts]
                layout_css.append(board_css('#'+key,container,c._placement_args,c.columns,heights))
                return '<div class="vi-layout-frame" style="container-type:inline-size;container-name:'+container+';'+escape(_page_style(c),quote=True)+'"><div id="'+key+'" class="vi-board vi-layout">'+''.join(children)+'</div></div>'
            content = ''.join(children)
            if any(isinstance(x,ReaderPanel) and x.link_by for x in c.charts):
                return '<div data-pe-sections>'+content+'</div>'
            return content
        if leaf_overrides is not None:
            if count>=len(leaf_overrides):raise VIError('VI_LIVE: mounted leaf count mismatch')
            c=leaf_overrides[count]
        ident=id_prefix+str(count);count+=1;records.append(dict(id=ident,value=chart_payload(c)))
        titles = c._option.get("title")
        if not isinstance(titles, list):
            titles = [titles]
        label = " · ".join(str(t["text"]) for t in titles if isinstance(t, dict) and t.get("text"))
        return '<div class="plotengine" id="'+ident+'" style="width:100%;height:100%;min-width:0" role="img" aria-label="'+escape(str(label or 'Interactive analytical visualization'),quote=True)+'"></div>'
    body=node(chart)
    if leaf_overrides is not None and count!=len(leaf_overrides):raise VIError('VI_LIVE: mounted leaf count mismatch')
    return body, records, layout_css

def _fragment_style(layout_css: list[str]) -> str:
    return ('.vi-partition{display:flex;flex-direction:column}.vi-partition-header{flex:0 0 auto;margin:0;padding:12px 16px;border-bottom:1px solid var(--vi-border,#e5edf5);background:var(--vi-soft,#f3f6fa);color:var(--vi-ink,#18263b);font:650 14px/1.45 var(--vi-font,system-ui,sans-serif);white-space:pre-wrap;overflow-wrap:anywhere;min-width:0}.vi-partition-body{flex:1 1 auto;min-width:0;position:relative}'
        + '\n.vi-layout>section,.vi-layout-grid>section{position:relative;min-width:0}.vi-layout-viewport{position:relative;width:100%;min-width:0}.vi-layout-viewport>.plotengine,.vi-layout>section>.plotengine,.vi-layout-cell>.plotengine{position:absolute;inset:0;width:100%!important;height:100%!important}'
        + '\n.vi-layout>section:has(>.vi-frame-controls),.vi-layout-viewport:has(>.vi-frame-controls){display:flex;flex-direction:column;min-height:0}'
        + '\n.vi-layout>section:has(>.vi-frame-controls)>.vi-frame-controls,.vi-layout-viewport:has(>.vi-frame-controls)>.vi-frame-controls{position:relative;z-index:2;flex:0 0 auto}'
        + '\n.vi-layout>section:has(>.vi-frame-controls)>.plotengine,.vi-layout-viewport:has(>.vi-frame-controls)>.plotengine{position:relative!important;inset:auto!important;flex:1 1 auto;min-height:0;width:100%!important;height:auto!important}'
        + '\n[hidden]{display:none!important}\n'+''.join(layout_css))

def _document(chart: Chart, *, inline: bool=True,live: str | None=None,leaf_overrides: list[Chart] | None=None, host: bool=False) -> tuple[str,list[str]]:
    body, records, layout_css = _compose(chart, leaf_overrides=leaf_overrides)
    if not host and not isinstance(chart, Composition):
        body=_standalone_shell(chart, body)
    scripts=list(_BASE)
    if any(any(str(s.get('type','')).endswith('3D') or s.get('type') in ('surface','flowGL','scatterGL','graphGL','linesGL') for s in r['value']['option'].get('series',[])) for r in records):
        # echarts-gl binds the already-loaded echarts global. The layout adapter stays in front of both.
        scripts.insert(scripts.index('echarts.min.js')+1,'echarts-gl.min.js')
    tags=[]
    for name in scripts:
        asset=files(__package__).joinpath('assets/'+name)
        if inline:tags.append('<script>'+asset.read_text(encoding='utf-8').replace('</script',r'<\/script')+'</script>')
        else:tags.append('<script src="assets/'+name+'"></script>')
    payload=dumps(dict(charts=records,live=live),host_trust=True)
    css="""body{margin:0;padding:20px;font:13px/1.45 var(--vi-font);color:var(--vi-ink);background:var(--vi-canvas)}*{box-sizing:border-box}[hidden]{display:none!important}
.vi-board{display:grid;grid-template-columns:repeat(var(--vi-columns),minmax(0,1fr));gap:18px}
.vi-board>section{min-width:0;background:var(--vi-surface);border:1px solid var(--vi-border);border-radius:16px;overflow:hidden;box-shadow:0 8px 28px #00000012}
button,summary{min-height:40px;cursor:pointer;font:inherit}button:focus-visible,summary:focus-visible{outline:3px solid var(--vi-accent);outline-offset:3px}
[role=tablist]{display:flex;flex-wrap:wrap;gap:6px;padding:6px;margin-bottom:18px;border:1px solid var(--vi-border);border-radius:14px;background:var(--vi-soft);width:fit-content;max-width:100%}
[role=tab]{border:1px solid transparent;color:var(--vi-muted);background:transparent;border-radius:9px;padding:10px 18px;font-weight:650;overflow-wrap:anywhere;max-width:100%}
[role=tab][aria-selected=true]{background:var(--vi-accent);color:var(--vi-active-ink);box-shadow:0 3px 10px #00000020}
details{margin-bottom:16px;border:1px solid var(--vi-border);background:var(--vi-surface);border-radius:14px;overflow:hidden}summary{padding:14px 18px;font-weight:650}
.vi-frame-controls{font-family:var(--vi-font)!important;border-radius:12px!important;box-shadow:0 4px 14px #0000000a}
.vi-frame-controls input[type=range]{accent-color:var(--vi-accent)!important}.vi-frame-controls button{transition:box-shadow .15s}.vi-frame-controls button:hover{box-shadow:inset 0 0 0 1px var(--vi-accent)}
@media(max-width:650px){body{padding:10px}.vi-board{grid-template-columns:1fr;gap:12px}[role=tablist]{margin-bottom:12px}[role=tab]{padding:8px 12px}.vi-board>section{border-radius:12px}}
@media(pointer:coarse){button,summary{min-height:44px;min-width:44px}}@media(prefers-reduced-motion:reduce){.vi-frame-controls button{transition:none}}
"""
    css+='\n.vi-partition{display:flex;flex-direction:column}.vi-partition-header{flex:0 0 auto;margin:0;padding:12px 16px;border-bottom:1px solid var(--vi-border);background:var(--vi-soft);color:var(--vi-ink);font:650 14px/1.45 var(--vi-font);white-space:pre-wrap;overflow-wrap:anywhere;min-width:0}.vi-partition-body{flex:1 1 auto;min-width:0}'
    css+='\n.vi-layout>section{position:relative}.vi-layout-viewport{position:relative;width:100%;min-width:0}.vi-layout-viewport>.plotengine{position:absolute;inset:0;width:100%!important;height:100%!important}.vi-layout>section>.plotengine{position:absolute;inset:0;width:100%!important;height:100%!important}.vi-layout>section>.vi-layout-frame{height:auto;min-height:100%}'
    # Player controls are inserted before the chart. Absolute fill would cover them.
    css+='\n.vi-layout>section:has(>.vi-frame-controls),.vi-layout-viewport:has(>.vi-frame-controls){display:flex;flex-direction:column;min-height:0}'
    css+='\n.vi-layout>section:has(>.vi-frame-controls)>.vi-frame-controls,.vi-layout-viewport:has(>.vi-frame-controls)>.vi-frame-controls{position:relative;z-index:2;flex:0 0 auto}'
    css+='\n.vi-layout>section:has(>.vi-frame-controls)>.plotengine,.vi-layout-viewport:has(>.vi-frame-controls)>.plotengine{position:relative!important;inset:auto!important;flex:1 1 auto;min-height:0;width:100%!important;height:auto!important}\n'+''.join(layout_css)
    if host:
        css+='\nhtml,body{height:100%;box-sizing:border-box}body{padding:0}'
    behavior=''
    if 'data-vi-tabs' in body or '<details' in body:
        behavior='<script>'+_COMPOSITION_BEHAVIOR+'</script>'
    sizing=' data-vi-sizing="host"' if host else ''
    return '<!doctype html><html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>PlotEngine</title><link rel="icon" href="data:,"><style>'+css+'</style>'+''.join(tags)+'</head><body style="'+escape(_page_style(chart),quote=True)+'"'+sizing+'>'+body+'<script type="application/json" id="vi-python-data">'+payload+'</script>'+behavior+'</body></html>',scripts

class _BundleDocuments(list):
    def __init__(self, bundle):
        super().__init__()
        self.bundle = bundle

    def render(self, panel):
        title, parts = self.bundle._reader(panel)
        return panel.frame(title, self, parts)


def mount_record(chart: Chart, *, separate_readers=False, bundle=None) -> dict:
    """Host-page record. ``json`` is the text a page passes to ``VIPython.mount``."""
    if type(separate_readers) is not bool:
        raise TypeError('Set separate_readers to True or False.')
    documents=_BundleDocuments(bundle) if bundle is not None else [] if separate_readers else None
    body, records, layout_css = _compose(chart, id_prefix='vi-mount-', documents=documents)
    if not isinstance(chart, Composition):
        body = _standalone_shell(chart, body, resize='frame')
    markup = '<style>'+_fragment_style(layout_css)+'</style>'+body
    scripts = list(_BASE)
    if any(any(str(s.get('type','')).endswith('3D') or s.get('type') in ('surface','flowGL','scatterGL','graphGL','linesGL') for s in r['value']['option'].get('series',[])) for r in records):
        scripts.insert(scripts.index('echarts.min.js')+1, 'echarts-gl.min.js')
    record = dict(contract='plotengine.mount', version='1.0.0', charts=records, markup=markup, scripts=scripts)
    record['json'] = dumps(dict(contract=record['contract'], version=record['version'], charts=records, markup=markup), host_trust=True)
    if separate_readers:
        record['documents']=documents
    return record

def html_document(chart: Chart, *, inline: bool=True, host: bool=False) -> str:
    if not inline:raise VIError('VI_HTML: use export(directory) to write external offline assets')
    return _document(chart,inline=True,host=host)[0]

def export(chart: Chart,path: str | Path,*,overwrite: bool=False) -> Path:
    path=Path(path);inline=path.suffix.lower()=='.html'
    index=path if inline else path/'index.html'
    if index.exists() and not overwrite:raise FileExistsError(index)
    index.parent.mkdir(parents=True,exist_ok=True)
    html,scripts=_document(chart,inline=inline)
    from importlib.metadata import distribution
    from importlib.metadata import PackageNotFoundError
    try:
        dist = distribution('plotengine')
    except PackageNotFoundError:
        dist = None
    notice_files = {p.name: dist.locate_file(p) for p in (dist.files or () if dist else ())
                    if '.dist-info/licenses/' in str(p).replace(chr(92), '/')}
    # Editable installs expose source metadata instead of wheel license paths.
    if not notice_files:
        source_root = Path(__file__).resolve().parents[2]
        notice_files = {name: source_root / name for name in ('LICENSE', 'NOTICE', 'THIRD_PARTY_NOTICES')}
    notice = 'PlotEngine package license: Apache-2.0.'
    if inline:
        from html import escape
        attribution = '\n'.join(notice_files[k].read_text(encoding='utf8') for k in ('LICENSE','NOTICE','THIRD_PARTY_NOTICES'))
        html = html.replace('</body>', '<template id="plotengine-notices">'+escape(notice+'\n'+attribution)+'</template></body>')
    else:
        notices = index.parent/'notices'
        notices.mkdir(exist_ok=True)
        for name in ('LICENSE','NOTICE','THIRD_PARTY_NOTICES'):
            (notices/name).write_bytes(notice_files[name].read_bytes())
        (index.parent/'README.txt').write_text(notice+'\nSee notices/ for licenses and attribution.\n', encoding='utf8')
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
