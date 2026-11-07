
#' Supplied-data native visualization
#' @rdname NativeDomains
#' @export
GroupedBars <- function(data,x,y,group=NULL,DisplayParams=NULL,keys=NULL,selection_group=NULL,theme='nocturne',width='100%',height=460,barGap='10%',SeriesParams=NULL,TitleParams=NULL,LegendParams=NULL,AxisParams=NULL) {
 args<-list(data=data,x=x,y=y,group=group,DisplayParams=DisplayParams,keys=keys,selection_group=selection_group,theme=theme,width=width,height=height,barGap=barGap)
 configs<-list(SeriesParams=SeriesParams,TitleParams=TitleParams,LegendParams=LegendParams,AxisParams=AxisParams)
 args<-c(args,configs[!vapply(configs,is.null,logical(1))]);do.call(Bars,args)
}

#' Supplied-data native visualization
#' @rdname NativeDomains
#' @export
StackedBars <- function(data,x,y,group=NULL,DisplayParams=NULL,keys=NULL,selection_group=NULL,theme='nocturne',width='100%',height=460,stack='supplied',SeriesParams=NULL,TitleParams=NULL,LegendParams=NULL,AxisParams=NULL) {
 args<-list(data=data,x=x,y=y,group=group,DisplayParams=DisplayParams,keys=keys,selection_group=selection_group,theme=theme,width=width,height=height,stack=stack)
 configs<-list(SeriesParams=SeriesParams,TitleParams=TitleParams,LegendParams=LegendParams,AxisParams=AxisParams)
 args<-c(args,configs[!vapply(configs,is.null,logical(1))]);do.call(Bars,args)
}

#' Supplied-data native visualization
#' @rdname NativeDomains
#' @export
StackedAreas <- function(data,x,y,group=NULL,DisplayParams=NULL,keys=NULL,selection_group=NULL,theme='nocturne',width='100%',height=460,stack='supplied',SeriesParams=NULL,TitleParams=NULL,LegendParams=NULL,AxisParams=NULL) {
 args<-list(data=data,x=x,y=y,group=group,DisplayParams=DisplayParams,keys=keys,selection_group=selection_group,theme=theme,width=width,height=height,stack=stack)
 configs<-list(SeriesParams=SeriesParams,TitleParams=TitleParams,LegendParams=LegendParams,AxisParams=AxisParams)
 args<-c(args,configs[!vapply(configs,is.null,logical(1))]);do.call(Areas,args)
}

#' Supplied-data native visualization
#' @rdname NativeDomains
#' @export
StepLines <- function(data,x,y,group=NULL,DisplayParams=NULL,keys=NULL,selection_group=NULL,theme='nocturne',width='100%',height=460,step='end',SeriesParams=NULL,TitleParams=NULL,LegendParams=NULL,AxisParams=NULL) {
 args<-list(data=data,x=x,y=y,group=group,DisplayParams=DisplayParams,keys=keys,selection_group=selection_group,theme=theme,width=width,height=height,step=step)
 configs<-list(SeriesParams=SeriesParams,TitleParams=TitleParams,LegendParams=LegendParams,AxisParams=AxisParams)
 args<-c(args,configs[!vapply(configs,is.null,logical(1))]);do.call(Lines,args)
}

#' Supplied-data native visualization
#' @rdname NativeDomains
#' @export
SmoothLines <- function(data,x,y,group=NULL,DisplayParams=NULL,keys=NULL,selection_group=NULL,theme='nocturne',width='100%',height=460,smooth=TRUE,SeriesParams=NULL,TitleParams=NULL,LegendParams=NULL,AxisParams=NULL) {
 args<-list(data=data,x=x,y=y,group=group,DisplayParams=DisplayParams,keys=keys,selection_group=selection_group,theme=theme,width=width,height=height,smooth=smooth)
 configs<-list(SeriesParams=SeriesParams,TitleParams=TitleParams,LegendParams=LegendParams,AxisParams=AxisParams)
 args<-c(args,configs[!vapply(configs,is.null,logical(1))]);do.call(Lines,args)
}
