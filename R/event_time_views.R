# Supplied event-time functions; no survival or competing-risk estimator.
vi_event_time_views <- function(data,time,value,at_risk=NULL,interval=NULL,
                                title="Supplied event-time function",value_label=value,
                                color="#2563eb",native=list(),controls=NULL,metadata=list()) {
  if(inherits(data,"vi_prepared_data")) {
    if(length(metadata)).vi_data_stop("METADATA_REPLACEMENT","metadata","prepared input retains its metadata")
  } else data <- vi_data_snapshot(data,metadata)
  .vi_chart_structure(data)
  .vi_columns(data$data,c(time,value,at_risk))
  if(anyDuplicated(c(time,value,at_risk)))
    .vi_data_stop("EVENT_MAPPING","time/value/at_risk","select distinct supplied columns")
  for(n in c(time,value,at_risk))if(!.vi_plain_numeric(data$data[[n]]))
    .vi_data_stop("EVENT_TYPE",n,"this adapter requires numeric supplied coordinates and values")
  .vi_single_series(data,NULL)
  d<-data$data
  # Step geometry requires ordered unique finite coordinates, not an analytical check.
  if(anyNA(d[[time]])||any(!is.finite(d[[time]]))||any(diff(d[[time]])<=0))
    .vi_data_stop("EVENT_TIME",time,"supply strictly increasing finite coordinates; no sorting or aggregation is inferred")
  points<-function(column)lapply(seq_len(nrow(d)),function(i)list(d[[time]][i],d[[column]][i]))
  meta<-data$metadata
  meta$event_time<-list(time=time,value=value,at_risk=at_risk,interval=interval,
    continuity="right-continuous: value at t[i] applies until the next supplied coordinate",
    domain="only supplied time range; no extrapolation",input_rows=seq_len(nrow(d)),
    meaning="supplied function values and risk counts; no estimator or probability transformation")
  option<-list(animation=FALSE,title=list(text=title,subtext="Supplied right-continuous function; no estimation or extrapolation"),
    tooltip=list(trigger="axis"),grid=list(left=75,right=35,top=85,bottom=65,containLabel=FALSE),
    xAxis=list(type="value",name=time,nameLocation="middle",nameGap=35,min=if(nrow(d))d[[time]][1L] else 0,max=if(nrow(d))d[[time]][nrow(d)] else 1),
    yAxis=list(type="value",name=value_label),series=list())
  if(!is.null(interval)) {
    ids<-vapply(data$metadata$uncertainty,function(u)u$id,character(1));idx<-match(interval,ids)
    if(length(idx)!=1L||is.na(idx)).vi_data_stop("EVENT_INTERVAL","interval","select one supplied uncertainty record")
    view<-data;view$metadata$uncertainty<-list(data$metadata$uncertainty[[idx]])
    glyph<-.vi_uncertainty_option(view,list(x=time,y=value,interval=interval,x_type="value",connect=FALSE,group=NULL,title=title,options=list()))
    option$series<-glyph$series[seq_len(length(glyph$series)-1L)]
    for(i in seq_along(option$series)){option$series[[i]]$id<-paste0("event-interval-",i);option$series[[i]]$itemStyle<-list(color=color)}
    meta$event_time$interval_display<-"endpoints only at supplied times; no interpolated band"
  }
  option$series<-c(option$series,list(list(id="event-function",name=value,type="line",step="end",smooth=FALSE,
    connectNulls=FALSE,symbolSize=7,data=points(value),lineStyle=list(color=color),itemStyle=list(color=color))))
  curve<-.vi_scientific_finish(option,native,controls,meta)
  out<-list(curve=curve)
  if(!is.null(at_risk)) {
    risk_option<-list(animation=FALSE,title=list(text="Supplied numbers at risk",subtext="Counts shown only at supplied times; no inferred risk sets"),
      tooltip=list(trigger="item"),grid=list(left=75,right=35,top=75,bottom=65,containLabel=FALSE),
      xAxis=curve$option$xAxis,yAxis=list(type="value",name=at_risk),
      series=list(list(id="event-risk",name=at_risk,type="scatter",symbolSize=9,data=points(at_risk),
        itemStyle=list(color=color),label=list(show=TRUE,position="top",formatter=htmlwidgets::JS("function(p){return String(p.value[1]);}")))))
    risk_option$grid$left<-curve$option$grid$left;risk_option$grid$right<-curve$option$grid$right
    risk_option$grid$containLabel<-curve$option$grid$containLabel
    out$risk<-.vi_scientific_finish(risk_option,list(),controls,meta)
  }
  out
}
