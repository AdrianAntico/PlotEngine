import json
import plotengine as pe

with open("card-candles.json", encoding="utf-8") as f:
    marks = json.load(f)

labels = marks["graphic"]

chart = pe.NativeChart(
    SeriesParams=pe.SeriesParams(
        type='candlestick',
        data=marks["series1"],
        ItemStyleParams=pe.ItemStyleParams(
            borderColor='#54f4cf',
            borderColor0='#ff5374',
            color='#54f4cf',
            color0='#ff5374'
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
            fill=labels["fill"],
            font='bold 17px Arial',
            verticalAlign='top'
        ),
        z=100
    ),
    GridParams=pe.GridParams(containLabel=False, height=179, left=24, right=24, top=98),
    LegendParams=pe.LegendParams(show=False),
    TitleParams=pe.TitleParams(
        text='10-year yields jumped in 2022',
        itemGap=8,
        left=17,
        subtext='FRED   /   Jan to Dec and month-end range',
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
    YAxisParams=pe.YAxisParams(type='value', max=5, min=0, show=False)
)
pe.Export(chart, "card-candles-python")