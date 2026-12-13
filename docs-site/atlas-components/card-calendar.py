import json
import plotengine as pe

with open("card-calendar.json", encoding="utf-8") as f:
    marks = json.load(f)

def layers(make, rows):
    def build(**x):
        if "style" in x:
            x["StyleParams"] = pe.StyleParams(**x.pop("style"))
        return make(**x)
    return pe.ComponentsParams(*(build(**row) for row in rows))

chart = pe.NativeChart(
    SeriesParams=pe.ComponentsParams(pe.SeriesParams(coordinateSystem='calendar', data=marks["series1"], type='heatmap')),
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
    GraphicParams=layers(pe.GraphicParams, marks["graphic"]),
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