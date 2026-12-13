import json
import plotengine as pe

with open("power.json", encoding="utf-8") as f:
    marks = json.load(f)

def layers(make, rows):
    def build(**x):
        return make(**x)
    return pe.ComponentsParams(*(build(**row) for row in rows))

chart = pe.NativeChart(
    SeriesParams=pe.ComponentsParams(pe.SeriesParams(
        LinksParams=layers(pe.LinksParams, marks["links1"]),
        bottom=38,
        data=marks["series1"],
        draggable=False,
        layoutIterations=0,
        left=96,
        LineStyleParams=pe.LineStyleParams(color='gradient', curveness=0.56, opacity=0.8),
        nodeGap=26,
        nodeWidth=12,
        right=244,
        top=114,
        type='sankey')),
    width='100%',
    height=625,
    theme='nocturne',
    animation=False,
    backgroundColor='#071127',
    LegendParams=pe.LegendParams(show=False),
    TitleParams=pe.TitleParams(
        itemGap=3,
        left=16,
        subtext='31,772 TWh generated   /   Share by source group   /   Generation by source in TWh',
        SubtextStyleParams=pe.SubtextStyleParams(color='#b2c9ef', fontFamily='Arial', fontSize=15),
        text='What powered the world in 2025?',
        TextStyleParams=pe.TextStyleParams(color='#f0f7ff', fontFamily='Arial', fontSize=23),
        top=12),
    ToolboxParams=pe.ToolboxParams(show=False))
pe.Export(chart, "power-python")