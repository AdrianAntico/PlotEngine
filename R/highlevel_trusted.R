# Codex-owned chart admission: upstream owns analytical validity. Reuse Dots'
# table/reference/ownership primitives without re-running scientific validators.
.vi_chart_structure <- function(x) {
  vi_validate_data_structure(x)
  if(!is.null(x$metadata$refusal)) .vi_data_stop("UPSTREAM_REFUSAL","metadata$refusal","upstream refusal is preserved")
  invisible(x)
}
.vi_chart_snapshot <- function(data,metadata=list()) {
  out<-vi_data_snapshot(data,metadata)
  if(!is.null(out$metadata$refusal)) .vi_data_stop("UPSTREAM_REFUSAL","metadata$refusal","upstream refusal is preserved")
  out
}
.vi_chart_input <- function(data,x,y,group=NULL,metadata=list(),settings=vi_data_settings()) {
  .vi_settings_validate(settings)
  # Explicit transformations retain the existing data owner's public behavior.
  if(!identical(settings$mode,"retain")||length(settings$category_order))
    return(vi_prepare_plot_data(data,x,y,series=group,metadata=metadata,settings=settings))
  out<-.vi_chart_snapshot(data,metadata)
  .vi_columns(out$data,c(x,y,group),"mapping")
  for(n in unique(c(x,y,group)))if(is.numeric(out$data[[n]])&&any(is.nan(out$data[[n]])|is.infinite(out$data[[n]])))
    .vi_chart_stop("NONFINITE_VALUE",n,"NaN/Inf cannot be rendered; supply NA for an intentional gap or prepare a finite value upstream")
  if(length(x)!=1L||(!is.null(group)&&length(group)!=1L)) .vi_chart_stop("INVALID_MAPPING","x/group","select single coordinate and optional grouping columns")
  .vi_mapping_roles(out$metadata,x,y,group)
  out
}
.vi_chart_transport_column <- function(v,n) {
  supported<-is.null(attr(v,"class"))||identical(class(v),"factor")||identical(class(v),c("ordered","factor"))||identical(class(v),"Date")||identical(class(v),c("IDate","Date"))||identical(class(v),c("POSIXct","POSIXt"))
  if(inherits(v,"integer64")||!supported||is.list(v)||!is.null(dim(v))||!typeof(v)%in%c("double","integer","logical","character"))
    .vi_chart_stop("UNSUPPORTED_TYPE",n,"requires a supported atomic visualization column; integer64 needs an explicit lossless representation")
  if(is.numeric(v)&&any(is.nan(v)|is.infinite(v))) .vi_chart_stop("NONFINITE_VALUE",n,"NaN/Inf cannot be rendered; supply NA for an intentional missing observation or prepare a finite value upstream")
  v<-data.table::copy(v) # Own only transported columns, not another complete dataset.
  if(is.factor(v))v<-as.character(v)
  # htmlwidgets unboxes singleton atomics. Preserve zero/singleton arrays only;
  # ordinary long columns stay vectors, avoiding per-cell R list allocation.
  if(length(v)<=1L)vi_array(v) else unname(v)
}
.vi_chart_has_callback <- function(x) {
  if(inherits(x,"JS_EVAL"))return(!isTRUE(attr(x,"vi_columns_safe")))
  if(is.function(x))return(TRUE)
  is.list(x)&&any(vapply(x,.vi_chart_has_callback,logical(1)))
}
.vi_label_transport_refs <- function(option) {
  named<-character();positional<-FALSE
  visit<-function(value,label=FALSE) {
    if(!is.list(value))return(invisible(NULL))
    for(key in names(value)) {
      item<-value[[key]]
      if(identical(key,"formatter")&&label&&!inherits(item,"JS_EVAL")) {
        texts<-if(inherits(item,"pe_per_target"))unlist(item$values,use.names=FALSE) else item
        if(is.character(texts))for(text in texts[!is.na(texts)]) {
        refs<-regmatches(text,gregexpr("\\{@([^}]+)\\}",text,perl=TRUE))[[1L]]
        for(token in refs) {
          ref<-substr(token,3L,nchar(token)-1L)
          if(grepl("^\\[[0-9]+\\]$",ref))positional<<-TRUE else named<<-unique(c(named,ref))
        }
        }
      }else if(!key%in%c("data","source","nodes","edges","links","markPoint","markLine","markArea")) {
        if(is.list(item)&&is.null(names(item)))for(child in item)visit(child,label||key%in%c("label","endLabel")) else visit(item,label||key%in%c("label","endLabel"))
      }
    }
  }
  visit(option)
  list(named=named,positional=positional)
}
.vi_chart_payload_columns <- function(chart,option=NULL,rows=FALSE,callbacks=FALSE) {
  if(!is.null(option)) {
    if(!is.null(option$dataset))return(NULL)
    series<-.vi_config_components(option$series)
    uses<-vapply(series,function(s)is.null(s$data)&&is.null(s$nodes)&&!is.null(s$encode),logical(1))
    if(!any(uses))return(NULL)
    refs<-unlist(lapply(series[uses],function(s)unlist(s$encode,use.names=FALSE)),use.names=FALSE)
    vm<-.vi_config_components(option$visualMap);dims<-lapply(vm,`[[`,"dimension")
    a<-chart$specification$aesthetics
    generated<-vapply(vm,function(m)isTRUE(!is.null(a)&&m$id%in%c("vi-color","vi-size")),logical(1))
    native_vm<-chart$specification$configuration$native$visualMap
    numeric_dimension<-any(vapply(dims[!generated],is.numeric,logical(1)))||!is.null(native_vm)
    labels<-.vi_label_transport_refs(option)
    if(length(labels$named)).vi_columns(chart$prepared$data,labels$named,"label template")
    extra<-c(unlist(Filter(is.character,dims),use.names=FALSE),a$color_by,a$size_by,labels$named)
    columns<-if(!rows&&!callbacks&&!numeric_dimension&&!labels$positional&&is.character(refs))unique(c(refs,extra)) else names(chart$prepared$data)
  } else columns<-names(chart$prepared$data)
  columns
}
.vi_payload_plan <- local({
  last_key <- NULL
  last_plan <- NULL
  function(chart, option, transport) {
    if (!is.null(option$dataset)) return(list(columns = NULL))
    key <- NULL
    series <- .vi_config_components(option$series)
    if (length(series) && all(vapply(series, function(s)
        is.null(s$data) && is.null(s$nodes) && !is.null(s$encode), logical(1)))) {
      presentation <- option
      # Finite scalar bounds cannot reference another column or contain a
      # callback. Preserve all other visual-map configuration in the key.
      if (is.list(presentation$visualMap)) for (field in c("min", "max")) {
        bound <- presentation$visualMap[[field]]
        if (is.numeric(bound) && length(bound) == 1L && is.null(attributes(bound)) && is.finite(bound)) {
          presentation$visualMap[[field]] <- 0
        }
      }
      key <- serialize(list(presentation, chart$specification$controls, transport,
                            names(chart$prepared$data), chart$specification$aesthetics,
                            chart$specification$configuration$native$visualMap), NULL, version = 2)
      if (length(key) > 131072L) key <- NULL
      if (!is.null(key) && identical(key, last_key)) return(last_plan)
    }
    callbacks <- .vi_chart_has_callback(option) || .vi_chart_has_callback(chart$specification$controls)
    rows <- identical(transport, "rows") || (identical(transport, "auto") && callbacks)
    plan <- list(columns = .vi_chart_payload_columns(chart, option, rows, callbacks), rows = rows)
    if (!is.null(key)) {
      last_key <<- key
      last_plan <<- plan
    }
    plan
  }
})

.vi_chart_payload <- function(chart,option=NULL,transport=c("auto","columns","rows")) {
  transport<-match.arg(transport)
  .vi_chart_structure(chart$prepared)
  plan <- .vi_payload_plan(chart, option, transport)
  rows <- plan$rows
  columns <- plan$columns
  if(is.null(columns))return(NULL)
  .vi_columns(chart$prepared$data,columns,"encode")
  if(rows) {
    table<-chart$prepared$data[,columns,with=FALSE]
    source<-lapply(seq_len(nrow(table)),function(i)as.list(table[i]))
    return(vi_payload(list(dimensions=as.list(columns),source=source),roles=chart$prepared$metadata))
  }
  source<-lapply(columns,function(n).vi_chart_transport_column(chart$prepared$data[[n]],n));names(source)<-columns
  vi_payload(list(dimensions=as.list(columns),source=source),roles=chart$prepared$metadata)
}
