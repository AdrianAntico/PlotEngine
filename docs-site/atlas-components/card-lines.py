import json
import plotengine as pe

with open("card-lines.json", encoding="utf-8") as f:
    marks = json.load(f)

labels = marks["graphic"]

series = marks["series"]

chart = pe.NativeChart(
    SeriesParams=pe.SeriesParams(
        type='line',
        name=series["name"],
        AreaStyleParams=pe.AreaStyleParams(
            color=pe.perTarget(values=series["color"]),
            opacity=0.11
        ),
        data=pe.perTarget(values=series["data"]),
        LineStyleParams=pe.LineStyleParams(
            color=pe.perTarget(values=series["lineStyleColor"]),
            shadowBlur=6,
            shadowColor=series["shadowColor"],
            width=4
        ),
        showSymbol=False,
        smooth=0.25
    ),
    width=480,
    height=330,
    theme='nocturne',
    animation=False,
    backgroundColor='#071127',
    GraphicParams=pe.GraphicParams(
        type='text',
        x=labels["x"],
        y=291,
        silent=True,
        StyleParams=pe.StyleParams(
            text=labels["text"],
            align=labels["align"],
            fill=labels["fill"],
            font='bold 18px Arial',
            verticalAlign='top'
        ),
        z=100
    ),
    GridParams=pe.GridParams(containLabel=False, height=179, left=24, right=24, top=98),
    LegendParams=pe.LegendParams(show=False),
    TitleParams=pe.TitleParams(
        text='Solar nearly caught nuclear',
        itemGap=8,
        left=17,
        subtext='Global electricity in TWh   /   2000–25',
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
    TooltipParams=pe.TooltipParams(confine=True, trigger='axis'),
    XAxisParams=pe.XAxisParams(
        type='category',
        data=marks["xAxis1"],
        max=None,
        min=None,
        show=False
    ),
    YAxisParams=pe.YAxisParams(type='value', max=3100, min=0, show=False)
)
pe.Export(chart, "card-lines-python")