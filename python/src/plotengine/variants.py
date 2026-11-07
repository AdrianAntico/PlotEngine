"""Recognizable presentation variants sharing established family implementations."""
from . import api
__all__ = ['GroupedBars','StackedBars','StackedAreas','StepLines','SmoothLines']

def GroupedBars(data,x,y,*,group=None,DisplayParams=None,keys=None,selection_group=None,theme='nocturne',width='100%',height=460,barGap='10%',SeriesParams=None,TitleParams=None,LegendParams=None,AxisParams=None):
    """Separate supplied group series side by side. Target series and native components with matching Params."""
    return api.Bars(data=data,x=x,y=y,group=group,DisplayParams=DisplayParams,keys=keys,selection_group=selection_group,theme=theme,width=width,height=height,barGap=barGap,**{k:v for k,v in dict(SeriesParams=SeriesParams,TitleParams=TitleParams,LegendParams=LegendParams,AxisParams=AxisParams).items() if v is not None})

def StackedBars(data,x,y,*,group=None,DisplayParams=None,keys=None,selection_group=None,theme='nocturne',width='100%',height=460,stack='supplied',SeriesParams=None,TitleParams=None,LegendParams=None,AxisParams=None):
    """Stack supplied magnitudes; no normalization or denominator inference. Target series and native components with matching Params."""
    return api.Bars(data=data,x=x,y=y,group=group,DisplayParams=DisplayParams,keys=keys,selection_group=selection_group,theme=theme,width=width,height=height,stack=stack,**{k:v for k,v in dict(SeriesParams=SeriesParams,TitleParams=TitleParams,LegendParams=LegendParams,AxisParams=AxisParams).items() if v is not None})

def StackedAreas(data,x,y,*,group=None,DisplayParams=None,keys=None,selection_group=None,theme='nocturne',width='100%',height=460,stack='supplied',SeriesParams=None,TitleParams=None,LegendParams=None,AxisParams=None):
    """Stack supplied areas; no normalization or missing-value imputation. Target series and native components with matching Params."""
    return api.Areas(data=data,x=x,y=y,group=group,DisplayParams=DisplayParams,keys=keys,selection_group=selection_group,theme=theme,width=width,height=height,stack=stack,**{k:v for k,v in dict(SeriesParams=SeriesParams,TitleParams=TitleParams,LegendParams=LegendParams,AxisParams=AxisParams).items() if v is not None})

def StepLines(data,x,y,*,group=None,DisplayParams=None,keys=None,selection_group=None,theme='nocturne',width='100%',height=460,step='end',SeriesParams=None,TitleParams=None,LegendParams=None,AxisParams=None):
    """Native piecewise-constant drawing; observations remain supplied. Target series and native components with matching Params."""
    return api.Lines(data=data,x=x,y=y,group=group,DisplayParams=DisplayParams,keys=keys,selection_group=selection_group,theme=theme,width=width,height=height,step=step,**{k:v for k,v in dict(SeriesParams=SeriesParams,TitleParams=TitleParams,LegendParams=LegendParams,AxisParams=AxisParams).items() if v is not None})

def SmoothLines(data,x,y,*,group=None,DisplayParams=None,keys=None,selection_group=None,theme='nocturne',width='100%',height=460,smooth=True,SeriesParams=None,TitleParams=None,LegendParams=None,AxisParams=None):
    """Native graphical curve interpolation; no resampling or statistical fitting. Target series and native components with matching Params."""
    return api.Lines(data=data,x=x,y=y,group=group,DisplayParams=DisplayParams,keys=keys,selection_group=selection_group,theme=theme,width=width,height=height,smooth=smooth,**{k:v for k,v in dict(SeriesParams=SeriesParams,TitleParams=TitleParams,LegendParams=LegendParams,AxisParams=AxisParams).items() if v is not None})

