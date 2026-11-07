# Codex chart geometry/composition; no preparation or scientific estimators.
.vi_chart_stop <- function(code, field, reason, parent=NULL) {
  stop(structure(list(message=paste0(code, ": ", field, ": ", reason),call=NULL,
    code=code,field=field,reason=reason,parent=parent),class=c("vi_chart_error","error","condition")))
}
.vi_chart_try <- function(expr) tryCatch(base::force(expr),error=function(e) {
  if (inherits(e,c("vi_chart_error","vi_data_error","vi_parameter_error"))) stop(e)
  .vi_chart_stop("INVALID_CHART_SPEC","specification",conditionMessage(e),e)
})
.vi_one_column <- function(d, column) {
  .vi_plot_columns(d,column)
  if (length(column)!=1L) .vi_chart_stop("INVALID_MAPPING","column","select one column")
}
.vi_single_series <- function(d,group=NULL) {
  if(!is.null(d$metadata$groups)) .vi_chart_stop("GROUPING_UNSUPPORTED","metadata$groups","opaque grouped results need explicitly prepared independent panels")
  refs <- d$metadata$roles$group
  if(!is.null(refs)) {
    if(all(c("table","column")%in%names(refs)))refs <- list(refs)
    for(ref in refs) {
      if(!identical(ref$table,"data")) .vi_chart_stop("GROUPING_UNSUPPORTED","group","secondary-table grouping requires a dedicated adapter")
      values <- d$data[[ref$column]]
      if(anyNA(values)||length(unique(values))>1L) .vi_chart_stop("MULTIPLE_GROUPS","group","prepare independent single-group panels; curves are never joined across declared groups")
    }
  }
  if(!is.null(group)) {
    .vi_one_column(d,group);values <- d$data[[group]]
    if(anyNA(values)||length(unique(values))>1L) .vi_chart_stop("MULTIPLE_GROUPS","group","initial constructor supports one nonmissing mapped group")
  }
  invisible(d)
}
.vi_known_shape <- function(d, shape) {
  if (!identical(d$metadata$shape,shape))
    .vi_chart_stop("SHAPE_MISMATCH","metadata$shape",paste("requires supplied",shape,"mapping"))
  # These are geometry/storage dependencies, not statistical validity checks.
  numeric_columns<-switch(shape,histogram=c("lower","upper","count"),density=c("x","y"),
    violin=c("x","y"),qq=c("position","theoretical","observed"),
    box=c("lower_whisker","q1","median","q3","upper_whisker"),
    correlation="value",hierarchy="value",character())
  if(length(numeric_columns)) {
    .vi_columns(d$data,numeric_columns)
    for(n in numeric_columns)if(!.vi_plain_numeric(d$data[[n]]))
      .vi_chart_stop("SHAPE_STORAGE",n,"geometry requires numeric storage")
  }
  if(shape=="histogram") {
    .vi_columns(d$data,"closure")
    if(!is.character(d$data$closure)).vi_chart_stop("SHAPE_STORAGE","closure","geometry requires text closure labels")
  }
  if(shape%in%c("network","hierarchy")) {
    .vi_node_ids(d$data)
    if(shape=="network") {
      links<-d$tables$links
      if(is.null(links)).vi_data_stop("MISSING_TABLE","links","network geometry needs its links table")
      .vi_columns(links,c("source","target"))
      for(n in c("source","target"))if(!is.character(links[[n]])||anyNA(links[[n]])||any(!links[[n]]%in%d$data$id))
        .vi_data_stop("DANGLING_ID",n,"link endpoints must identify supplied nodes")
    } else {
      .vi_columns(d$data,"parent");parents<-d$data$parent
      if(!is.character(parents)||any(!is.na(parents)&!parents%in%d$data$id))
        .vi_data_stop("DANGLING_ID","parent","parent must identify a supplied node")
      .vi_hierarchy_cycles(d$data$id,parents)
      roots<-d$metadata$hierarchy$roots
      if(!is.character(roots)||anyNA(roots)||anyDuplicated(roots)||!setequal(roots,d$data$id[is.na(parents)]))
        .vi_data_stop("INVALID_ROOTS","roots","geometry roots must identify parentless nodes")
    }
  }
  invisible(d)
}
.vi_same_units <- function(d, columns, allow_unknown=TRUE) {
  us<-Filter(Negate(is.null),lapply(columns,function(n).vi_plot_unit(d,n)))
  if(length(us)&&length(unique(unlist(us)))==1L)us[[1L]] else NULL
}
.vi_label_unit <- function(d,column) {
  u <- .vi_plot_unit(d,column);if(is.null(u)) column else paste0(column," (",u,")")
}
.vi_extended_chart <- function(data,specification,owned=FALSE,compile=TRUE) {
  retained<-if(owned){.vi_chart_structure(data);data}else .vi_chart_snapshot(data)
  x <- structure(list(prepared=retained,specification=specification),class=c("vi_visualization","list"))
  if(compile)vi_chart(vi_plot_option(x),specification$controls)
  x
}
.vi_finish_option <- function(option,d,detail=NULL) {
  if(is.null(option$title))option$title <- list(text="")
  option$title$subtext <- paste(c(.vi_plot_caption(d),detail),collapse="\n")
  option$title$subtextStyle <- list(fontSize=11,lineHeight=15,fontWeight="500")
  option$legend$top <- if(is.null(detail))44 else 62
  grid_top <- if(is.null(detail))72 else 92
  if(is.null(option$grid)) option$grid <- list(top=grid_top,bottom=40,left=28,right=24,containLabel=TRUE)
  else if(is.null(option$grid$top)||option$grid$top%in%c(72,92,110,135)) option$grid$top <- grid_top
  has_axes <- length(option$xAxis) > 0L || length(option$yAxis) > 0L
  vm_one <- is.list(option$visualMap) && length(option$visualMap) && !is.null(names(option$visualMap)) && !identical(option$visualMap$orient, "horizontal")
  if(is.null(option$media)&&(length(option$grid)||length(option$grid3D))) option$media <- .vi_responsive_media(axes = has_axes, color_bar = vm_one)
  option
}
#' Grouped or signed stacked bars from prepared wide data
#' @param data A vi_prepared_data envelope; no aggregation or pivot is performed.
#' @param x Category column, with unique nonmissing identities in input order.
#' @param y Numeric series columns. Missing values remain gaps, never zero-filled.
#' @param stack FALSE for grouped bars; TRUE explicitly requests signed stacking
#'   with ECharts samesign policy. No percent normalization is performed.
#' @param title Optional title.
#' @param options Distinct native root options.
#' @param controls Native renderer controls.
#' @return A retained vi_visualization.
vi_bars <- function(data,x,y,stack=FALSE,title=NULL,options=list(),controls=NULL) .vi_chart_try({
  if(!is.logical(stack)||length(stack)!=1L||is.na(stack)) .vi_chart_stop("INVALID_STACK","stack","use TRUE or FALSE")
  out <- vi_plot(data,x,y,type="bar",title=title,options=options,controls=controls)
  out$specification$kind <- "bars";out$specification$stack <- stack
  vi_plot_option(out);out
})
.vi_bars_option <- function(option,d,s) {
  if(!is.logical(s$stack)||length(s$stack)!=1L||is.na(s$stack)) .vi_chart_stop("INVALID_STACK","stack","use TRUE or FALSE")
  if(!identical(s$x_type,"category")||any(s$y_axis!=0L)) .vi_chart_stop("BAR_AXIS_DOMAIN","axes","grouped/stacked bars require one shared category/value axis pair")
  values <- d$data[[s$x]]
  if(anyNA(values)||anyDuplicated(values)) .vi_chart_stop("DUPLICATE_CATEGORY","x","supply unique nonmissing categories; aggregate explicitly through the data owner")
  if(any(s$type!="bar")) .vi_chart_stop("INVALID_STACK","type","bar constructor requires bar series")
  if(s$stack) {
    .vi_same_units(d,s$y,allow_unknown=FALSE)
    for(i in seq_along(option$series)) {option$series[[i]]$stack <- "vi-signed-stack";option$series[[i]]$stackStrategy <- "samesign"}
  }
  .vi_finish_option(option,d,if(s$stack)"Signed stack: positive and negative values accumulate separately; no normalization" else "Grouped supplied series; missing values remain gaps")
}
#' Display a supplied distribution without fitting or binning
#' @param data Envelope from vi_prepare_distribution().
#' @param kind histogram,density or qq. Shape must match owner preparation.
#' @param group Optional single-group column; declared or mapped multiple groups
#'   refuse rather than connecting unrelated curves. Use independent panels.
#' @param title Optional title.
#' @param options Distinct native root options.
#' @param controls Native renderer controls.
#' @return A retained visualization. Histograms use true numeric bin widths and
#'   supplied count heights, not density normalization. Density/QQ coordinates
#'   and method/reference metadata are supplied, never calculated here.
vi_distribution <- function(data,kind=c("histogram","density","qq"),group=NULL,title=NULL,
                            options=list(),controls=NULL) .vi_chart_try({
  kind <- match.arg(kind);.vi_chart_structure(data);.vi_known_shape(data,kind)
  if(!is.null(group)&&kind!="histogram") {
    x<-if(kind=="density")"x" else "theoretical";y<-if(kind=="density")"y" else "observed"
    out<-vi_create(data,x,y,type=if(kind=="density")"line" else "scatter",group=group,x_type="value",title=title,config=vi_config(native=options),controls=controls)
    out$specification$required_shape<-kind;out$specification$distribution<-kind
    if(kind=="density"&&length(vi_plot_option(out)$series)==1L)out<-.vi_density_presentation(out,options)
    if(kind=="qq")out<-.vi_qq_presentation(out,options)
    return(out)
  }
  .vi_single_series(data,group)
  if(kind=="histogram") return(.vi_extended_chart(data,list(kind="histogram",group=group,title=title,options=options,controls=controls)))
  x <- if(kind=="density")"x" else "theoretical";y <- if(kind=="density")"y" else "observed"
  out <- vi_plot(data,x,y,type=if(kind=="density")"line" else "scatter",x_type="value",
    title=title,options=options,controls=controls)
  out$specification$required_shape <- kind
  out$specification$distribution <- kind;out$specification$group <- group
  if(identical(kind,"density")) out <- .vi_density_presentation(out, options)
  if(identical(kind,"qq")) out <- .vi_qq_presentation(out, options)
  # The supplied-data entry point shares the public default visual identity.
  # Explicit renderer themes and native option leaves remain authoritative.
  if(is.null(controls$theme)) {
   out <- vi_design_apply(out,"nocturne")
   if(length(options))out <- vi_customize(out,native=options)
  }
  vi_plot_option(out);out
})
# A supplied density uses native monotone path geometry; no observations are estimated.
.vi_density_order <- function(x) {
 is.numeric(x)&&length(x)>1L&&all(is.na(x)|is.finite(x))&&all(is.na(diff(x))|diff(x)>0)
}
.vi_density_presentation <- function(out, options) {
 if(inherits(out,"vi_tabs")){out$widgets<-lapply(out$widgets,function(w).vi_density_presentation(w,options));return(out)}
 if(inherits(out,c("vi_board","vi_sections")))return(.vi_display_map(out,function(w).vi_density_presentation(w,options)))
 if(!inherits(out,"vi_visualization"))return(out)
 series<-if(is.list(options))options$series else NULL
 authored<-.vi_config_components(series);ss<-.vi_config_components(vi_plot_option(out)$series)
 patches<-lapply(seq_along(ss),function(i){
  first<-if(length(authored)>=i)authored[[i]] else list();s<-ss[[i]]
  patch<-Filter(Negate(is.null),list(type=s$type,id=s$id,name=s$name))
  if(!identical(s$type,"line"))return(patch)
  if(is.null(first$areaStyle))patch$areaStyle<-list(opacity=.30)
  if(is.null(first$showSymbol))patch$showSymbol<-FALSE
  if(is.null(first$smoothMonotone))patch$smoothMonotone<-"x"
  if(is.null(first$lineStyle$width))patch$lineStyle<-list(width=2.5)
  patch
 })
 vi_customize(out,native=list(series=patches))
}
# Quantile pairs are points. The size is presentation; the coordinates stay supplied.
.vi_qq_presentation <- function(out, options) {
  series <- if(is.list(options)) options$series else NULL
  first <- if(!is.list(series)) NULL else if(is.null(names(series))) series[[1L]] else series
  if(!is.null(first$symbolSize)) return(out)
  vi_customize(out, native=list(series=list(list(symbolSize=12))))
}
.vi_histogram_option <- function(d,s) {
  .vi_known_shape(d,"histogram");.vi_single_series(d,s$group);.vi_same_units(d,c("lower","upper"))
  n <- nrow(d$data)
  if(length(d$metadata$uncertainty)) .vi_chart_stop("UNSUPPORTED_UNCERTAINTY","histogram","interval annotations require a qualified adapter")
  rows <- lapply(seq_len(n),function(i)list(d$data$lower[[i]],d$data$upper[[i]],d$data$count[[i]],d$data$closure[[i]]))
  draw <- .vi_js("function(p,api){var a=api.coord([api.value(0),0]),b=api.coord([api.value(1),api.value(2)]);var q=echarts.graphic.clipRectByRect({x:a[0],y:b[1],width:b[0]-a[0],height:a[1]-b[1]},p.coordSys);if(!q)return null;var style=api.style({fill:api.visual('color'),stroke:api.visual('color'),lineWidth:1});var r=Math.min(2,Math.abs(q.width)/8,Math.abs(q.height)/8);return {type:'rect',shape:{x:q.x,y:q.y,width:q.width,height:q.height,r:r},style:style};}")
  series <- vi_series_spec("custom",rows,"Supplied bin counts",encode=list(x=list(0L,1L),y=2L,tooltip=list(0L,1L,2L,3L)),
    options=list(renderItem=draw,dimensions=list("lower","upper","count","closure")))
  o <- vi_cartesian_option(series,vi_axis_spec("value",.vi_label_unit(d,"lower")),
    vi_axis_spec("value",.vi_label_unit(d,"count"),options=list(min=0)),title=s$title,tooltip="item",options=s$options)
  .vi_finish_option(o,d,"Supplied bin counts; true numeric widths; no normalization; closure retained in tooltip")
}
#' Display supplied uncertainty endpoints and an estimate
#' @param data Prepared envelope with an existing table-qualified uncertainty record.
#' @param x,y Primary-table coordinate and target columns.
#' @param interval Exactly one uncertainty id already present in metadata.
#' @param x_type value or time, subject to vi_plot() type admission.
#' @param connect Explicitly TRUE draws straight adjacent-row band segments; FALSE
#'   draws only per-row endpoint glyphs. Missing x,estimate or either endpoint
#'   breaks a band segment. Available endpoint glyphs remain even if estimate is missing.
#' @param group Optional primary-table group column. Initial implementation admits
#'   one nonmissing group only; use independently prepared panels for more groups.
#' @param title Optional title.
#' @param options Distinct native root options.
#' @param controls Native renderer controls.
#' @return Retained vi_visualization; no interval, variance or estimator is computed.
vi_uncertainty <- function(data,x,y,interval,x_type=c("value","time"),connect=FALSE,
                           group=NULL,title=NULL,options=list(),controls=NULL) .vi_chart_try({
  .vi_extended_chart(data,list(kind="uncertainty",x=x,y=y,interval=interval,
    x_type=match.arg(x_type),connect=connect,group=group,title=title,options=options,controls=controls))
})
.vi_uncertainty_option <- function(d,s) {
  if(!is.character(s$x_type)||length(s$x_type)!=1L||!s$x_type%in%c("value","time")) .vi_chart_stop("INTERVAL_AXIS_TYPE","x_type","requires numeric value or admitted time axis")
  .vi_plot_validate_spec(d,list(x=s$x,y=s$y,type="line",y_axis=0L,x_type=s$x_type,title=s$title,options=s$options))
  .vi_one_column(d,s$y);.vi_hl_text(s$interval,"interval",FALSE)
  if(identical(s$x,s$y)) .vi_chart_stop("AMBIGUOUS_TARGET","x","uncertainty target cannot also be mapped as x")
  if(!is.logical(s$connect)||length(s$connect)!=1L||is.na(s$connect)) .vi_chart_stop("INVALID_CONNECTION","connect","declare TRUE or FALSE")
  selected <- Filter(function(u)identical(u$id,s$interval),d$metadata$uncertainty)
  if(length(selected)!=1L) .vi_chart_stop("UNKNOWN_INTERVAL","interval","select one validated uncertainty id")
  u <- selected[[1L]]
  if(!identical(u$target$table,"data")||!identical(u$target$column,s$y)||!identical(u$lower$table,"data")||!identical(u$upper$table,"data"))
    .vi_chart_stop("INTERVAL_TARGET","interval","selected primary-table interval must target the mapped y")
  for(other in d$metadata$uncertainty)
    if(!identical(other$id,u$id)&&identical(other$target$table,"data")&&other$target$column%in%c(s$x,s$y))
      .vi_chart_stop("UNREPRESENTED_INTERVAL","interval","other mapped-target uncertainty cannot be silently omitted")
  .vi_single_series(d,s$group)
  xv <- d$data[[s$x]] # Supplied order is upstream intent; do not sort or rescan it.
  lo <- d$data[[u$lower$column]];hi <- d$data[[u$upper$column]];n <- length(xv)
  endpoint <- lapply(seq_len(n),function(i)list(xv[[i]],lo[[i]],hi[[i]],d$data[[s$y]][[i]]))
  whisker <- .vi_js("function(p,api){var x=api.value(0),l=api.value(1),h=api.value(2);if(x==null||(typeof x==='number'&&!isFinite(x))||l==null||h==null||!isFinite(l)||!isFinite(h))return null;var a=api.coord([x,l]),b=api.coord([x,h]);if(!a.concat(b).every(isFinite))return null;return{type:'group',children:[{type:'line',shape:{x1:a[0],y1:a[1],x2:b[0],y2:b[1]},style:{stroke:api.visual('color')}},{type:'line',shape:{x1:a[0]-4,y1:a[1],x2:a[0]+4,y2:a[1]},style:{stroke:api.visual('color')}},{type:'line',shape:{x1:b[0]-4,y1:b[1],x2:b[0]+4,y2:b[1]},style:{stroke:api.visual('color')}}]};}")
  # Values are admitted by Dots; retain native typed x in glyph records for Grok.
  interval_label<-paste0("lower [",u$id,"; ",if(is.null(u$kind))"kind unspecified" else u$kind,"; level ",if(is.null(u$level))"unspecified" else format(u$level,digits=8),"]")
  ends <- vi_series_spec("custom",name=paste(u$id,"endpoints"),encode=list(x=0L,y=list(1L,2L),tooltip=list(1L,2L,3L)),options=list(renderItem=whisker,clip=TRUE,dimensions=list("coordinate",interval_label,"upper","estimate")))
  ends$data <- endpoint
  series <- list(ends)
  if(s$connect&&n>1L) {
    segments <- lapply(seq_len(n-1L),function(i)list(xv[[i]],xv[[i+1L]],lo[[i]],hi[[i]],lo[[i+1L]],hi[[i+1L]],d$data[[s$y]][[i]],d$data[[s$y]][[i+1L]]))
    polygon <- .vi_js("function(p,api){var v=[];for(var i=0;i<8;i++){var z=api.value(i);if(z==null||(typeof z==='number'&&!isFinite(z)))return null;v.push(z);}var pts=[api.coord([v[0],v[2]]),api.coord([v[0],v[3]]),api.coord([v[1],v[5]]),api.coord([v[1],v[4]])];if(!pts.every(function(a){return a.every(isFinite);}))return null;return{type:'polygon',shape:{points:pts},style:{fill:api.visual('color'),opacity:0.18}};}")
    band <- vi_series_spec("custom",name=paste(u$id,"straight band"),encode=list(x=list(0L,1L),y=list(2L,3L,4L,5L)),options=list(renderItem=polygon,clip=TRUE,silent=TRUE,tooltip=list(show=FALSE,trigger="none")))
    band$data <- segments;series <- c(list(band),series)
  }
  estimate <- vi_series_spec(if(s$connect)"line" else "scatter",name=s$y,encode=list(x=s$x,y=s$y),options=list(connectNulls=FALSE))
  series <- c(series,list(estimate))
  o <- vi_cartesian_option(series,vi_axis_spec(s$x_type,.vi_label_unit(d,s$x)),vi_axis_spec("value",.vi_label_unit(d,s$y)),title=s$title,options=s$options)
  meaning <- paste0("Supplied ",u$kind," interval; level ",if(is.null(u$level))"unspecified" else format(u$level,digits=8),
    if(s$connect)"; straight adjacent-row connections; missing x/estimate/endpoints break bands" else "; separate endpoint glyphs; no interpolation")
  .vi_finish_option(o,d,meaning)
}
#' Display supplied diagnostic coordinates without fitting
#' @param data Prepared envelope.
#' @param x,y Supplied primary-table coordinate columns.
#' @param kind residuals,calibration or roc. ROC/calibration require coordinates
#'   in [0,1]; no curve, metric, probability or reference line is calculated.
#' @param title Optional title.
#' @param options Distinct native root options.
#' @param controls Renderer controls.
#' @return Retained visualization.
vi_diagnostic <- function(data,x,y,kind=c("residuals","calibration","roc"),title=NULL,
                          options=list(),controls=NULL) .vi_chart_try({
  kind <- match.arg(kind)
  out <- vi_plot(data,x,y,type=if(kind=="residuals")"scatter" else "line",x_type="value",title=title,options=options,controls=controls)
  out$specification$diagnostic <- kind;vi_plot_option(out);out
})
.vi_diagnostic_option <- function(option,d,s) {
  .vi_single_series(d)
  if(!s$diagnostic%in%c("residuals","calibration","roc")) .vi_chart_stop("INVALID_DIAGNOSTIC","kind","unsupported diagnostic")
  .vi_finish_option(option,d,paste("Supplied",s$diagnostic,"coordinates; no fitting or reference-line estimation"))
}
