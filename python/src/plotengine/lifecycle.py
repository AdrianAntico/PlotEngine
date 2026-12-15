"""Prefix-free access to the existing archive and live lifecycle."""
from pathlib import Path
from typing import Literal
from .guide_params import GuideParams, _guide_value
from .display_params import DisplayBreakpointParams,DisplayAspectParams,_layout_collection_value
from ._configuration import ComponentsParams

def Save(chart, path: str | Path, overwrite: bool=False):
    """Save an editable chart, composition or Theme to a portable local archive.

    Existing destinations require overwrite=True. Open(path) restores supplied
    tables and authored settings. For acknowledged live state use Snapshot(live)
    first; camera pose and callback execution trust are not archived.
    """
    return chart.save(path,overwrite=overwrite)

def Open(path: str | Path):
    from .core import open_chart
    import re
    with Path(path).open('rb') as stream:header=stream.read(512)
    if re.search(rb'"contract"\s*:\s*"plotengine.designs"',header):
        from .design import theme
        return theme(str(path))
    return open_chart(path)

def AssetSources():
    """Return ordered scripts and installed resource handles for offline embedding."""
    from importlib.resources import files
    scripts = ['vi-layout.js', 'python-mount.js', 'echarts.min.js', 'echarts-gl.min.js', 'vi-selection.js', 'vi-live.js', 'vi-player.js', 'vi-resize.js', 'vi-table.js', 'plotengine.js', 'pe-application.js']
    notices = ['LICENSE', 'LICENSE.echarts', 'NOTICE.echarts', 'LICENSE.echarts-gl']
    root = files('plotengine').joinpath('assets')
    return {'scripts': scripts, 'sources': {name: root.joinpath(name) for name in scripts + notices}}


def Assets(path: str | Path, overwrite: bool=False):
    """Copy the browser runtime a host page loads before ``VIPython.mount``.

    ``path`` is a directory. The returned ``scripts`` list is the load order.
    ECharts GL is included so a later 3D chart can mount without a second copy.
    An existing file with different bytes is refused unless ``overwrite`` is true.
    """
    from ._data import VIError
    inventory = AssetSources()
    scripts = inventory['scripts']
    path = Path(path)
    if path.exists() and not path.is_dir():
        raise VIError('VI_ASSETS: path is a file; supply a directory')
    path.mkdir(parents=True, exist_ok=True)
    written = []
    for name, source in inventory['sources'].items():
        data = source.read_bytes()
        dest = path / name
        if dest.exists() and dest.read_bytes() != data and not overwrite:
            raise VIError('VI_ASSETS: existing file differs; choose a new directory or overwrite=True')
        if not dest.exists() or dest.read_bytes() != data:
            dest.write_bytes(data)
        written.append(name)
    return {'path': str(path.resolve()), 'scripts': scripts, 'files': written}


def Mount(chart, *, separate_readers=False):
    """Return the record a host page passes to ``VIPython.mount``.

    Insert ``markup`` into the host document, load :func:`Assets`, then call
    ``VIPython.install(host)`` and ``VIPython.mount(element, chart)`` for each
    entry of ``charts``. ``json`` is that record without this ``json`` field,
    using the same numeric and callback encoding as ``Export``. One leaf keeps
    a resize frame inside a host page. A display mounts one element per chart.
    Supplied tables are not copied.

    With separate_readers=True, the returned documents list holds the original
    reader HTML outside the JSON. After mounting, assign each sandboxed iframe
    its indexed document using frame.srcdoc = documents[+frame.dataset.document].
    Use this for hosts that pool assets across multiple connected displays.
    """
    from .display import mount_record
    return mount_record(chart, separate_readers=separate_readers)


def Export(chart, path: str | Path, overwrite: bool=False, *, format: str='html', PptxFrameParams=None, SlideExportParams=None):
    """Export a retained chart as HTML or one editable PowerPoint slide.

    format='html' (the default) writes the existing self-contained browser
    folder. The folder contains index.html and local native assets. Existing
    destinations refuse unless overwrite=True. format='pptx' writes one 16:9
    slide and a sibling ``<name>.slides.json`` manifest. The frame defaults
    to the slide minus a half-inch margin. See docs-site/source/docs/SLIDES.md.
    """
    if format == 'html':
        if PptxFrameParams is not None or SlideExportParams is not None:
            from .slides import SlidesError
            raise SlidesError('SLIDES_UNSUPPORTED', 'slide parameters belong to format="pptx"')
        return chart.export(path, overwrite=overwrite)
    if format != 'pptx':
        from .slides import SlidesError
        raise SlidesError('SLIDES_UNSUPPORTED', 'Export.format is html or pptx')
    from .slides import export_pptx
    return export_pptx(chart, path, overwrite=overwrite, frame=PptxFrameParams, options=SlideExportParams)

def PlotOption(chart):
    from .experience import Composition
    from ._panels import ReaderPanel
    if isinstance(chart,ReaderPanel):return None
    if isinstance(chart,Composition):return [PlotOption(child) for child in chart.charts]
    return chart.option

def Live(chart, host: str='127.0.0.1', port: int=0):
    from .live import LiveSession
    return LiveSession(chart,host=host,port=port)

def State(handle):
    return handle.state()


def Display(charts, columns: int | None=2, layout=None, widths=None, breakpoints: DisplayBreakpointParams | ComponentsParams | None=None, ids=None, gap: int=18, min_column: int=280, row_height: int=220, aspects: DisplayAspectParams | ComponentsParams | None=None, theme=None, height='auto', width='100%', kind: Literal['board','tabs','sections']='board', titles: list[str] | None=None, link_by: str | list[str] | None=None, link_aggregate: str | None=None, link_selection: Literal["single","multiple"]="single", link_marks: list[dict[str, list[str]] | None] | None=None):
    """Arrange charts, TableEngine tables, TextEngine text and DiagramEngine documents.

    Pass a sequence or mapping of titles to objects. Each companion keeps its
    authored theme and uses its installed renderer for offline HTML.
    Set link_by to a text column or list of columns. Selections intersect across columns. Repeated table keys are allowed.
    For unnamed marks pass link_marks=[{"Store": labels}, None], one slot per plot.
    Set link_aggregate to sum, mean, min, max or count for dynamic group bars.
    With link_selection="multiple", the first chart for each column stays visible as a selector. Use
    kind="tabs" for a single visible view, or "sections" for a vertical report.
    """
    from .experience import Display as _display, Composition
    if kind not in ('board','tabs','sections'):raise ValueError('Display.kind is board, tabs or sections')
    if kind!='board' and any(v is not None for v in (layout,widths,breakpoints,aspects)):raise ValueError('Grid placement belongs to a board; nest Display(kind=board) inside tabs/sections')
    breakpoints=_layout_collection_value(breakpoints,'breakpoints')
    aspects=_layout_collection_value(aspects,'aspects')
    from ._panels import ReaderPanel, owner, link_panels
    if owner(charts):
        charts=[charts]
    if isinstance(charts,dict):
        if ids is not None:raise ValueError('Named charts already provide stable ids')
        ids=list(charts);charts=list(charts.values())
    if not isinstance(charts,(list,tuple)):charts=[charts]
    charts=[ReaderPanel.capture(item) for item in charts]
    if link_marks is not None or link_by is not None or link_aggregate is not None or link_selection != "single":
        link_panels(charts, link_by, link_aggregate, link_selection, link_marks)
    # Explicit board titles are panel headers. They reuse the grouped-grid header
    # and do not write the child chart title. Omitted titles stay selectors only.
    board=_display(*charts,columns=columns,titles=titles or ids,layout=layout,widths=widths,breakpoints=breakpoints,ids=ids,gap=gap,min_column=min_column,row_height=row_height,aspects=aspects,theme=theme,height=height,width=width,_partitioned=kind=='board' and titles is not None)
    if kind=='board':return board
    return Composition(list(board.charts),kind=kind,columns=columns,titles=board.titles,height=height,width=width,**board._placement_args)


def Trust(enabled: bool=True):
    """Explicit context-local permission for caller-authored native JS; never archived."""
    from .core import configure
    return configure(trust=enabled)


def World(data, views, *, time: str, keys: str | list[str], scenario=None, columns: int=2, titles=None, interval: int=1000, loop: bool=False, autoplay: bool=False, show_controls: bool=True, index: int=1, frame_order: str='time', playback_group=None, selection_group=None, linked_selection: bool=True, GuideParams: GuideParams | None=None, holding=None, emphasize: str='none', description=None, caption=None, height: int=460, width='100%'):
    from .experience import World as _world
    if not isinstance(views,(list,tuple)):views=[views]
    return _world(data,*views,time=time,keys=keys,scenario=scenario,columns=columns,titles=titles,interval=interval,loop=loop,autoplay=autoplay,show_controls=show_controls,index=index,frame_order=frame_order,playback_group=playback_group,selection_group=selection_group,linked_selection=linked_selection,guide=_guide_value(GuideParams),holding=holding,emphasize=emphasize,description=description,caption=caption,height=height,width=width)

def Play(handle, *, index: int=0, interval=None, loop=None, timeout: float=10):return handle.play(index=index,interval=interval,loop=loop,timeout=timeout)
def Pause(handle, *, index: int=0, timeout: float=10):return handle.pause(index=index,timeout=timeout)
def Step(handle, delta: int=1, *, index: int=0, timeout: float=10):return handle.step(delta,index=index,timeout=timeout)
def Rewind(handle, *, index: int=0, timeout: float=10):return handle.rewind(index=index,timeout=timeout)
def Seek(handle, frame=None, *, time=None, scenario=None, index: int=0, timeout: float=10):
    from .core import _UNSET
    return handle.seek(frame,time=_UNSET if time is None else time,scenario=_UNSET if scenario is None else scenario,index=index,timeout=timeout)
def Snapshot(handle, *, timeout: float=10):return handle.snapshot(capture_position=True,timeout=timeout)


def DataOnlyOption(data, *, kind: str='interval', label=None, estimate=None, lower=None, upper=None, x=None, y=None, reference=None, title=None):
    """Existing callback-free native representation of supplied interval/diagnostic values."""
    from .data_only import data_only_option
    return data_only_option(data,kind=kind,label=label,estimate=estimate,lower=lower,upper=upper,x=x,y=y,reference=reference,title=title)
