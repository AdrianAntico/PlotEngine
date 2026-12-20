import json
import plotengine as pe

with open("card-heatmap.json", encoding="utf-8") as f:
    marks = json.load(f)

chart = pe.NativeChart(
    SeriesParams=pe.SeriesParams(ComponentsParams=pe.ComponentsParams(pe.SeriesParams(
        data=marks["series1"],
        ItemStyleParams=pe.ItemStyleParams(borderColor='#061328', borderWidth=1),
        type='heatmap'))),
    width=480,
    height=330,
    theme='nocturne',
    animation=False,
    backgroundColor='#071127',
    GraphicParams=pe.GraphicParams(ComponentsParams=pe.ComponentsParams(pe.GraphicParams(
        silent=True,
        StyleParams=pe.StyleParams(align='left', fill='#b5cbe8', font='bold 17px Arial', text='2000', verticalAlign='top'),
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
            fill='#ffc75a',
            font='bold 16px Arial',
            text='0 to +1.5°C · 1951–80 base',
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
        subtext='NASA   /   Jan–Dec down each column',
        SubtextStyleParams=pe.SubtextStyleParams(color='#b5cbe8', fontSize=16, fontWeight='bold'),
        text='Warmer months stand out',
        TextStyleParams=pe.TextStyleParams(color='#f2f8ff', fontSize=24, fontWeight='bold', textShadowBlur=0),
        top=11),
    ToolboxParams=pe.ToolboxParams(show=False),
    TooltipParams=pe.TooltipParams(confine=True, trigger='item'),
    VisualMapParams=pe.VisualMapParams(
        InRangeParams=pe.InRangeParams(color=['#172550', '#4554bb', '#bc4587', '#ff6541', '#ffe482']),
        max=1.5,
        min=0,
        show=False),
    XAxisParams=pe.XAxisParams(data=marks["xAxis1"], max=None, min=None, show=False, type='category'),
    YAxisParams=pe.YAxisParams(data=marks["yAxis1"], show=False, type='category'))
pe.Export(chart, "card-heatmap-python")