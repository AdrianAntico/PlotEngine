import json
import plotengine as pe

with open("card-pie.json", encoding="utf-8") as f:
    marks = json.load(f)

chart = pe.NativeChart(
    SeriesParams=pe.ComponentsParams(pe.SeriesParams(
        center=[130, 190],
        data=marks["series1"],
        LabelParams=pe.LabelParams(show=False),
        padAngle=2,
        radius=[76, 101],
        type='pie')),
    width=480,
    height=330,
    theme='nocturne',
    animation=False,
    backgroundColor='#071127',
    GraphicParams=pe.ComponentsParams(*(
        pe.GraphicParams(
            **{key: value for key, value in row.items() if key not in ('style',)},
            **({"StyleParams": pe.StyleParams(**row["style"])} if "style" in row else {}),
        ) for row in marks["graphic"]
    )),
    LegendParams=pe.LegendParams(show=False),
    TitleParams=pe.TitleParams(
        itemGap=8,
        left=17,
        subtext='NASA   /   6,063 exoplanets in this sample',
        SubtextStyleParams=pe.SubtextStyleParams(color='#b5cbe8', fontSize=16, fontWeight='bold'),
        text='Transits dominate discovery',
        TextStyleParams=pe.TextStyleParams(color='#f2f8ff', fontSize=24, fontWeight='bold', textShadowBlur=0),
        top=11),
    ToolboxParams=pe.ToolboxParams(show=False),
    TooltipParams=pe.TooltipParams(confine=True, trigger='item'))
pe.Export(chart, "card-pie-python")