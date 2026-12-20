import json
import plotengine as pe

with open("longevity.json", encoding="utf-8") as f:
    marks = json.load(f)

chart = pe.NativeChart(
    SeriesParams=pe.SeriesParams(ComponentsParams=pe.ComponentsParams(items=[
        pe.SeriesParams(
            data=row["data"],
            LineStyleParams=pe.LineStyleParams(
                color=row["lineStyle"]["color"],
                opacity=1,
                shadowBlur=0,
                shadowColor=row["lineStyle"]["shadowColor"],
                width=row["lineStyle"]["width"]),
            showSymbol=False,
            type='line') if row["type"] == "line" else
        pe.SeriesParams(
            data=row["data"],
            ItemStyleParams=pe.ItemStyleParams(
                color=row["itemStyle"]["color"],
                opacity=0.87,
                shadowBlur=4,
                shadowColor=row["itemStyle"]["shadowColor"]),
            symbolSize=8,
            type='scatter')
        for row in marks["series"]
    ])),
    width=1040,
    height=549,
    theme='nocturne',
    animation=False,
    backgroundColor='#071127',
    GraphicParams=pe.GraphicParams(ComponentsParams=pe.ComponentsParams(items=[
        pe.GraphicParams(
            silent=True,
            StyleParams=pe.StyleParams(
                align=row["style"]["align"],
                fill=row["style"]["fill"],
                font=row["style"]["font"],
                text=row["style"]["text"],
                verticalAlign='top'),
            type='text',
            x=row["x"],
            y=row["y"],
            z=100)
        for row in marks["graphic"]
    ])),
    GridParams=pe.GridParams(containLabel=False, height=549, left=0, top=0, width=1040),
    LegendParams=pe.LegendParams(show=False),
    ToolboxParams=pe.ToolboxParams(show=False),
    XAxisParams=pe.XAxisParams(max=1040, min=0, show=False, type='value'),
    YAxisParams=pe.YAxisParams(inverse=True, max=549, min=0, show=False, type='value'))
pe.Export(chart, "longevity-python")