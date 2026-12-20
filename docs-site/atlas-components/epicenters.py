import json
import plotengine as pe

with open("epicenters.json", encoding="utf-8") as f:
    marks = json.load(f)

chart = pe.NativeChart(
    SeriesParams=pe.SeriesParams(
        ComponentsParams=pe.ComponentsParams(
            pe.SeriesParams(
                type='scatter',
                data=marks["series1"],
                ItemStyleParams=pe.ItemStyleParams(
                    color='#64e5ff',
                    opacity=0.84,
                    shadowBlur=8,
                    shadowColor='#64e5ff'
                )
            ),
            pe.SeriesParams(
                type='scatter',
                data=marks["series2"],
                ItemStyleParams=pe.ItemStyleParams(
                    color='#a07aff',
                    opacity=0.84,
                    shadowBlur=8,
                    shadowColor='#a07aff'
                )
            ),
            pe.SeriesParams(
                type='scatter',
                data=marks["series3"],
                ItemStyleParams=pe.ItemStyleParams(
                    color='#ff5889',
                    opacity=0.84,
                    shadowBlur=8,
                    shadowColor='#ff5889'
                )
            )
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