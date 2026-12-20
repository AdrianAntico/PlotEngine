import json
import plotengine as pe

with open("card-sankey.json", encoding="utf-8") as f:
    marks = json.load(f)

labels = marks["graphic"]

links1 = marks["links1"]

chart = pe.NativeChart(
    SeriesParams=pe.SeriesParams(
        type='sankey',
        LinksParams=pe.LinksParams(
            source=pe.perTarget(values=links1["source"]),
            target=pe.perTarget(values=links1["target"]),
            value=pe.perTarget(values=links1["value"])
        ),
        bottom=26,
        data=marks["series1"],
        LabelParams=pe.LabelParams(show=False),
        layoutIterations=0,
        left=26,
        LineStyleParams=pe.LineStyleParams(color='gradient', curveness=0.52, opacity=0.82),
        nodeGap=5,
        nodeWidth=11,
        right=137,
        top=92
    ),
    width=480,
    height=330,
    theme='nocturne',
    animation=False,
    backgroundColor='#071127',
    GraphicParams=pe.GraphicParams(
        type='text',
        x=355,
        y=labels["y"],
        silent=True,
        StyleParams=pe.StyleParams(
            text=labels["text"],
            align='left',
            fill=labels["fill"],
            font='bold 16px Arial',
            verticalAlign='top'
        ),
        z=100
    ),
    LegendParams=pe.LegendParams(show=False),
    TitleParams=pe.TitleParams(
        text='Fossil fuels still led in 2025',
        itemGap=8,
        left=17,
        subtext='Global generation   /   Ember and OWID',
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
pe.Export(chart, "card-sankey-python")