import json
import plotengine as pe

with open("card-lines.json", encoding="utf-8") as f:
    marks = json.load(f)

chart = pe.NativeChart(
    SeriesParams=pe.SeriesParams(ComponentsParams=pe.ComponentsParams(pe.SeriesParams(
        AreaStyleParams=pe.AreaStyleParams(color='#ac87ff', opacity=0.11),
        data=marks["series1"],
        LineStyleParams=pe.LineStyleParams(color='#ac87ff', shadowBlur=6, shadowColor='#ac87ff', width=4),
        name='Nuclear',
        showSymbol=False,
        smooth=0.25,
        type='line'), pe.SeriesParams(
        AreaStyleParams=pe.AreaStyleParams(color='#ffc75a', opacity=0.11),
        data=marks["series2"],
        LineStyleParams=pe.LineStyleParams(color='#ffc75a', shadowBlur=6, shadowColor='#ffc75a', width=4),
        name='Solar',
        showSymbol=False,
        smooth=0.25,
        type='line'))),
    width=480,
    height=330,
    theme='nocturne',
    animation=False,
    backgroundColor='#071127',
    GraphicParams=pe.GraphicParams(ComponentsParams=pe.ComponentsParams(pe.GraphicParams(
        silent=True,
        StyleParams=pe.StyleParams(
            align='left',
            fill='#ffc75a',
            font='bold 18px Arial',
            text='Solar   2,779',
            verticalAlign='top'),
        type='text',
        x=24,
        y=291,
        z=100), pe.GraphicParams(
        silent=True,
        StyleParams=pe.StyleParams(
            align='right',
            fill='#ac87ff',
            font='bold 18px Arial',
            text='Nuclear   2,812',
            verticalAlign='top'),
        type='text',
        x=455,
        y=291,
        z=100))),
    GridParams=pe.GridParams(containLabel=False, height=179, left=24, right=24, top=98),
    LegendParams=pe.LegendParams(show=False),
    TitleParams=pe.TitleParams(
        itemGap=8,
        left=17,
        subtext='Global electricity in TWh   /   2000–25',
        SubtextStyleParams=pe.SubtextStyleParams(color='#b5cbe8', fontSize=16, fontWeight='bold'),
        text='Solar nearly caught nuclear',
        TextStyleParams=pe.TextStyleParams(color='#f2f8ff', fontSize=24, fontWeight='bold', textShadowBlur=0),
        top=11),
    ToolboxParams=pe.ToolboxParams(show=False),
    TooltipParams=pe.TooltipParams(confine=True, trigger='axis'),
    XAxisParams=pe.XAxisParams(data=marks["xAxis1"], max=None, min=None, show=False, type='category'),
    YAxisParams=pe.YAxisParams(max=3100, min=0, show=False, type='value'))
pe.Export(chart, "card-lines-python")