import json
import plotengine as pe

with open("card-bars.json", encoding="utf-8") as f:
    marks = json.load(f)

def layers(make, rows):
    def build(**x):
        if "style" in x:
            x["StyleParams"] = pe.StyleParams(**x.pop("style"))
        return make(**x)
    return pe.ComponentsParams(*(build(**row) for row in rows))

chart = pe.NativeChart(
    SeriesParams=pe.ComponentsParams(pe.SeriesParams(barWidth='74%', data=marks["series1"], name='Late (%)', type='bar')),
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
        subtext='New York   /   2013   /   ≥15 minutes late',
        SubtextStyleParams=pe.SubtextStyleParams(color='#b5cbe8', fontSize=16, fontWeight='bold'),
        text='July’s 7 pm delay rate hit 52%',
        TextStyleParams=pe.TextStyleParams(color='#f2f8ff', fontSize=24, fontWeight='bold', textShadowBlur=0),
        top=11),
    ToolboxParams=pe.ToolboxParams(show=False),
    TooltipParams=pe.TooltipParams(confine=True, trigger='axis'),
    XAxisParams=pe.XAxisParams(data=marks["xAxis1"], max=None, min=None, show=False, type='category'),
    YAxisParams=pe.YAxisParams(max=55, min=0, show=False, type='value'))
pe.Export(chart, "card-bars-python")