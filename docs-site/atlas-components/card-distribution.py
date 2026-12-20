import json
import plotengine as pe

with open("card-distribution.json", encoding="utf-8") as f:
    marks = json.load(f)

chart = pe.NativeChart(
    SeriesParams=pe.SeriesParams(ComponentsParams=pe.ComponentsParams(pe.SeriesParams(
        barGap='-100%',
        barWidth='70%',
        data=marks["series1"],
        ItemStyleParams=pe.ItemStyleParams(borderRadius=[5, 5, 0, 0], color='#51baff', opacity=0.85),
        name='Jan–Mar',
        type='bar'), pe.SeriesParams(
        barGap='-100%',
        barWidth='70%',
        data=marks["series2"],
        ItemStyleParams=pe.ItemStyleParams(borderRadius=[5, 5, 0, 0], color='#ffc75a', opacity=0.85),
        name='Jul–Sep',
        type='bar'))),
    width=480,
    height=330,
    theme='nocturne',
    animation=False,
    backgroundColor='#071127',
    GraphicParams=pe.GraphicParams(ComponentsParams=pe.ComponentsParams(pe.GraphicParams(
        silent=True,
        StyleParams=pe.StyleParams(align='left', fill='#bed1e8', font='bold 16px Arial', text='−15°C', verticalAlign='top'),
        type='text',
        x=23,
        y=290,
        z=100), pe.GraphicParams(
        silent=True,
        StyleParams=pe.StyleParams(align='left', fill='#51baff', font='bold 17px Arial', text='Jan–Mar', verticalAlign='top'),
        type='text',
        x=115,
        y=290,
        z=100), pe.GraphicParams(
        silent=True,
        StyleParams=pe.StyleParams(align='left', fill='#ffc75a', font='bold 17px Arial', text='Jul–Sep', verticalAlign='top'),
        type='text',
        x=260,
        y=290,
        z=100), pe.GraphicParams(
        silent=True,
        StyleParams=pe.StyleParams(align='right', fill='#bed1e8', font='bold 16px Arial', text='45°C', verticalAlign='top'),
        type='text',
        x=456,
        y=290,
        z=100))),
    GridParams=pe.GridParams(containLabel=False, height=179, left=24, right=24, top=98),
    LegendParams=pe.LegendParams(show=False),
    TitleParams=pe.TitleParams(
        itemGap=8,
        left=17,
        subtext='2025 daily highs   /   Days per 5°C bin',
        SubtextStyleParams=pe.SubtextStyleParams(color='#b5cbe8', fontSize=16, fontWeight='bold'),
        text='How hot was Central Park?',
        TextStyleParams=pe.TextStyleParams(color='#f2f8ff', fontSize=24, fontWeight='bold', textShadowBlur=0),
        top=11),
    ToolboxParams=pe.ToolboxParams(show=False),
    TooltipParams=pe.TooltipParams(confine=True, trigger='axis'),
    XAxisParams=pe.XAxisParams(data=marks["xAxis1"], max=None, min=None, show=False, type='category'),
    YAxisParams=pe.YAxisParams(max=55, min=0, show=False, type='value'))
pe.Export(chart, "card-distribution-python")