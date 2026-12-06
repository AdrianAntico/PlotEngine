.vi_component_base_type <- function(type)if(type=="area")"line" else if(type%in%c("candlestick","boxplot"))"scatter" else type
# Codex-owned prepared Cartesian composition; transformations/statistics stay with Dots.
.vi_structural_series_fields <- function() unlist(.vi_cfg_header()$representation_policy$scientific_series_fields,use.names=FALSE)
.vi_axis_indices <- function(axis,field="axis") {
  if(is.character(axis)) {
    if(!length(axis)||anyNA(axis)||!is.null(names(axis))||!is.null(dim(axis))||!is.null(attr(axis,"class"))||any(!axis%in%c("left","right")))
      .vi_chart_stop("AXIS_MAPPING",field,"use 'left', 'right' or zero-based numeric indexes")
    return(match(axis,c("left","right"))-1L)
  }
  axis
}
#' Reusable supplied-series components
#' @param y Prepared numeric column.
#' @param type line,bar,area or scatter. Area uses a native line with areaStyle.
#' @param axis left or right for common value axes, or an explicit native zero-based index.
#' @param name Literal display name; NULL uses the column.
#' @param stack Optional named signed stack; compatible types/axes required.
#'   Analytical unit compatibility is supplied by the upstream consumer.
#' @param options Distinct native series fields; data/encode/type/axis are reserved.
#' @return Reusable vi_series_component consumed by vi_compose().
vi_series <- function(y,type=c("line","bar","area","scatter","effectScatter","candlestick","boxplot"),axis=0L,name=NULL,stack=NULL,options=list(),native_y=NULL,stackStrategy=NULL) .vi_chart_try({
  .vi_hl_text(y,"y",FALSE);.vi_hl_text(name,"name");.vi_hl_text(stack,"stack")
  axis<-.vi_axis_indices(axis)
  .vi_hl_index(axis,"axis");if(length(axis)!=1L) .vi_chart_stop("AXIS_MAPPING","axis","one native index required")
  type <- match.arg(type);.vi_hl_named(options,"options")
  if(length(intersect(names(options),.vi_structural_series_fields()))) .vi_chart_stop("SERIES_MAPPING","options","use explicit mapping/stack fields")
  out<-list(y=y,type=type,axis=as.integer(axis),name=if(is.null(name))y else name,stack=stack,options=options)
  if(type%in%c('candlestick','boxplot')) {
   count<-if(type=='candlestick')4L else 5L
   if(!is.character(native_y)||length(native_y)!=count||anyNA(native_y)||any(!nzchar(native_y))||anyDuplicated(native_y)||!identical(y,native_y[[1L]])) .vi_chart_stop('LAYER_MAPPING','native_y','distinct supplied columns in native dimension order required')
   if(!is.null(stack)) .vi_chart_stop('STACK_DOMAIN','stack','native-dimensional layers do not stack')
   out$native_y<-native_y
  } else if(!is.null(native_y)) .vi_chart_stop('LAYER_MAPPING','native_y','only native-dimensional series use multiple Y dimensions')
  if(!is.null(stackStrategy)) {
   schema<-.vi_cfg_schema();node<-schema$series_types[[.vi_component_base_type(type)]]
   shapes<-schema$nodes[[node]]$keys$stackStrategy$accepted_shapes
   if(!is.character(stackStrategy)||length(stackStrategy)!=1L||is.na(stackStrategy)||!length(shapes)||!.pe_shape_matches(stackStrategy,shapes)) .vi_chart_stop('STACK_DOMAIN','stackStrategy','use a native declared strategy')
   out$stackStrategy<-stackStrategy
  }
  structure(out,class=c("vi_series_component","list"))
})
#' Reusable supplied interval component
#' @param y Prepared target column.
#' @param interval Existing validated uncertainty ID targeting y.
#' @param connect Explicit straight adjacent-row band; FALSE draws endpoints only.
#' @return vi_interval_component; no estimation or containment assumption.
vi_interval <- function(y,interval,connect=FALSE) .vi_chart_try({
  .vi_hl_text(y,"y",FALSE);.vi_hl_text(interval,"interval",FALSE)
  if(!is.logical(connect)||length(connect)!=1L||is.na(connect)) .vi_chart_stop("INTERVAL_CONNECTION","connect","use TRUE or FALSE")
  structure(list(y=y,interval=interval,connect=connect),class=c("vi_interval_component","list"))
})
.vi_components_validate <- function(d,s) {
  c <- s$composition
  if(!is.list(c)||!is.list(c$series)||!length(c$series)||!is.list(c$intervals)) .vi_chart_stop("INVALID_COMPOSITION","composition","use vi_compose()")
  for(p in c$series) {
    if(!inherits(p,"vi_series_component")) .vi_chart_stop("INVALID_COMPONENT","series","use vi_series()")
    check <- vi_series(p$y,p$type,p$axis,p$name,p$stack,p$options,native_y=p$native_y,stackStrategy=p$stackStrategy)
    if(!identical(unclass(check),unclass(p))) .vi_chart_stop("INVALID_COMPONENT","series","mutated component fields")
  }
  ys <- vapply(c$series,`[[`,"","y");types <- vapply(c$series,function(z).vi_component_base_type(z$type),"");axes <- vapply(c$series,`[[`,0L,"axis")
  if(!identical(ys,s$y)||!identical(types,s$type)||!identical(axes,s$y_axis)||anyDuplicated(vapply(c$series,`[[`,"","name"))) .vi_chart_stop("COMPOSITION_MAPPING","series","retained component and chart mappings must agree, with unique names")
  for(p in c$series)if(!is.null(p$native_y)) {
   .vi_columns(d$data,p$native_y,'layer mapping')
   if(!all(vapply(d$data[,p$native_y,with=FALSE],is.numeric,logical(1)))) .vi_chart_stop('LAYER_MAPPING','native_y','supplied numeric columns required')
  }
  .vi_single_series(d)
  for(p in c$intervals) {
    if(!inherits(p,"vi_interval_component")) .vi_chart_stop("INVALID_INTERVAL_COMPONENT","intervals","use vi_interval()")
    vi_interval(p$y,p$interval,p$connect)
    if(!p$y%in%ys) .vi_chart_stop("INTERVAL_TARGET","y","interval must target a composed series")
  }
  ids <- vapply(c$intervals,`[[`,"","interval");if(anyDuplicated(ids)) .vi_chart_stop("DUPLICATE_INTERVAL","intervals","each supplied interval once")
  stacks <- unique(Filter(Negate(is.null),lapply(c$series,`[[`,"stack")))
  for(stack in stacks) {
    parts <- Filter(function(p)identical(p$stack,stack),c$series)
    if(any(!vapply(parts,function(p)p$type%in%c("bar","line","area"),logical(1)))||length(unique(vapply(parts,`[[`,0L,"axis")))!=1L||length(unique(vapply(parts,function(p).vi_component_base_type(p$type),"")))!=1L) .vi_chart_stop("STACK_DOMAIN","stack","stack members require compatible type and same native axis")
    # Stacking/axis intent is explicit; supplied analytical units are upstream-owned.
  }
  invisible(c)
}
.vi_composition_covers <- function(d,s,u) {
  if(is.null(s$composition))return(FALSE)
  .vi_components_validate(d,s)
  any(vapply(s$composition$intervals,function(p)identical(p$interval,u$id)&&identical(p$y,u$target$column)&&identical(u$target$table,"data"),logical(1)))
}
#' Compose named mixed series, multiple axes and supplied intervals
#' @param data A prepared envelope. Wide columns are supplied, never aggregated.
#' @param x One primary-table x column.
#' @param series Nonempty list of reusable vi_series() components.
#' @param intervals Optional list of vi_interval() components.
#' @param x_type category,value or time, following vi_plot() admission.
#' @param title Optional title.
#' @param theme Reusable vi_theme(); NULL leaves native presentation untouched.
#' @param options Distinct native root fields accepted by vi_plot().
#' @param controls Owned renderer controls.
#' @return A retained, structurally checked vi_visualization.
vi_compose <- function(data,x,series,intervals=list(),x_type=c("category","value","time"),title=NULL,theme=vi_theme(),options=list(),controls=NULL) .vi_chart_try({
  if(!is.list(series)||!length(series)||!all(vapply(series,inherits,logical(1),"vi_series_component"))) .vi_chart_stop("INVALID_COMPONENT","series","supply list(vi_series(...),...)")
  if(!is.list(intervals)) .vi_chart_stop("INVALID_INTERVAL_COMPONENT","intervals","supply list(vi_interval(...),...)")
  series<-unname(series);intervals<-unname(intervals)
  s <- list(kind="cartesian",x=x,y=vapply(series,`[[`,"","y"),type=vapply(series,function(p).vi_component_base_type(p$type),""),y_axis=vapply(series,`[[`,0L,"axis"),x_type=match.arg(x_type),title=title,options=options,controls=controls,composition=list(series=unname(series),intervals=unname(intervals)))
  out <- .vi_extended_chart(data,s,compile=FALSE)
  .vi_chart_initial_theme(out,theme)
})
.vi_composition_option <- function(option,d,s) {
  if(is.null(s$composition))return(option)
  .vi_components_validate(d,s)
  for(i in seq_along(s$composition$series)) {
    p <- s$composition$series[[i]];q <- option$series[[i]];q$name <- p$name
    if(!is.null(p$native_y)) {q$type<-p$type;q$encode$y<-as.list(p$native_y)}
    if(p$type=="area")q$areaStyle <- list(opacity=.7)
    if(!is.null(p$stack)){q$stack<-p$stack;q$stackStrategy<-"samesign"}
    if(!is.null(p$stackStrategy))q$stackStrategy<-p$stackStrategy
    if(q$type=="line")q$connectNulls<-FALSE
    option$series[[i]] <- .vi_object_merge(q,p$options)
  }
  meanings <- character()
  for(p in s$composition$intervals) {
    n <- match(p$y,s$y);axis <- s$y_axis[[n]]
    glyph <- .vi_uncertainty_option(d,list(kind="uncertainty",x=s$x,y=p$y,interval=p$interval,x_type=s$x_type,connect=p$connect,group=NULL,title=NULL,options=list(),controls=NULL))
    extra <- utils::head(glyph$series,-1L)
    extra <- lapply(extra,function(z){z$yAxisIndex<-axis;z})
    option$series <- c(option$series,extra)
    detail <- glyph$title[["subtext", exact=TRUE]]
    provenance <- .vi_plot_caption(d)
    # Remove only actual duplicated provenance, never the first qualification.
    if (!is.null(provenance) && startsWith(detail,paste0(provenance,"\n")))
      detail <- substring(detail,nchar(provenance)+2L)
    meanings <- c(meanings,strsplit(detail,"\n",fixed=TRUE)[[1L]])
  }
  names <- vapply(option$series,function(z)if(is.null(z$name))"" else z$name,"")
  if(anyDuplicated(names)) .vi_chart_stop("SERIES_IDENTITY","names","series and interval display names must be unique")
  if(length(meanings)) {
    option$title$subtext <- paste(c(option$title$subtext,meanings),collapse="\n")
    option$legend$top<-90
    if(is.null(s$options$grid))option$grid$top<-155
  }
  option
}
#' Add supplied reference lines or literal annotations
#' @param chart A retained Cartesian visualization.
#' @param values Finite supplied reference values.
#' @param axis x or y for a reference line.
#' @param series Target source y column, or group label for vi_grouped(); NULL only for a single rendered series.
#' @param labels Optional reference names.
#' @param options Native markLine or markPoint presentation fields.
#' @return A retained visualization; no reference statistic is computed.
vi_reference <- function(chart,values,axis=c("y","x"),series=NULL,labels=NULL,options=list()) .vi_chart_try({
  note <- list(kind="reference",values=values,axis=match.arg(axis),series=series,labels=labels,options=options)
  out<-chart;out$prepared<-.vi_chart_snapshot(chart$prepared)
  out$specification$notes<-c(out$specification$notes,list(note))
  .vi_resolution_store(out)
})
#' @rdname vi_reference
#' @param x,y One explicit coordinate, matching the chart's declared axis meaning.
#' @param label Literal annotation text.
vi_annotation <- function(chart,x,y,label,series=NULL,options=list()) .vi_chart_try({
  .vi_hl_text(label,"label",FALSE)
  if(length(x)!=1L||is.na(x)||(!is.character(x)&&!is.numeric(x)&&!inherits(x,c("Date","POSIXct")))) .vi_chart_stop("ANNOTATION_COORDINATE","x","requires one explicit axis coordinate")
  if((is.numeric(x)||inherits(x,c("Date","POSIXct")))&&!is.finite(as.numeric(x))) .vi_chart_stop("ANNOTATION_COORDINATE","x","must be finite")
  if(!is.numeric(y)||length(y)!=1L||!is.finite(y)) .vi_chart_stop("ANNOTATION_COORDINATE","y","requires one finite supplied value")
  out<-chart;out$prepared<-.vi_chart_snapshot(chart$prepared)
  out$specification$notes<-c(out$specification$notes,list(list(kind="annotation",x=x,y=y,label=label,series=series,options=options)))
  .vi_resolution_store(out)
})
.vi_notes_option <- function(option,s,d) {
  if(is.null(s$notes))return(option)
  if(is.null(s$y)||is.null(s$x_type)||!is.list(s$notes)) .vi_chart_stop("ANNOTATION_DOMAIN","notes","requires a retained Cartesian chart")
  for(p in s$notes) {
    available<-vapply(option$series,function(z)if(is.null(z$name))"" else z$name,"")
    if(identical(s$kind,"grouped")) {
      target<-p$series
      if(is.null(target)){if(length(available)!=1L).vi_chart_stop("AMBIGUOUS_SERIES","series","choose one group label");target<-available[[1L]]}
      .vi_hl_text(target,"series",FALSE);index<-match(target,available)
      if(is.na(index)).vi_chart_stop("UNKNOWN_SERIES","series","choose a rendered group label")
    } else {
      if(is.null(p$series)){if(length(s$y)!=1L).vi_chart_stop("AMBIGUOUS_SERIES","series","choose one mapped y column");column<-s$y}else column<-p$series
      .vi_hl_text(column,"series",FALSE);at<-match(column,s$y);if(is.na(at)).vi_chart_stop("UNKNOWN_SERIES","series","choose one mapped y column")
      name<-if(is.null(s$composition))column else s$composition$series[[at]]$name
      index<-match(name,available);if(is.na(index)).vi_chart_stop("UNKNOWN_SERIES","series","target series absent")
    }
    if(identical(p$kind,"reference")) {
      .vi_style_fields(p$options,c("lineStyle","label","symbol","symbolSize","emphasis","blur","select"),"reference options")
      fragment<-vi_mark_line_options(p$values,p$axis,p$labels,p$options)
      style<-fragment$markLine;style$data<-NULL
      entries<-lapply(fragment$markLine$data,function(z).vi_object_merge(style,z))
      if(is.null(option$series[[index]]$markLine))option$series[[index]]$markLine<-list(symbol=vi_array(c("none","none")),data=entries) else option$series[[index]]$markLine$data<-c(option$series[[index]]$markLine$data,entries)
    } else if(identical(p$kind,"annotation")) {
      .vi_hl_text(p$label,"label",FALSE)
      if(length(p$x)!=1L||is.na(p$x)||!is.numeric(p$y)||length(p$y)!=1L||!is.finite(p$y)) .vi_chart_stop("ANNOTATION_COORDINATE","notes","requires scalar supplied coordinates")
      if((is.numeric(p$x)||inherits(p$x,c("Date","POSIXct")))&&!is.finite(as.numeric(p$x))) .vi_chart_stop("ANNOTATION_COORDINATE","x","must be finite")
      if(s$x_type=="category"&&(!is.character(p$x)||!p$x%in%as.character(d$data[[s$x]]))).vi_chart_stop("ANNOTATION_COORDINATE","x","category annotation uses an existing literal label")
      if(s$x_type=="value"&&(!is.numeric(p$x)||!is.null(attr(p$x,"class"))||!is.finite(p$x))).vi_chart_stop("ANNOTATION_COORDINATE","x","value annotation requires plain numeric")
      if(s$x_type=="time"&&!(inherits(p$x,c("Date","POSIXct"))||is.numeric(p$x))).vi_chart_stop("ANNOTATION_COORDINATE","x","time annotation requires typed time or declared epoch milliseconds")
      .vi_hl_named(p$options,"annotation options");if("data"%in%names(p$options)).vi_chart_stop("ANNOTATION_MAPPING","options","data reserved")
      point<-.vi_object_merge(list(label=list(formatter="{b}")),p$options);point$data<-list(list(name=p$label,coord=vi_array(list(p$x,p$y))))
      if(is.null(option$series[[index]]$markPoint))option$series[[index]]$markPoint<-point else option$series[[index]]$markPoint$data<-c(option$series[[index]]$markPoint$data,point$data)
    } else .vi_chart_stop("INVALID_ANNOTATION","notes","unknown note kind")
  }
  option
}
#' Draw explicitly grouped long prepared series without joining groups
#' @param data A prepared long envelope, including vi_prepare_series() output.
#' @param x,y Supplied x and numeric measure columns.
#' @param group One primary-table group column; NULL uses declared roles$group.
#' @param type line,bar,area or scatter.
#' @param stack Explicit signed stacking for compatible bar/area series.
#' @param x_type category,value or time. Numeric/time curves require increasing x per group.
#' @param title Optional title.
#' @param theme Reusable theme, or NULL.
#' @param series_options Shared native series options excluding mappings/stack.
#' @param options Native root fields excluding structural mappings.
#' @param controls Owned renderer controls.
#' @return Retained grouped visualization. Categorical positions with no observation
#' render as NA gaps; original long data/metadata remain intact and no zero is invented.
vi_grouped <- function(data,x,y,group=NULL,type=c("line","bar","area","scatter"),stack=FALSE,
                       x_type=c("category","value","time"),title=NULL,theme=vi_theme(),series_options=list(),options=list(),controls=NULL) .vi_chart_try({
  .vi_chart_structure(data)
  if(is.null(group)) {
    ref<-data$metadata$roles$group
    if(!is.list(ref)||!identical(ref$table,"data")||!is.character(ref$column)||length(ref$column)!=1L) .vi_chart_stop("GROUP_MAPPING","group","choose one primary-table group column")
    group<-ref$column
  }
  out<-.vi_extended_chart(data,list(kind="grouped",x=x,y=y,group=group,type=match.arg(type),x_type=match.arg(x_type),stack=stack,series_options=series_options,title=title,options=options,controls=controls),compile=FALSE)
  .vi_chart_initial_theme(out,theme)
})
# Zip equal-length columns into one list per row. Each cell is column[[i]], so
# integer, double, NA, Date, POSIXct and scalar attributes stay intact.
# Lengths are not recycled. data.table::transpose() of these list columns
# promotes mixed storage before 1.16 (and still promotes unless list.cols=TRUE,
# which drops attributes). This zipper does not call it.
.vi_zip_columns <- function(columns) {
  if(!is.list(columns)||!length(columns))return(list())
  n<-lengths(columns,use.names=FALSE)
  if(any(n!=n[[1L]]))stop("VI_COORDINATES: grouped columns must share one length",call.=FALSE)
  rows<-n[[1L]]
  if(!rows)return(list())
  lapply(seq_len(rows),function(i)lapply(columns,function(column)column[[i]]))
}
.vi_coordinate_rows <- function(x,y) .vi_zip_columns(list(x,y))
.vi_grouped_option <- function(d,s) {
  if(!is.null(s$required_shape)).vi_known_shape(d,s$required_shape)
  if(!is.null(s$distribution)) {
    shape<-s$distribution
    if(!is.character(shape)||length(shape)!=1L||!shape%in%c("density","qq")||!identical(s$required_shape,shape)) .vi_chart_stop("INVALID_DISTRIBUTION","kind","requires the original supplied density/QQ shape")
    expected<-if(shape=="density")c("x","y","line") else c("theoretical","observed","scatter")
    if(!identical(s$x,expected[[1L]])||!identical(s$y,expected[[2L]])||!identical(s$type,expected[[3L]])||!identical(s$x_type,"value")) .vi_chart_stop("DISTRIBUTION_MAPPING","specification","supplied shape mappings remain authoritative")
  }
  native<-if(identical(s$type,"area"))"line" else s$type
  axis<-if(is.null(s$y_axis))0L else s$y_axis
  .vi_hl_index(axis,"y_axis")
  if(length(axis)!=1L||axis>=10000L).vi_chart_stop("AXIS_MAPPING","y_axis","one bounded native index is required for the grouped measure")
  .vi_plot_validate_spec(d,list(x=s$x,y=s$y,type=native,y_axis=axis,retained_axis_count=axis+1L,x_type=s$x_type,title=s$title,options=s$options))
  if(!s$type%in%c("line","bar","area","scatter")||length(s$type)!=1L) .vi_chart_stop("GROUP_TYPE","type","unsupported grouped representation")
  .vi_one_column(d,s$group);.vi_one_column(d,s$y);.vi_family_numeric(d,s$y,missing=TRUE)
  if(s$group%in%c(s$x,s$y)) .vi_chart_stop("GROUP_MAPPING","group","group and coordinates must be distinct")
  group_values<-as.character(d$data[[s$group]])
  groups<-.vi_category_levels(d$data[[s$group]],"group");groups<-groups[groups%in%group_values]
  # Index supplied rows once; never rescan/coerce the full grouping column per series.
  group_rows<-unname(split(seq_len(nrow(d$data)),factor(group_values,levels=groups)))
  declared<-d$metadata$roles$group
  if(!is.null(declared)) {
    refs<-if(all(c("table","column")%in%names(declared)))list(declared) else declared
    for(ref in refs)if(!identical(ref$table,"data")||(!identical(ref$column,s$group)&&length(unique(d$data[[ref$column]]))>1L)) .vi_chart_stop("UNREPRESENTED_GROUP","group","other declared groups cannot be silently joined")
  }
  if(!is.null(d$metadata$groups)) .vi_chart_stop("GROUPING_UNSUPPORTED","metadata$groups","opaque grouping needs an explicit prepared group column")
  .vi_family_intervals(d,list(vi_ref(s$x),vi_ref(s$y)))
  if((s$type!="scatter"||s$x_type=="category")&&anyDuplicated(d$data[,c(s$group,s$x),with=FALSE])) .vi_chart_stop("DUPLICATE_SERIES_KEY","x/group","prepare aggregation explicitly; duplicate group/coordinate rows refuse")
  if(!is.logical(s$stack)||length(s$stack)!=1L||is.na(s$stack)||(s$stack&&!s$type%in%c("bar","area"))) .vi_chart_stop("GROUP_STACK","stack","signed stacking supports explicit bar or area groups")
  if(s$stack).vi_same_units(d,s$y,allow_unknown=FALSE)
  # Reuse reusable-series admission; no implicit series/data/axis overrides.
  vi_series(s$y,s$type,options=s$series_options)
  cats<-if(s$x_type=="category").vi_category_levels(d$data[[s$x]],"x") else NULL
  if(s$stack&&s$x_type!="category") {
    domains<-lapply(group_rows,function(at)d$data[[s$x]][at])
    if(any(vapply(domains,function(z)!identical(z,domains[[1L]]),logical(1)))) .vi_chart_stop("STACK_X_DOMAIN","x","numeric/time stacks require identical ordered x coordinates in every group; prepare alignment explicitly")
  }
  series<-lapply(seq_along(groups),function(i) {
    g<-groups[[i]];at<-group_rows[[i]];xs<-d$data[[s$x]][at];ys<-d$data[[s$y]][at]
    if(s$x_type=="category") {
      positions<-match(cats,as.character(xs));points<-lapply(seq_along(cats),function(i)list(i-1L,if(is.na(positions[i]))NA_real_ else ys[[positions[i]]]))
    } else {
      points<-.vi_coordinate_rows(xs,ys)
    }
    # Typed coordinates have passed prepared-data admission; retain them for the
    # owned serializer rather than sending them through raw native-data admission.
    q<-vi_series_spec(native,name=g,encode=list(x=0L,y=1L),options=s$series_options)
    q$data<-points;q$yAxisIndex<-as.integer(axis)
    if(s$type=="area"&&is.null(q$areaStyle))q$areaStyle<-list(opacity=.7)
    if(native=="line")q$connectNulls<-FALSE
    if(s$stack){q$stack<-if(is.null(s$stack_name))"supplied-groups" else s$stack_name;q$stackStrategy<-"samesign"}
    q
  })
  if(!length(series)){
    # A registered empty state has no supplied groups or observations. One
    # unnamed empty drawing series keeps native axes/lifecycle available.
    empty<-vi_series_spec(native,encode=list(x=0L,y=1L));empty$data<-list();empty$yAxisIndex<-as.integer(axis);series<-list(empty)
  }
  axes<-lapply(seq.int(0L,axis),function(i)vi_axis_spec("value",if(i==axis).vi_label_unit(d,s$y) else NULL,position=if(i==0L)"left" else "right"))
  if(length(s$layers)) {
    layers<-.vi_create_components(s$layers)
    if(any(vapply(layers,function(p)!is.null(p$stack),logical(1)))) .vi_chart_stop("STACK_DOMAIN","layers","independent grouped-chart layers do not infer shared stacks; use explicit wide components")
    used<-sort(unique(c(axis,vapply(layers,`[[`,0L,"axis"))))
    if(max(used)>=10000L).vi_chart_stop("AXIS_MAPPING","layers","native axis index exceeds the retained axis bound")
    if(length(axes)<max(used)+1L)for(i in seq.int(length(axes),max(used)))axes[[i+1L]]<-vi_axis_spec("value",position=if(i==0L)"left" else "right")
    for(p in layers) {
      dimensions<-if(is.null(p$native_y))p$y else p$native_y
      .vi_family_numeric(d,dimensions,missing=TRUE)
      .vi_family_intervals(d,list(vi_ref(s$x),vi_ref(p$y)))
      kind<-if(p$type=="area")"line" else p$type
      identities<-if(is.null(p$options$id))NULL else .vi_entity_keys(data.table::data.table(layer=rep(p$options$id,length(groups)),group=groups),c("layer","group"),"series")
      for(i in seq_along(groups)) {
        at<-group_rows[[i]];xs<-d$data[[s$x]][at]
        supplied<-lapply(dimensions,function(column)d$data[[column]][at])
        if(!is.null(cats)) {
          positions<-match(cats,as.character(xs))
          coordinates<-seq_along(cats)-1L
          supplied<-lapply(supplied,function(column)column[positions])
        } else coordinates<-xs
        points<-.vi_zip_columns(c(list(coordinates),supplied))
        options<-p$options
        if(!is.null(identities))options$id<-identities[[i]]
        q<-vi_series_spec(kind,name=paste(groups[[i]],p$name,sep=" / "),encode=list(x=0L,y=if(length(dimensions)==1L)1L else as.list(seq_along(dimensions))),options=options)
        q$data<-points;q$yAxisIndex<-p$axis;q$dimensions<-as.list(c(s$x,dimensions))
        if(kind=="line")q$connectNulls<-FALSE
        if(p$type=="area")q$areaStyle<-.vi_object_merge(list(opacity=.7),if(is.null(q$areaStyle))list() else q$areaStyle)
        series<-c(series,list(q))
      }
      if(p$axis!=axis&&is.null(axes[[p$axis+1L]]$name))axes[[p$axis+1L]]<-vi_axis_spec("value",.vi_label_unit(d,p$y),position=if(p$axis==0L)"left" else "right")
    }
    names<-vapply(series,function(q)q$name,"")
    if(anyDuplicated(names)).vi_chart_stop("SERIES_IDENTITY","layers","base groups and layer names must be distinct")
  }
  if(!is.null(s$authored_stack)&&length(s$authored_stack)==length(series))for(i in seq_along(series)) {
   if(!is.null(s$authored_stack[[i]]))series[[i]]$stack<-s$authored_stack[[i]]
   if(!is.null(s$authored_stack_strategy)&&length(s$authored_stack_strategy)>=i&&!is.null(s$authored_stack_strategy[[i]]))series[[i]]$stackStrategy<-s$authored_stack_strategy[[i]]
  }
  o<-vi_cartesian_option(series,vi_axis_spec(s$x_type,.vi_label_unit(d,s$x),data=if(is.null(cats))NULL else unname(cats)),if(length(axes)==1L)axes[[1L]] else axes,title=s$title,options=s$options)
  .vi_finish_option(o,d,if(s$stack)"Signed stack: positive and negative values accumulate separately; no normalization" else NULL)
}

# Authored layer options use the existing typed series override interface.
# No palette/default treatment is generated here; structural mappings must match.
.vi_grouped_layer_overrides <- function(option,chart) {
 s<-chart$specification
 if(!identical(s$kind,"grouped")||!length(s$layers))return(option)
 values<-as.character(chart$prepared$data[[s$group]])
 groups<-.vi_category_levels(chart$prepared$data[[s$group]],"group");groups<-groups[groups%in%values]
 patches<-list()
 for(p in Filter(function(p)length(p$options)>0L,s$layers))for(g in groups) {
  target<-paste(g,p$name,sep=" / ");authored<-p$options
  if(!is.null(authored$id)) {
   target_index<-which(vapply(option$series,function(q)identical(q$name,target),logical(1)))
   if(length(target_index)!=1L).vi_chart_stop("SERIES_IDENTITY","layers","grouped layer target must be unique")
   authored$id<-option$series[[target_index]]$id
  }
  target_style<-s$configuration$series[[target]]
  if(!is.null(target_style))authored<-.vi_object_merge(authored,.vi_config_series(target_style))
  patches<-c(patches,list(vi_series_override(target,authored,by="name")))
 }
 if(!length(patches))return(option)
 native<-s$design_base_native
 if(is.null(native))native<-s$configuration$native
 if(is.null(native))native<-list()
 resolved<-.vi_basis_resolve(user=native,series=patches,reusable=vi_config_reuse("admitted-grouped-layers",option),allow_unknown=TRUE,validate=TRUE)$option
 .vi_config_mapping_check(option,resolved)
 resolved
}
