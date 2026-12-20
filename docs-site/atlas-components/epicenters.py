import json
import plotengine as pe

with open("epicenters.json", encoding="utf-8") as f:
    marks = json.load(f)

series = marks["series"]

chart = pe.NativeChart(
    SeriesParams=pe.SeriesParams(
        type='scatter',
        data=pe.perTarget(values=series["data"]),
        ItemStyleParams=pe.ItemStyleParams(
            color=pe.perTarget(values=series["color"]),
            opacity=0.84,
            shadowBlur=8,
            shadowColor=series["shadowColor"]
        )
    ),
    width='100%',
    height=470,
    theme='nocturne',
    animation=False,
    backgroundColor='#071127',
    GridParams=pe.GridParams(bottom=15, left=25, right=25, top=77),
    LegendParams=pe.LegendParams(show=False),
    TitleParams=pe.TitleParams(
        text='The Pacific Ring of Fire',
        itemGap=3,
        left=16,
        subtext='2,031 earthquakes worldwide  /  Magnitude 5 and above  /  Nov 2025 – Oct 2026',
        SubtextStyleParams=pe.SubtextStyleParams(color='#b2c9ef', fontFamily='Arial', fontSize=15),
        TextStyleParams=pe.TextStyleParams(color='#f0f7ff', fontFamily='Arial', fontSize=23),
        top=12
    ),
    ToolboxParams=pe.ToolboxParams(show=False),
    XAxisParams=pe.XAxisParams(type='value', max=360, min=0, show=False),
    YAxisParams=pe.YAxisParams(type='value', max=80, min=-75, show=False)
)
pe.Export(chart, "epicenters-python")