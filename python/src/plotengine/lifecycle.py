"""Prefix-free access to the existing archive and live lifecycle."""
from pathlib import Path

def Save(chart, path: str | Path, overwrite: bool=False):
    return chart.save(path,overwrite=overwrite)

def Open(path: str | Path):
    from .core import open_chart
    return open_chart(path)

def Export(chart, path: str | Path, overwrite: bool=False):
    return chart.export(path,overwrite=overwrite)

def PlotOption(chart):
    return chart.option

def Live(chart, host: str='127.0.0.1', port: int=0):
    from .live import LiveSession
    return LiveSession(chart,host=host,port=port)

def State(handle):
    return handle.state()


def Display(charts, columns: int | None=2, layout=None, widths=None, breakpoints=None, ids=None, gap: int=18, min_column: int=280, row_height: int=220, aspects=None, theme=None, height='auto', width='100%'):
    from .experience import Display as _display
    if isinstance(charts,dict):
        if ids is not None:raise ValueError('Named charts already provide stable ids')
        ids=list(charts);charts=list(charts.values())
    if not isinstance(charts,(list,tuple)):charts=[charts]
    return _display(*charts,columns=columns,layout=layout,widths=widths,breakpoints=breakpoints,ids=ids,gap=gap,min_column=min_column,row_height=row_height,aspects=aspects,theme=theme,height=height,width=width)
