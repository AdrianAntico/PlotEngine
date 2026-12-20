import json
import plotengine as pe

with open("card-treemap.json", encoding="utf-8") as f:
    marks = json.load(f)

chart = pe.NativeChart(
    SeriesParams=pe.SeriesParams(ComponentsParams=pe.ComponentsParams(pe.SeriesParams(
        bottom=54,
        BreadcrumbParams=pe.BreadcrumbParams(show=False),
        data=marks["series1"],
        ItemStyleParams=pe.ItemStyleParams(borderWidth=0, gapWidth=3),
        LabelParams=pe.LabelParams(show=False),
        left=23,
        nodeClick=False,
        right=23,
        roam=False,
        top=92,
        type='treemap'))),
    width=480,
    height=330,
    theme='nocturne',
    animation=False,
    backgroundColor='#071127',
    GraphicParams=pe.GraphicParams(ComponentsParams=pe.ComponentsParams(pe.GraphicParams(
        silent=True,
        StyleParams=pe.StyleParams(
            align='left',
            fill='#ac87ff',
            font='bold 16px Arial',
            text='East Asia & Pacific',
            verticalAlign='top'),
        type='text',
        x=24,
        y=292,
        z=100), pe.GraphicParams(
        silent=True,
        StyleParams=pe.StyleParams(align='right', fill='#4e5eda', font='bold 16px Arial', text='South Asia', verticalAlign='top'),
        type='text',
        x=450,
        y=292,
        z=100))),
    LegendParams=pe.LegendParams(show=False),
    TitleParams=pe.TitleParams(
        itemGap=8,
        left=17,
        subtext='World Bank   /   2023 population by region',
        SubtextStyleParams=pe.SubtextStyleParams(color='#b5cbe8', fontSize=16, fontWeight='bold'),
        text='4.02 billion in two regions',
        TextStyleParams=pe.TextStyleParams(color='#f2f8ff', fontSize=24, fontWeight='bold', textShadowBlur=0),
        top=11),
    ToolboxParams=pe.ToolboxParams(show=False),
    TooltipParams=pe.TooltipParams(confine=True, trigger='item'))
pe.Export(chart, "card-treemap-python")