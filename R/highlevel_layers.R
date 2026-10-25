#' A composable supplied-value chart layer
#'
#' Layers map variables from the chart's supplied table. They never estimate,
#' aggregate or require a preparation envelope. Named style controls autocomplete;
#' options preserves native series customization, including JavaScript callbacks.
#' @param y One numeric column name.
#' @param type bar, line, area or scatter.
#' @param axis left or right for common value axes, or a zero-based native index.
#' @param name Optional legend name.
#' @param stack Optional native stack name.
#' @param smooth,show_symbol Optional line/area controls.
#' @param line_width Optional nonnegative line width.
#' @param opacity Optional area fill, line, or item opacity in [0,1].
#' @param symbol_size Optional nonnegative symbol size.
#' @param color Optional literal layer color.
#' @param line_type solid, dashed or dotted for line/area layers.
#' @param bar_width Optional bar width in pixels.
#' @param symbol Optional native symbol.
#' @param labels Optional logical layer-label visibility.
#' @param label_position Optional native label position.
#' @param options Native series options, overriding named style values.
#' @return A reusable vi_series_component consumed by layers or components.
#' @export
vi_layer <- function(y,type=c("line","bar","area","scatter"),axis=0L,name=NULL,
 stack=NULL,smooth=NULL,show_symbol=NULL,line_width=NULL,opacity=NULL,symbol_size=NULL,options=list(),color=NULL,line_type=NULL,bar_width=NULL,symbol=NULL,labels=NULL,label_position=NULL) {
  type<-match.arg(type)
  .vi_parameter_flag(smooth,"smooth",TRUE);.vi_parameter_flag(show_symbol,"show_symbol",TRUE)
  .vi_parameter_number(line_width,"line_width",0);.vi_parameter_number(opacity,"opacity",0,1)
  .vi_parameter_number(symbol_size,"symbol_size",0)
  if(type%in%c("bar","scatter")&&any(vapply(list(smooth,show_symbol,line_width),Negate(is.null),logical(1))))
    .vi_parameter_error("type","line/area settings require a line/area layer","Use native options for specialized series styling")
  .vi_parameter_text(color,"color");.vi_parameter_text(symbol,"symbol")
  .vi_parameter_choice(line_type,c("solid","dashed","dotted"),"line_type",TRUE)
  .vi_parameter_number(bar_width,"bar_width",0);.vi_parameter_flag(labels,"labels",TRUE);.vi_parameter_text(label_position,"label_position")
  if(!is.null(line_type)&&!type%in%c("line","area")).vi_parameter_error("line_type","requires a line or area layer","Use color and opacity for bar/scatter layers")
  if(!is.null(bar_width)&&type!="bar").vi_parameter_error("bar_width","requires a bar layer","Choose type='bar'")
  style<-list()
  if(!is.null(smooth))style$smooth<-smooth
  if(!is.null(show_symbol))style$showSymbol<-show_symbol
  if(!is.null(line_width))style$lineStyle<-list(width=line_width)
  if(!is.null(opacity)){field<-if(type=="area")"areaStyle" else if(type=="line")"lineStyle" else "itemStyle";style[[field]]$opacity<-opacity}
  if(!is.null(color)){style$itemStyle$color<-color;if(type%in%c("line","area"))style$lineStyle$color<-color;if(type=="area")style$areaStyle$color<-color}
  if(!is.null(line_type))style$lineStyle$type<-line_type
  if(!is.null(bar_width))style$barWidth<-bar_width
  if(!is.null(symbol))style$symbol<-symbol
  if(!is.null(labels))style$label$show<-labels
  if(!is.null(label_position))style$label$position<-label_position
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
#' @param x_rotate Optional x-axis tick rotation.
#' @param x_min,x_max,y_min,y_max Explicit display bounds.
#' @param font_size,background,foreground Common typography and colors.
#' @param tooltip_digits,tooltip_formatter Display precision or explicit JavaScript formatter.
#' @param label_by,tooltip_fields Supplied label and tooltip columns.
#' @param intervals Existing supplied vi_interval() components, without estimation.
#' @param metadata Supplied metadata retained unchanged.
#' @param controls Existing renderer controls/events.
#' @return A retained vi_visualization. This changes an R specification, not a live instance.
#' @export
vi_chart_layers <- function(data,x,layers,title=TRUE,theme="report",palette=NULL,labels=NULL,
 legend="auto",zoom=NULL,x_label=NULL,y_label=NULL,secondary_label=NULL,native=list(),metadata=list(),controls=NULL,
 x_rotate=NULL,x_min=NULL,x_max=NULL,y_min=NULL,y_max=NULL,font_size=NULL,background=NULL,foreground=NULL,
 tooltip_digits=NULL,tooltip_formatter=NULL,label_by=NULL,tooltip_fields=NULL,intervals=list()) {
  if(!is.null(tooltip_formatter))native<-.vi_object_merge(list(tooltip=list(formatter=vi_as_handler(tooltip_formatter))),native)
  vi_create(data,x,components=layers,intervals=intervals,metadata=metadata,controls=controls,label_by=label_by,tooltip_fields=tooltip_fields,
    config=vi_config(title=title,theme=theme,palette=palette,labels=if(inherits(labels,"vi_labels"))labels else vi_labels(show=labels),
      legend=vi_legend(legend),zoom=zoom,x_axis=vi_axis(x_label,rotate=x_rotate,min=x_min,max=x_max),y_axis=vi_axis(y_label,min=y_min,max=y_max),
      secondary_axis=vi_axis(secondary_label),font_size=font_size,background=background,foreground=foreground,
      tooltip=vi_tooltip(digits=tooltip_digits,trigger=if(is.null(tooltip_formatter))"auto" else "item"),native=native))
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
