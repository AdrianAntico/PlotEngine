import json
import plotengine as pe

with open("card-sankey.json", encoding="utf-8") as f:
    marks = json.load(f)

chart = pe.NativeChart(
    SeriesParams=pe.ComponentsParams(pe.SeriesParams(
        LinksParams=pe.ComponentsParams(*(
            pe.LinksParams(
                **row
            ) for row in marks["links1"]
        )),
        bottom=26,
        data=marks["series1"],
        LabelParams=pe.LabelParams(show=False),
        layoutIterations=0,
        left=26,
        LineStyleParams=pe.LineStyleParams(color='gradient', curveness=0.52, opacity=0.82),
        nodeGap=5,
        nodeWidth=11,
        right=137,
        top=92,
        type='sankey')),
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
        subtext='Global generation   /   Ember and OWID',
        SubtextStyleParams=pe.SubtextStyleParams(color='#b5cbe8', fontSize=16, fontWeight='bold'),
        text='Fossil fuels still led in 2025',
        TextStyleParams=pe.TextStyleParams(color='#f2f8ff', fontSize=24, fontWeight='bold', textShadowBlur=0),
        top=11),
    ToolboxParams=pe.ToolboxParams(show=False),
    TooltipParams=pe.TooltipParams(confine=True, trigger='item'))
pe.Export(chart, "card-sankey-python")