import polars as pl
import json
import plotengine as pe

with open("card-surface3d.json", encoding="utf-8") as f:
    marks = json.load(f)
delays = pl.DataFrame(marks["columns"])

chart = pe.Surface3D(
    data=delays,
    x='hour',
    y='month',
    z='late_pct',
    SeriesParams=pe.SeriesParams(ComponentsParams=pe.ComponentsParams(pe.SeriesParams(
        shading='color',
        WireframeParams=pe.WireframeParams(LineStyleParams=pe.LineStyleParams(color='#071127', width=1.5), show=True)))),
    width=480,
    height=330,
    theme='nocturne',
    animation=False,
    backgroundColor='#071127',
    GraphicParams=pe.GraphicParams(ComponentsParams=pe.ComponentsParams(pe.GraphicParams(
        silent=True,
        StyleParams=pe.StyleParams(align='left', fill='#b5cbe8', font='bold 17px Arial', text='6 am → 9 pm', verticalAlign='top'),
        type='text',
        x=25,
        y=292,
        z=100), pe.GraphicParams(
        silent=True,
        StyleParams=pe.StyleParams(
            align='right',
            fill='#b5cbe8',
            font='bold 17px Arial',
            text='Jan → Dec in depth',
            verticalAlign='top'),
        type='text',
        x=455,
        y=292,
        z=100))),
    Grid3DParams=pe.Grid3DParams(
        bottom=0,
        boxDepth=100,
        boxHeight=72,
        boxWidth=175,
        environment='#071127',
        left=0,
        right=0,
        show=False,
        top=5,
        ViewControlParams=pe.ViewControlParams(alpha=26, beta=-24, center=[0, 0, 0], distance=234)),
    LegendParams=pe.LegendParams(show=False),
    MediaParams=pe.MediaParams(
        OptionParams=pe.OptionParams(
            Grid3DParams=pe.Grid3DParams(
                bottom=0,
                boxDepth=100,
                boxHeight=72,
                boxWidth=175,
                environment='#071127',
                left=0,
                right=0,
                show=False,
                top=5,
                ViewControlParams=pe.ViewControlParams(alpha=26, beta=-24, center=[0, 0, 0], distance=234))),
        QueryParams=pe.QueryParams(maxWidth=480)),
    TitleParams=pe.TitleParams(
        itemGap=8,
        left=17,
        subtext='NYC 2013   /   Share leaving ≥15 min late',
        SubtextStyleParams=pe.SubtextStyleParams(color='#b5cbe8', fontSize=16, fontWeight='bold'),
        text='The evening delay ridge',
        TextStyleParams=pe.TextStyleParams(color='#f2f8ff', fontSize=24, fontWeight='bold', textShadowBlur=0),
        top=11),
    ToolboxParams=pe.ToolboxParams(show=False),
    TooltipParams=pe.TooltipParams(confine=True, trigger='item'),
    VisualMapParams=pe.VisualMapParams(
        InRangeParams=pe.InRangeParams(color=['#4339cb', '#51baff', '#54f4cf', '#ffc75a', '#ff5374']),
        show=False),
    XAxis3DParams=pe.XAxis3DParams(max=21, min=6, show=False, type='value'),
    YAxis3DParams=pe.YAxis3DParams(max=12, min=1, show=False, type='value'),
    ZAxis3DParams=pe.ZAxis3DParams(max=65, min=0, show=False, type='value'))
pe.Export(chart, "card-surface3d-python")