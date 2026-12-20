import json
import plotengine as pe

with open("climate.json", encoding="utf-8") as f:
    marks = json.load(f)

labels = marks["graphic"]

series = [
    pe.SeriesParams(
        type='line',
        data=row["data"],
        LineStyleParams=pe.LineStyleParams(
            color=row["lineStyle"]["color"],
            opacity=row["lineStyle"]["opacity"],
            shadowBlur=row["lineStyle"]["shadowBlur"],
            shadowColor=row["lineStyle"]["shadowColor"],
            width=row["lineStyle"]["width"]
        ),
        showSymbol=False
    ) if row["type"] == "line" else
    pe.SeriesParams(
        type='scatter',
        data=row["data"],
        symbol='rect',
        symbolSize=row["symbolSize"]
    )
    for row in marks["series"]
]

chart = pe.NativeChart(
    SeriesParams=pe.SeriesParams(ComponentsParams=pe.ComponentsParams(items=series)),
    width=1040,
    height=520,
    theme='nocturne',
    animation=False,
    backgroundColor='#071127',
    GraphicParams=pe.GraphicParams(
        type='text',
        x=labels["x"],
        y=labels["y"],
        silent=True,
        StyleParams=pe.StyleParams(
            text=labels["text"],
            align=labels["align"],
            fill=labels["fill"],
            font=labels["font"],
            verticalAlign='top'
        ),
        z=100
    ),
    GridParams=pe.GridParams(containLabel=False, height=520, left=0, top=0, width=1040),
    LegendParams=pe.LegendParams(show=False),
    ToolboxParams=pe.ToolboxParams(show=False),
    XAxisParams=pe.XAxisParams(type='value', max=1040, min=0, show=False),
    YAxisParams=pe.YAxisParams(type='value', inverse=True, max=520, min=0, show=False)
)
pe.Export(chart, "climate-python")