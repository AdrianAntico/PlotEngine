# Named presentation conveniences compile to the existing option resolver.
.vi_presentation_patch <- function(option,values,provided,complete=TRUE) {
 if(!any(c("x_formatter","y_formatter","secondary_formatter","z_formatter","z_label","z_min","z_max","label_overlap","label_width","symbol_size","show_symbol","line_width")%in%provided))return(list())
 for(n in intersect(provided,c("x_formatter","y_formatter","z_formatter","secondary_formatter")))
  if(identical(values[[n]],"currency"))stop("VI_FORMATTER: currency requires an explicit supplied unit; use a template such as '{value} USD' or a trusted formatter",call.=FALSE)
 out<-list()
 component<-function(key,patch,at=NULL) {
  old<-out[[key]]
  if(is.null(old))old<-lapply(.vi_config_components(option[[key]]),function(a)if(complete&&grepl("Axis3D$",key))a else list())
  out[[key]]<<-lapply(seq_along(old),function(i)if(is.null(at)||i%in%at).vi_object_merge(old[[i]],patch) else old[[i]])
 }
 for(d in c("x","y","z")) {
  keys<-intersect(c(paste0(d,"Axis"),paste0(d,"Axis3D")),names(option))
  field<-paste0(d,"_formatter")
  if(field%in%provided) {
   if(!length(keys))stop(field," requires a matching axis",call.=FALSE)
   v<-values[[field]]
   if(!is.null(v)&&!inherits(v,"JS_EVAL")) .vi_parameter_text(v,field,FALSE)
   for(key in keys)component(key,list(axisLabel=list(formatter=if(is.null(v))vi_clear() else v)),at=1L)
  }
 }
 if("secondary_formatter"%in%provided) {
  keys<-Filter(function(k)length(.vi_config_components(option[[k]]))>1L,intersect(c("yAxis","xAxis"),names(option)))
  if(!length(keys))stop("secondary_formatter requires a secondary axis",call.=FALSE)
  v<-values$secondary_formatter
  if(!is.null(v)&&!inherits(v,"JS_EVAL")) .vi_parameter_text(v,"secondary_formatter",FALSE)
  component(keys[[1L]],list(axisLabel=list(formatter=if(is.null(v))vi_clear() else v)),at=2L)
 }
 for(n in intersect(provided,c("z_label","z_min","z_max"))) {
  if(is.null(option$zAxis3D))stop(n," requires a zAxis3D",call.=FALSE)
  field<-switch(n,z_label="name",z_min="min",z_max="max")
  v<-values[[n]]
  if(n=="z_label").vi_parameter_text(v,n) else .vi_parameter_number(v,n)
  component("zAxis3D",stats::setNames(list(if(is.null(v))vi_clear() else v),field))
 }
 if(any(c("label_overlap","label_width")%in%provided)) {
  if("label_overlap"%in%provided).vi_parameter_flag(values$label_overlap,"label_overlap",TRUE)
  if("label_width"%in%provided).vi_parameter_number(values$label_width,"label_width",1)
  out$series<-lapply(.vi_config_components(option$series),function(s){
   p<-list(type=s$type)
   if("label_overlap"%in%provided)p$labelLayout<-list(hideOverlap=if(is.null(values$label_overlap))vi_clear() else values$label_overlap)
   if("label_width"%in%provided) {
    p$label<-list(width=if(is.null(values$label_width))vi_clear() else values$label_width,overflow="truncate")
    if(!is.null(s$itemPayload)&&startsWith(s$id,"vi-scene-"))p$itemPayload$labelWidth<-if(is.null(values$label_width))vi_clear() else values$label_width
   }
   p
  })
  if("label_overlap"%in%provided)for(key in intersect(c("xAxis","yAxis","xAxis3D","yAxis3D","zAxis3D"),names(option))) {
   component(key,list(axisLabel=list(hideOverlap=if(is.null(values$label_overlap))vi_clear() else values$label_overlap)))
  }
 }
 for(field in intersect(provided,c("symbol_size","show_symbol","line_width"))) {
  value<-values[[field]]
  if(field=="show_symbol") {
   if(!is.logical(value)||length(value)!=1L||is.na(value))stop("VI_STYLE: show_symbol requires TRUE or FALSE",call.=FALSE)
  } else if(!is.numeric(value)||length(value)!=1L||is.na(value)||!is.finite(value)||value<0)stop("VI_STYLE: ",field," requires a finite nonnegative number",call.=FALSE)
  series<-.vi_config_components(option$series)
  eligible<-vapply(series,function(s)if(field=="symbol_size")s$type%in%c("line","scatter") else identical(s$type,"line"),logical(1))
  if(!any(eligible))stop("VI_STYLE: ",field," requires an existing Cartesian ",if(field=="symbol_size")"line/scatter" else "line"," series",call.=FALSE)
  patches<-if(is.null(out$series))lapply(series,function(s)list(type=s$type)) else out$series
  for(i in which(eligible)) {
   if(field=="line_width")patches[[i]]$lineStyle$width<-value else patches[[i]][[if(field=="show_symbol")"showSymbol" else "symbolSize"]]<-value
  }
  out$series<-patches
 }
 out
}
