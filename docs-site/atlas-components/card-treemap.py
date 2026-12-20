import json
import plotengine as pe

with open("card-treemap.json", encoding="utf-8") as f:
    marks = json.load(f)

labels = marks["graphic"]

chart = pe.NativeChart(
    SeriesParams=pe.SeriesParams(
        type='treemap',
        bottom=54,
        BreadcrumbParams=pe.BreadcrumbParams(show=False),
        data=marks["series1"],
        ItemStyleParams=pe.ItemStyleParams(borderWidth=0, gapWidth=3),
        LabelParams=pe.LabelParams(show=False),
        left=23,
        nodeClick=False,
        right=23,
        roam=False,
        top=92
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
            fill=labels["fill"],
            font='bold 16px Arial',
            verticalAlign='top'
        ),
        z=100
    ),
    LegendParams=pe.LegendParams(show=False),
    TitleParams=pe.TitleParams(
        text='4.02 billion in two regions',
        itemGap=8,
        left=17,
        subtext='World Bank   /   2023 population by region',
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
pe.Export(chart, "card-treemap-python")