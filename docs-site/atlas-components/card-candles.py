import json
import plotengine as pe

with open("card-candles.json", encoding="utf-8") as f:
    marks = json.load(f)

chart = pe.NativeChart(
    SeriesParams=pe.SeriesParams(ComponentsParams=pe.ComponentsParams(pe.SeriesParams(
        data=marks["series1"],
        ItemStyleParams=pe.ItemStyleParams(borderColor='#54f4cf', borderColor0='#ff5374', color='#54f4cf', color0='#ff5374'),
        type='candlestick'))),
    width=480,
    height=330,
    theme='nocturne',
    animation=False,
    backgroundColor='#071127',
    GraphicParams=pe.GraphicParams(ComponentsParams=pe.ComponentsParams(pe.GraphicParams(
        silent=True,
        StyleParams=pe.StyleParams(align='left', fill='#b5cbe8', font='bold 17px Arial', text='2010', verticalAlign='top'),
        type='text',
        x=25,
        y=292,
        z=100), pe.GraphicParams(
        silent=True,
        StyleParams=pe.StyleParams(align='right', fill='#b5cbe8', font='bold 17px Arial', text='2025', verticalAlign='top'),
        type='text',
        x=455,
        y=292,
        z=100), pe.GraphicParams(
        silent=True,
        StyleParams=pe.StyleParams(
            align='center',
            fill='#54f4cf',
            font='bold 17px Arial',
            text='2022   1.79% → 3.88%',
            verticalAlign='top'),
        type='text',
        x=240,
        y=292,
        z=100))),
    GridParams=pe.GridParams(containLabel=False, height=179, left=24, right=24, top=98),
    LegendParams=pe.LegendParams(show=False),
    TitleParams=pe.TitleParams(
        itemGap=8,
        left=17,
        subtext='FRED   /   Jan to Dec and month-end range',
        SubtextStyleParams=pe.SubtextStyleParams(color='#b5cbe8', fontSize=16, fontWeight='bold'),
        text='10-year yields jumped in 2022',
        TextStyleParams=pe.TextStyleParams(color='#f2f8ff', fontSize=24, fontWeight='bold', textShadowBlur=0),
        top=11),
    ToolboxParams=pe.ToolboxParams(show=False),
    TooltipParams=pe.TooltipParams(confine=True, trigger='axis'),
    XAxisParams=pe.XAxisParams(data=marks["xAxis1"], max=None, min=None, show=False, type='category'),
    YAxisParams=pe.YAxisParams(max=5, min=0, show=False, type='value'))
pe.Export(chart, "card-candles-python")