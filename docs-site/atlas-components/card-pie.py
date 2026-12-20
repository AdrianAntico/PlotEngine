import json
import plotengine as pe

with open("card-pie.json", encoding="utf-8") as f:
    marks = json.load(f)

labels = marks["graphic"]

chart = pe.NativeChart(
    SeriesParams=pe.SeriesParams(
        type='pie',
        center=[130, 190],
        data=marks["series1"],
        LabelParams=pe.LabelParams(show=False),
        padAngle=2,
        radius=[76, 101]
    ),
    width=480,
    height=330,
    theme='nocturne',
    animation=False,
    backgroundColor='#071127',
    GraphicParams=pe.GraphicParams(
        type='text',
        x=labels["x"],
        y=labels["y"],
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
    LegendParams=pe.LegendParams(show=False),
    TitleParams=pe.TitleParams(
        text='Transits dominate discovery',
        itemGap=8,
        left=17,
        subtext='NASA   /   6,063 exoplanets in this sample',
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
pe.Export(chart, "card-pie-python")