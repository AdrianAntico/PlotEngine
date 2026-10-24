#' A composable supplied-value chart layer
#'
#' Layers map variables from the chart's supplied table. They never estimate,
#' aggregate or require a preparation envelope. Named style controls autocomplete;
#' options preserves native series customization, including JavaScript callbacks.
#' @param y One numeric column name.
#' @param type bar, line, area or scatter.
#' @param axis Zero-based value axis index.
#' @param name Optional legend name.
#' @param stack Optional native stack name.
#' @param smooth,show_symbol Optional line/area controls.
#' @param line_width Optional nonnegative line width.
#' @param opacity Optional area opacity in [0,1].
#' @param symbol_size Optional nonnegative symbol size.
#' @param options Native series options, overriding named style values.
#' @return A reusable vi_series_component consumed by layers or components.
#' @export
vi_layer <- function(y,type=c("line","bar","area","scatter"),axis=0L,name=NULL,
 stack=NULL,smooth=NULL,show_symbol=NULL,line_width=NULL,opacity=NULL,symbol_size=NULL,options=list()) {
  type<-match.arg(type)
  .vi_parameter_flag(smooth,"smooth",TRUE);.vi_parameter_flag(show_symbol,"show_symbol",TRUE)
  .vi_parameter_number(line_width,"line_width",0);.vi_parameter_number(opacity,"opacity",0,1)
  .vi_parameter_number(symbol_size,"symbol_size",0)
  if(type%in%c("bar","scatter")&&any(vapply(list(smooth,show_symbol,line_width,opacity),Negate(is.null),logical(1))))
    .vi_parameter_error("type","line/area settings require a line/area layer","Use native options for specialized series styling")
  if(type!="area"&&!is.null(opacity)).vi_parameter_error("opacity","requires an area layer","Use options for item opacity")
  style<-list()
  if(!is.null(smooth))style$smooth<-smooth
  if(!is.null(show_symbol))style$showSymbol<-show_symbol
  if(!is.null(line_width))style$lineStyle<-list(width=line_width)
  if(!is.null(opacity))style$areaStyle<-list(opacity=opacity)
  if(!is.null(symbol_size))style$symbolSize<-symbol_size
  .vi_hl_named(options,"options")
  vi_series(y,type,axis=axis,name=name,stack=stack,options=.vi_object_merge(style,options))
}

#' Compose supplied chart layers with discoverable common settings
#' @param data Supplied data.frame/data.table or optional prepared envelope.
#' @param x Primary coordinate column name.
#' @param layers List of vi_layer()/vi_series() objects, in drawing order.
#' @param title,theme,palette,labels,legend,zoom Common presentation settings.
#' @param x_label,y_label,secondary_label Axis titles.
#' @param native Complete native root presentation options, including callbacks.
#' @param metadata Supplied metadata retained unchanged.
#' @param controls Existing renderer controls/events.
#' @return A retained vi_visualization. This changes an R specification, not a live instance.
#' @export
vi_chart_layers <- function(data,x,layers,title=TRUE,theme="report",palette=NULL,labels=NULL,
 legend="auto",zoom=NULL,x_label=NULL,y_label=NULL,secondary_label=NULL,native=list(),metadata=list(),controls=NULL) {
  vi_create(data,x,components=layers,metadata=metadata,controls=controls,
    config=vi_config(title=title,theme=theme,palette=palette,labels=vi_labels(show=labels),
      legend=vi_legend(legend),zoom=zoom,x_axis=vi_axis(x_label),y_axis=vi_axis(y_label),
      secondary_axis=vi_axis(secondary_label),native=native))
}

#' Plot one supplied frame without estimating intermediate states
#' @param frames A vi_supplied_frames from vi_prepare_frames().
#' @param index One-based supplied frame position.
#' @param x,y Supplied coordinate and value column names.
#' @param type bar, line, area or scatter (one per y).
#' @param ... Passed to vi_create(), including components/config/controls.
#' @return A retained chart with exact supplied frame metadata. Not a live browser update.
#' @export
vi_frame_chart <- function(frames,index,x,y=NULL,type="line",...) {
  if(is.null(y)&&missing(type))return(vi_create(vi_frame_data(frames,index),x,...))
  vi_create(vi_frame_data(frames,index),x,y,type=type,...)
}
