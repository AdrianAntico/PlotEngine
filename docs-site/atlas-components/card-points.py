import json
import plotengine as pe

with open("card-points.json", encoding="utf-8") as f:
    marks = json.load(f)

chart = pe.NativeChart(
    SeriesParams=pe.ComponentsParams(pe.SeriesParams(
        data=marks["series1"],
        ItemStyleParams=pe.ItemStyleParams(color='#51baff', opacity=0.72),
        name='Shallow',
        symbolSize=5,
        type='scatter'), pe.SeriesParams(
        data=marks["series2"],
        ItemStyleParams=pe.ItemStyleParams(color='#ac87ff', opacity=0.72),
        name='Intermediate',
        symbolSize=6,
        type='scatter'), pe.SeriesParams(
        data=marks["series3"],
        ItemStyleParams=pe.ItemStyleParams(color='#ff5374', opacity=0.72),
        name='Deep',
        symbolSize=7,
        type='scatter')),
    width=480,
    height=330,
    theme='nocturne',
    animation=False,
    backgroundColor='#071127',
    GraphicParams=pe.ComponentsParams(*(
        pe.GraphicParams(
            **{key: value for key, value in row.items() if key not in ('style',)},
            **({"StyleParams": pe.StyleParams(**row["style"])} if "style" in row else {}),
        ) for row in marks["graphic"]
    )),
    GridParams=pe.GridParams(containLabel=False, height=179, left=24, right=24, top=98),
    LegendParams=pe.LegendParams(show=False),
    TitleParams=pe.TitleParams(
        itemGap=8,
        left=17,
        subtext='USGS   /   83.5% were less than 70 km deep',
        SubtextStyleParams=pe.SubtextStyleParams(color='#b5cbe8', fontSize=16, fontWeight='bold'),
        text='Most quakes were shallow',
        TextStyleParams=pe.TextStyleParams(color='#f2f8ff', fontSize=24, fontWeight='bold', textShadowBlur=0),
        top=11),
    ToolboxParams=pe.ToolboxParams(show=False),
    TooltipParams=pe.TooltipParams(confine=True, trigger='item'),
    XAxisParams=pe.XAxisParams(max=8, min=5, show=False, type='value'),
    YAxisParams=pe.YAxisParams(inverse=True, max=670, min=0, show=False, type='value'))
pe.Export(chart, "card-points-python")