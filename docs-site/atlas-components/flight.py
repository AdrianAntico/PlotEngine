import json
import plotengine as pe

with open("flight.json", encoding="utf-8") as f:
    marks = json.load(f)

chart = pe.NativeChart(
    SeriesParams=pe.ComponentsParams(pe.SeriesParams(data=marks["series1"], symbol='rect', symbolSize=[12, 18], type='scatter'), pe.SeriesParams(data=marks["series2"], symbol='rect', symbolSize=[12, 18], type='scatter'), pe.SeriesParams(data=marks["series3"], symbol='rect', symbolSize=[12, 18], type='scatter'), pe.SeriesParams(data=marks["series4"], symbol='rect', symbolSize=[12, 18], type='scatter')),
    width=1040,
    height=512,
    theme='nocturne',
    animation=False,
    backgroundColor='#071127',
    GraphicParams=pe.ComponentsParams(*(
        pe.GraphicParams(
            **{key: value for key, value in row.items() if key not in ('style',)},
            **({"StyleParams": pe.StyleParams(**row["style"])} if "style" in row else {}),
        ) for row in marks["graphic"]
    )),
    GridParams=pe.GridParams(containLabel=False, height=512, left=0, top=0, width=1040),
    LegendParams=pe.LegendParams(show=False),
    ToolboxParams=pe.ToolboxParams(show=False),
    XAxisParams=pe.XAxisParams(max=1040, min=0, show=False, type='value'),
    YAxisParams=pe.YAxisParams(inverse=True, max=512, min=0, show=False, type='value'))
pe.Export(chart, "flight-python")