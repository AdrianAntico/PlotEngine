import json
import plotengine as pe

with open("card-sankey.json", encoding="utf-8") as f:
    marks = json.load(f)

chart = pe.NativeChart(
    SeriesParams=pe.SeriesParams(ComponentsParams=pe.ComponentsParams(pe.SeriesParams(
        LinksParams=pe.LinksParams(ComponentsParams=pe.ComponentsParams(items=[
            pe.LinksParams(source=row["source"], target=row["target"], value=row["value"])
            for row in marks["links1"]
        ])),
        bottom=26,
        data=marks["series1"],
        LabelParams=pe.LabelParams(show=False),
        layoutIterations=0,
        left=26,
        LineStyleParams=pe.LineStyleParams(color='gradient', curveness=0.52, opacity=0.82),
        nodeGap=5,
        nodeWidth=11,
        right=137,
        top=92,
        type='sankey'))),
    width=480,
    height=330,
    theme='nocturne',
    animation=False,
    backgroundColor='#071127',
    GraphicParams=pe.GraphicParams(ComponentsParams=pe.ComponentsParams(pe.GraphicParams(
        silent=True,
        StyleParams=pe.StyleParams(
            align='left',
            fill='#ff5374',
            font='bold 16px Arial',
            text='Fossil 57.4%',
            verticalAlign='top'),
        type='text',
        x=355,
        y=143,
        z=100), pe.GraphicParams(
        silent=True,
        StyleParams=pe.StyleParams(
            align='left',
            fill='#54f4cf',
            font='bold 16px Arial',
            text='Renew. 33.8%',
            verticalAlign='top'),
        type='text',
        x=355,
        y=241,
        z=100), pe.GraphicParams(
        silent=True,
        StyleParams=pe.StyleParams(
            align='left',
            fill='#ffc75a',
            font='bold 16px Arial',
            text='Nuclear 8.8%',
            verticalAlign='top'),
        type='text',
        x=355,
        y=283,
        z=100))),
    LegendParams=pe.LegendParams(show=False),
    TitleParams=pe.TitleParams(
        itemGap=8,
        left=17,
        subtext='Global generation   /   Ember and OWID',
        SubtextStyleParams=pe.SubtextStyleParams(color='#b5cbe8', fontSize=16, fontWeight='bold'),
        text='Fossil fuels still led in 2025',
        TextStyleParams=pe.TextStyleParams(color='#f2f8ff', fontSize=24, fontWeight='bold', textShadowBlur=0),
        top=11),
    ToolboxParams=pe.ToolboxParams(show=False),
    TooltipParams=pe.TooltipParams(confine=True, trigger='item'))
pe.Export(chart, "card-sankey-python")