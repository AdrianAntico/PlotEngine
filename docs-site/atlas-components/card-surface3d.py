import json
import plotengine as pe

with open("card-surface3d.json", encoding="utf-8") as f:
    marks = json.load(f)

def layers(make, rows):
    def build(**x):
        if "style" in x:
            x["StyleParams"] = pe.StyleParams(**x.pop("style"))
        return make(**x)
    return pe.ComponentsParams(*(build(**row) for row in rows))

chart = pe.NativeChart(
    SeriesParams=pe.ComponentsParams(pe.SeriesParams(
        data=marks["series1"],
        shading='color',
        type='surface',
        WireframeParams=pe.WireframeParams(LineStyleParams=pe.LineStyleParams(color='#071127', width=1.5), show=True))),
    width=480,
    height=330,
    theme='nocturne',
    animation=False,
    backgroundColor='#071127',
    GraphicParams=layers(pe.GraphicParams, marks["graphic"]),
    Grid3DParams=pe.Grid3DParams(
        boxDepth=100,
        boxHeight=72,
        boxWidth=175,
        show=False,
        top=5,
        ViewControlParams=pe.ViewControlParams(alpha=26, beta=-24, distance=234)),
    LegendParams=pe.LegendParams(show=False),
    TitleParams=pe.TitleParams(
        itemGap=8,
        left=17,
        subtext='NYC 2013   /   Share leaving ≥15 min late',
        SubtextStyleParams=pe.SubtextStyleParams(color='#b5cbe8', fontSize=16, fontWeight='bold'),
        text='The evening delay ridge',
        TextStyleParams=pe.TextStyleParams(color='#f2f8ff', fontSize=24, fontWeight='bold', textShadowBlur=0),
        top=11),
    ToolboxParams=pe.ToolboxParams(show=False),
    TooltipParams=pe.TooltipParams(confine=True, trigger='item'),
    VisualMapParams=pe.VisualMapParams(
        dimension=2,
        InRangeParams=pe.InRangeParams(color=['#4339cb', '#51baff', '#54f4cf', '#ffc75a', '#ff5374']),
        max=60,
        min=0,
        show=False),
    XAxis3DParams=pe.XAxis3DParams(max=21, min=6, show=False, type='value'),
    YAxis3DParams=pe.YAxis3DParams(max=12, min=1, show=False, type='value'),
    ZAxis3DParams=pe.ZAxis3DParams(max=65, min=0, show=False, type='value'))
pe.Export(chart, "card-surface3d-python")