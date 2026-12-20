import json
import plotengine as pe

with open("card-points.json", encoding="utf-8") as f:
    marks = json.load(f)

labels = marks["graphic"]

chart = pe.NativeChart(
    SeriesParams=pe.SeriesParams(
        ComponentsParams=pe.ComponentsParams(
            pe.SeriesParams(
                type='scatter',
                name='Shallow',
                data=marks["series1"],
                ItemStyleParams=pe.ItemStyleParams(color='#51baff', opacity=0.72),
                symbolSize=5
            ),
            pe.SeriesParams(
                type='scatter',
                name='Intermediate',
                data=marks["series2"],
                ItemStyleParams=pe.ItemStyleParams(color='#ac87ff', opacity=0.72),
                symbolSize=6
            ),
            pe.SeriesParams(
                type='scatter',
                name='Deep',
                data=marks["series3"],
                ItemStyleParams=pe.ItemStyleParams(color='#ff5374', opacity=0.72),
                symbolSize=7
            )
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
    GridParams=pe.GridParams(containLabel=False, height=179, left=24, right=24, top=98),
    LegendParams=pe.LegendParams(show=False),
    TitleParams=pe.TitleParams(
        text='Most quakes were shallow',
        itemGap=8,
        left=17,
        subtext='USGS   /   83.5% were less than 70 km deep',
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
    XAxisParams=pe.XAxisParams(type='value', max=8, min=5, show=False),
    YAxisParams=pe.YAxisParams(type='value', inverse=True, max=670, min=0, show=False)
)
pe.Export(chart, "card-points-python")