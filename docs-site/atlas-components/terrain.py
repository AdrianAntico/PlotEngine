import json
import plotengine as pe

with open("terrain.json", encoding="utf-8") as f:
    marks = json.load(f)

chart = pe.NativeChart(
    SeriesParams=pe.SeriesParams(ComponentsParams=pe.ComponentsParams(pe.SeriesParams(
        data=marks["series1"],
        shading='color',
        type='surface',
        WireframeParams=pe.WireframeParams(LineStyleParams=pe.LineStyleParams(color='#071a3e', width=1), show=True)))),
    width=1040,
    height=526,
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
    Grid3DParams=pe.Grid3DParams(
        boxDepth=94,
        boxHeight=85,
        boxWidth=290,
        show=False,
        ViewControlParams=pe.ViewControlParams(alpha=28, beta=14, distance=225)),
    LegendParams=pe.LegendParams(show=False),
    ToolboxParams=pe.ToolboxParams(show=False),
    VisualMapParams=pe.VisualMapParams(
        dimension=2,
        InRangeParams=pe.InRangeParams(color=['#3131a1', '#416bfa', '#26c9f0', '#44f6ca', '#dcf665', '#ffaf40', '#ff547c']),
        max=6,
        min=0,
        seriesIndex=0,
        show=False),
    XAxis3DParams=pe.XAxis3DParams(max=83, min=0, show=False, type='value'),
    YAxis3DParams=pe.YAxis3DParams(max=10, min=0, show=False, type='value'),
    ZAxis3DParams=pe.ZAxis3DParams(max=6, min=0, show=False, type='value'))
pe.Export(chart, "terrain-python")