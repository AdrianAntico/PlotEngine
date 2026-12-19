import json
import plotengine as pe

with open("worlds.json", encoding="utf-8") as f:
    marks = json.load(f)

chart = pe.NativeChart(
    SeriesParams=pe.ComponentsParams(*(
        pe.SeriesParams(
            **{key: value for key, value in row.items() if key not in ('itemStyle', 'lineStyle')},
            **({"ItemStyleParams": pe.ItemStyleParams(**row["itemStyle"])} if "itemStyle" in row else {}),
            **({"LineStyleParams": pe.LineStyleParams(**row["lineStyle"])} if "lineStyle" in row else {}),
        ) for row in marks["series"]
    )),
    width=510,
    height=445,
    theme='nocturne',
    animation=False,
    backgroundColor='#071127',
    GraphicParams=pe.ComponentsParams(*(
        pe.GraphicParams(
            **{key: value for key, value in row.items() if key not in ('style',)},
            **({"StyleParams": pe.StyleParams(**row["style"])} if "style" in row else {}),
        ) for row in marks["graphic"]
    )),
    GridParams=pe.GridParams(containLabel=False, height=445, left=0, top=0, width=510),
    LegendParams=pe.LegendParams(show=False),
    ToolboxParams=pe.ToolboxParams(show=False),
    XAxisParams=pe.XAxisParams(max=510, min=0, show=False, type='value'),
    YAxisParams=pe.YAxisParams(inverse=True, max=445, min=0, show=False, type='value'))
pe.Export(chart, "worlds-python")