import json
import plotengine as pe

with open("card-bars.json", encoding="utf-8") as f:
    marks = json.load(f)

chart = pe.NativeChart(
    SeriesParams=pe.SeriesParams(ComponentsParams=pe.ComponentsParams(pe.SeriesParams(barWidth='74%', data=marks["series1"], name='Late (%)', type='bar'))),
    width=480,
    height=330,
    theme='nocturne',
    animation=False,
    backgroundColor='#071127',
    GraphicParams=pe.GraphicParams(ComponentsParams=pe.ComponentsParams(pe.GraphicParams(
        silent=True,
        StyleParams=pe.StyleParams(align='left', fill='#b5cbe8', font='bold 17px Arial', text='Jan', verticalAlign='top'),
        type='text',
        x=25,
        y=292,
        z=100), pe.GraphicParams(
        silent=True,
        StyleParams=pe.StyleParams(align='right', fill='#b5cbe8', font='bold 17px Arial', text='Dec', verticalAlign='top'),
        type='text',
        x=455,
        y=292,
        z=100), pe.GraphicParams(
        silent=True,
        StyleParams=pe.StyleParams(
            align='center',
            fill='#54f4cf',
            font='bold 16px Arial',
            text='Sep low   21.5%',
            verticalAlign='top'),
        type='text',
        x=225,
        y=293,
        z=100))),
    GridParams=pe.GridParams(containLabel=False, height=179, left=24, right=24, top=98),
    LegendParams=pe.LegendParams(show=False),
    TitleParams=pe.TitleParams(
        itemGap=8,
        left=17,
        subtext='New York   /   2013   /   ≥15 minutes late',
        SubtextStyleParams=pe.SubtextStyleParams(color='#b5cbe8', fontSize=16, fontWeight='bold'),
        text='July’s 7 pm delay rate hit 52%',
        TextStyleParams=pe.TextStyleParams(color='#f2f8ff', fontSize=24, fontWeight='bold', textShadowBlur=0),
        top=11),
    ToolboxParams=pe.ToolboxParams(show=False),
    TooltipParams=pe.TooltipParams(confine=True, trigger='axis'),
    XAxisParams=pe.XAxisParams(data=marks["xAxis1"], max=None, min=None, show=False, type='category'),
    YAxisParams=pe.YAxisParams(max=55, min=0, show=False, type='value'))
pe.Export(chart, "card-bars-python")