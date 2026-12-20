import polars as pl
import json
import plotengine as pe

with open("card-surface3d.json", encoding="utf-8") as f:
    marks = json.load(f)
delays = pl.DataFrame(marks["columns"])

labels = marks["graphic"]

chart = pe.Surface3D(
    data=delays,
    x='hour',
    y='month',
    z='late_pct',
    SeriesParams=pe.SeriesParams(
        shading='color',
        WireframeParams=pe.WireframeParams(
            LineStyleParams=pe.LineStyleParams(color='#071127', width=1.5),
            show=True
        )
    ),
    width=480,
    height=330,
    theme='nocturne',
    animation=False,
    backgroundColor='#071127',
    GraphicParams=pe.GraphicParams(
        type='text',
        x=labels["x"],
        y=292,
        silent=True,
        StyleParams=pe.StyleParams(
            text=labels["text"],
            align=labels["align"],
            fill='#b5cbe8',
            font='bold 17px Arial',
            verticalAlign='top'
        ),
        z=100
    ),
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
        ViewControlParams=pe.ViewControlParams(alpha=26, beta=-24, center=[0, 0, 0], distance=234)
    ),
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
                ViewControlParams=pe.ViewControlParams(
                    alpha=26,
                    beta=-24,
                    center=[0, 0, 0],
                    distance=234
                )
            )
        ),
        QueryParams=pe.QueryParams(maxWidth=480)
    ),
    TitleParams=pe.TitleParams(
        text='The evening delay ridge',
        itemGap=8,
        left=17,
        subtext='NYC 2013   /   Share leaving ≥15 min late',
        SubtextStyleParams=pe.SubtextStyleParams(color='#b5cbe8', fontSize=16, fontWeight='bold'),
        TextStyleParams=pe.TextStyleParams(
            color='#f2f8ff',
            fontSize=24,
            fontWeight='bold',
            textShadowBlur=0
        ),
        top=11
    ),
    ToolboxParams=pe.ToolboxParams(show=False),
    TooltipParams=pe.TooltipParams(confine=True, trigger='item'),
    VisualMapParams=pe.VisualMapParams(
        InRangeParams=pe.InRangeParams(
            color=['#4339cb', '#51baff', '#54f4cf', '#ffc75a', '#ff5374']
        ),
        show=False
    ),
    XAxis3DParams=pe.XAxis3DParams(type='value', max=21, min=6, show=False),
    YAxis3DParams=pe.YAxis3DParams(type='value', max=12, min=1, show=False),
    ZAxis3DParams=pe.ZAxis3DParams(type='value', max=65, min=0, show=False)
)
pe.Export(chart, "card-surface3d-python")