import json
import plotengine as pe

with open("flight.json", encoding="utf-8") as f:
    marks = json.load(f)

labels = marks["graphic"]

chart = pe.NativeChart(
    SeriesParams=pe.SeriesParams(
        ComponentsParams=pe.ComponentsParams(
            pe.SeriesParams(
                type='scatter',
                data=marks["series1"],
                symbol='rect',
                symbolSize=[12, 18]
            ),
            pe.SeriesParams(
                type='scatter',
                data=marks["series2"],
                symbol='rect',
                symbolSize=[12, 18]
            ),
            pe.SeriesParams(
                type='scatter',
                data=marks["series3"],
                symbol='rect',
                symbolSize=[12, 18]
            ),
            pe.SeriesParams(
                type='scatter',
                data=marks["series4"],
                symbol='rect',
                symbolSize=[12, 18]
            )
        )
    ),
    width=1040,
    height=512,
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
    GridParams=pe.GridParams(containLabel=False, height=512, left=0, top=0, width=1040),
    LegendParams=pe.LegendParams(show=False),
    ToolboxParams=pe.ToolboxParams(show=False),
    XAxisParams=pe.XAxisParams(type='value', max=1040, min=0, show=False),
    YAxisParams=pe.YAxisParams(type='value', inverse=True, max=512, min=0, show=False)
)
pe.Export(chart, "flight-python")