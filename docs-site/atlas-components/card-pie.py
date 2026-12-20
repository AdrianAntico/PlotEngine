import json
import plotengine as pe

with open("card-pie.json", encoding="utf-8") as f:
    marks = json.load(f)

chart = pe.NativeChart(
    SeriesParams=pe.SeriesParams(ComponentsParams=pe.ComponentsParams(pe.SeriesParams(
        center=[130, 190],
        data=marks["series1"],
        LabelParams=pe.LabelParams(show=False),
        padAngle=2,
        radius=[76, 101],
        type='pie'))),
    width=480,
    height=330,
    theme='nocturne',
    animation=False,
    backgroundColor='#071127',
    GraphicParams=pe.GraphicParams(ComponentsParams=pe.ComponentsParams(pe.GraphicParams(
        silent=True,
        StyleParams=pe.StyleParams(
            align='left',
            fill='#54f4cf',
            font='bold 17px Arial',
            text='Transit   4,796',
            verticalAlign='top'),
        type='text',
        x=250,
        y=122,
        z=100), pe.GraphicParams(
        silent=True,
        StyleParams=pe.StyleParams(
            align='left',
            fill='#51baff',
            font='bold 17px Arial',
            text='Radial velocity   1,168',
            verticalAlign='top'),
        type='text',
        x=250,
        y=172,
        z=100), pe.GraphicParams(
        silent=True,
        StyleParams=pe.StyleParams(align='left', fill='#ac87ff', font='bold 17px Arial', text='Other   99', verticalAlign='top'),
        type='text',
        x=250,
        y=222,
        z=100), pe.GraphicParams(
        silent=True,
        StyleParams=pe.StyleParams(align='center', fill='#f2f8ff', font='bold 30px Arial', text='79%', verticalAlign='top'),
        type='text',
        x=130,
        y=174,
        z=100))),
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