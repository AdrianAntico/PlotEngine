import json
import plotengine as pe

with open("card-distribution.json", encoding="utf-8") as f:
    marks = json.load(f)

labels = marks["graphic"]

series = marks["series"]

chart = pe.NativeChart(
    SeriesParams=pe.SeriesParams(
        type='bar',
        name=series["name"],
        barGap='-100%',
        barWidth='70%',
        data=pe.perTarget(values=series["data"]),
        ItemStyleParams=pe.ItemStyleParams(
            borderRadius=[5, 5, 0, 0],
            color=pe.perTarget(values=series["color"]),
            opacity=0.85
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
        y=290,
        silent=True,
        StyleParams=pe.StyleParams(
            text=labels["text"],
            align=labels["align"],
            fill=labels["fill"],
            font=labels["font"],
            verticalAlign='top'
        ),
        z=100
    ),
    GridParams=pe.GridParams(containLabel=False, height=179, left=24, right=24, top=98),
    LegendParams=pe.LegendParams(show=False),
    TitleParams=pe.TitleParams(
        text='How hot was Central Park?',
        itemGap=8,
        left=17,
        subtext='2025 daily highs   /   Days per 5°C bin',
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
    YAxisParams=pe.YAxisParams(type='value', max=55, min=0, show=False)
)
pe.Export(chart, "card-distribution-python")