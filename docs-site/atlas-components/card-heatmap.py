import json
import plotengine as pe

with open("card-heatmap.json", encoding="utf-8") as f:
    marks = json.load(f)

labels = marks["graphic"]

chart = pe.NativeChart(
    SeriesParams=pe.SeriesParams(
        type='heatmap',
        data=marks["series1"],
        ItemStyleParams=pe.ItemStyleParams(borderColor='#061328', borderWidth=1)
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
            font=labels["font"],
            verticalAlign='top'
        ),
        z=100
    ),
    GridParams=pe.GridParams(containLabel=False, height=179, left=24, right=24, top=98),
    LegendParams=pe.LegendParams(show=False),
    TitleParams=pe.TitleParams(
        text='Warmer months stand out',
        itemGap=8,
        left=17,
        subtext='NASA   /   Jan–Dec down each column',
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
            color=['#172550', '#4554bb', '#bc4587', '#ff6541', '#ffe482']
        ),
        max=1.5,
        min=0,
        show=False
    ),
    XAxisParams=pe.XAxisParams(
        type='category',
        data=marks["xAxis1"],
        max=None,
        min=None,
        show=False
    ),
    YAxisParams=pe.YAxisParams(type='category', data=marks["yAxis1"], show=False)
)
pe.Export(chart, "card-heatmap-python")