import json
import plotengine as pe

with open("card-distribution.json", encoding="utf-8") as f:
    marks = json.load(f)

def layers(make, rows):
    def build(**x):
        if "style" in x:
            x["StyleParams"] = pe.StyleParams(**x.pop("style"))
        return make(**x)
    return pe.ComponentsParams(*(build(**row) for row in rows))

chart = pe.NativeChart(
    SeriesParams=pe.ComponentsParams(pe.SeriesParams(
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
        type='bar')),
    width=480,
    height=330,
    theme='nocturne',
    animation=False,
    backgroundColor='#071127',
    GraphicParams=layers(pe.GraphicParams, marks["graphic"]),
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