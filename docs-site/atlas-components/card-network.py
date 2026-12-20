import json
import plotengine as pe

with open("card-network.json", encoding="utf-8") as f:
    marks = json.load(f)

chart = pe.NativeChart(
    SeriesParams=pe.SeriesParams(ComponentsParams=pe.ComponentsParams(pe.SeriesParams(
        LinksParams=pe.LinksParams(ComponentsParams=pe.ComponentsParams(items=[
            pe.LinksParams(
                LineStyleParams=pe.LineStyleParams(
                    color=row["lineStyle"]["color"],
                    curveness=0.12,
                    opacity=0.85,
                    width=row["lineStyle"]["width"]),
                source=row["source"],
                target=row["target"],
                value=row["value"])
            for row in marks["links1"]
        ])),
        bottom=52,
        data=marks["series1"],
        layout='none',
        left=83,
        right=81,
        top=95,
        type='graph'))),
    width=480,
    height=330,
    theme='nocturne',
    animation=False,
    backgroundColor='#071127',
    GraphicParams=pe.GraphicParams(ComponentsParams=pe.ComponentsParams(pe.GraphicParams(
        silent=True,
        StyleParams=pe.StyleParams(
            align='left',
            fill='#bed1e8',
            font='bold 16px Arial',
            text='2013   /   6–10 am and 5–9 pm windows',
            verticalAlign='top'),
        type='text',
        x=22,
        y=296,
        z=100))),
    LegendParams=pe.LegendParams(show=False),
    TitleParams=pe.TitleParams(
        itemGap=8,
        left=17,
        subtext='Thicker links mean more NYC departures',
        SubtextStyleParams=pe.SubtextStyleParams(color='#b5cbe8', fontSize=16, fontWeight='bold'),
        text='Who served the West Coast?',
        TextStyleParams=pe.TextStyleParams(color='#f2f8ff', fontSize=24, fontWeight='bold', textShadowBlur=0),
        top=11),
    ToolboxParams=pe.ToolboxParams(show=False),
    TooltipParams=pe.TooltipParams(confine=True, trigger='item'))
pe.Export(chart, "card-network-python")