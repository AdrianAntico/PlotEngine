import json
import plotengine as pe

with open("card-calendar.json", encoding="utf-8") as f:
    marks = json.load(f)

chart = pe.NativeChart(
    SeriesParams=pe.SeriesParams(ComponentsParams=pe.ComponentsParams(pe.SeriesParams(coordinateSystem='calendar', data=marks["series1"], type='heatmap'))),
    width=480,
    height=330,
    theme='nocturne',
    animation=False,
    backgroundColor='#071127',
    CalendarParams=pe.CalendarParams(
        bottom=74,
        DayLabelParams=pe.DayLabelParams(show=False),
        ItemStyleParams=pe.ItemStyleParams(borderColor='#071127', borderWidth=1),
        left=24,
        MonthLabelParams=pe.MonthLabelParams(show=False),
        range='2025',
        right=24,
        SplitLineParams=pe.SplitLineParams(show=False),
        top=110,
        YearLabelParams=pe.YearLabelParams(show=False)),
    GraphicParams=pe.GraphicParams(ComponentsParams=pe.ComponentsParams(pe.GraphicParams(
        silent=True,
        StyleParams=pe.StyleParams(
            align='left',
            fill='#b5cbe8',
            font='bold 17px Arial',
            text='Jan   ·   NOAA',
            verticalAlign='top'),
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
            fill='#ffc75a',
            font='bold 16px Arial',
            text='−5°C → 37°C',
            verticalAlign='top'),
        type='text',
        x=240,
        y=292,
        z=100))),
    LegendParams=pe.LegendParams(show=False),
    TitleParams=pe.TitleParams(
        itemGap=8,
        left=17,
        subtext='Central Park   /   Daily highs in 2025',
        SubtextStyleParams=pe.SubtextStyleParams(color='#b5cbe8', fontSize=16, fontWeight='bold'),
        text='June 24 hit 37.2°C',
        TextStyleParams=pe.TextStyleParams(color='#f2f8ff', fontSize=24, fontWeight='bold', textShadowBlur=0),
        top=11),
    ToolboxParams=pe.ToolboxParams(show=False),
    TooltipParams=pe.TooltipParams(confine=True, trigger='item'),
    VisualMapParams=pe.VisualMapParams(
        InRangeParams=pe.InRangeParams(color=['#546dff', '#51baff', '#54f4cf', '#ffc75a', '#ff5374']),
        max=37.2,
        min=-5,
        show=False))
pe.Export(chart, "card-calendar-python")