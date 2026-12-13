import json
import plotengine as pe

with open("corridors-NYC-1000.json", encoding="utf-8") as f:
    marks = json.load(f)

def layers(make, rows):
    def build(**x):
        if "itemStyle" in x:
            x["ItemStyleParams"] = pe.ItemStyleParams(**x.pop("itemStyle"))
        if "lineStyle" in x:
            x["LineStyleParams"] = pe.LineStyleParams(**x.pop("lineStyle"))
        if "style" in x:
            x["StyleParams"] = pe.StyleParams(**x.pop("style"))
        return make(**x)
    return pe.ComponentsParams(*(build(**row) for row in rows))

chart = pe.NativeChart(
    SeriesParams=layers(pe.SeriesParams, marks["series"]),
    width=1040,
    height=608,
    theme='nocturne',
    animation=False,
    backgroundColor='#071127',
    GraphicParams=layers(pe.GraphicParams, marks["graphic"]),
    GridParams=pe.GridParams(containLabel=False, height=608, left=0, top=0, width=1040),
    LegendParams=pe.LegendParams(show=False),
    ToolboxParams=pe.ToolboxParams(show=False),
    XAxisParams=pe.XAxisParams(max=1040, min=0, show=False, type='value'),
    YAxisParams=pe.YAxisParams(inverse=True, max=608, min=0, show=False, type='value'))
pe.Export(chart, "corridors-NYC-1000-python")