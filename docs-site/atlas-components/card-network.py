import json
import plotengine as pe

with open("card-network.json", encoding="utf-8") as f:
    marks = json.load(f)

links1 = marks["links1"]

chart = pe.NativeChart(
    SeriesParams=pe.SeriesParams(
        type='graph',
        LinksParams=pe.LinksParams(
            LineStyleParams=pe.LineStyleParams(
                color=pe.perTarget(values=links1["color"]),
                curveness=0.12,
                opacity=0.85,
                width=pe.perTarget(values=links1["width"])
            ),
            source=pe.perTarget(values=links1["source"]),
            target=pe.perTarget(values=links1["target"]),
            value=pe.perTarget(values=links1["value"])
        ),
        bottom=52,
        data=marks["series1"],
        layout='none',
        left=83,
        right=81,
        top=95
    ),
    width=480,
    height=330,
    theme='nocturne',
    animation=False,
    backgroundColor='#071127',
    GraphicParams=pe.GraphicParams(
        type='text',
        x=pe.perTarget(values=[22]),
        y=296,
        silent=True,
        StyleParams=pe.StyleParams(
            text='2013   /   6–10 am and 5–9 pm windows',
            align='left',
            fill='#bed1e8',
            font='bold 16px Arial',
            verticalAlign='top'
        ),
        z=100
    ),
    LegendParams=pe.LegendParams(show=False),
    TitleParams=pe.TitleParams(
        text='Who served the West Coast?',
        itemGap=8,
        left=17,
        subtext='Thicker links mean more NYC departures',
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
    TooltipParams=pe.TooltipParams(confine=True, trigger='item')
)
pe.Export(chart, "card-network-python")