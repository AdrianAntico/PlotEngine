# Constructor defaults are not authored overrides. Keep the existing config and
# composition contracts, removing only the wrapper's implicit base-line width.
.vi_theme_default_stroke <- function(chart,count) {
 chart$specification$configuration$native_series$lineStyle$width<-NULL
 parts<-chart$specification$composition$series
 if(length(parts))for(i in seq_len(min(count,length(parts))))parts[[i]]$options$lineStyle$width<-NULL
 if(length(parts))chart$specification$composition$series<-parts
 chart
}

# Theme paint targets only existing components. Data, geometry, domains and
# layout rectangles never enter this patch; caller native resolves afterwards.
.vi_theme_component_paint <- function(option,theme,config=NULL,parts=list()) {
 patch<-list()
 face<-theme$textStyle
 if(!is.null(config$foreground))face$color<-config$foreground
 if(!is.null(config$font_size))face$fontSize<-config$font_size
 for(key in intersect(c("xAxis3D","yAxis3D","zAxis3D","radiusAxis","angleAxis","parallelAxis"),names(option))) {
  paint<-theme$yAxis[intersect(names(theme$yAxis),c("axisLine","axisTick","splitLine","splitArea"))]
  if(endsWith(key,"3D")||identical(key,"parallelAxis"))for(part in c("axisLine","axisTick")) {
   if(!is.null(paint[[part]]))paint[[part]]$show<-NULL
   if(!length(paint[[part]]))paint[[part]]<-NULL
  }
  paint$axisLabel<-face;paint$nameTextStyle<-face
  values<-.vi_config_components(option[[key]])
  patch[[key]]<-lapply(values,function(x)paint)
  if(!is.null(names(option[[key]])))patch[[key]]<-patch[[key]][[1L]]
 }
 for(key in intersect(c("dataZoom","visualMap"),names(option))) {
  if(key=="dataZoom"&&!is.null(config$zoom)&&.vi_zoom_off(config$zoom))next
  allowed<-if(key=="visualMap")"textStyle" else c("backgroundColor","borderColor","fillerColor","handleStyle","textStyle","dataBackground","selectedDataBackground")
  paint<-theme[[key]][intersect(names(theme[[key]]),allowed)]
  patch[[key]]<-lapply(.vi_config_components(option[[key]]),function(x)paint)
  if(!is.null(names(option[[key]])))patch[[key]]<-patch[[key]][[1L]]
 }
 if(length(option$series))patch$series<-lapply(seq_along(.vi_config_components(option$series)),function(i) {
  s<-.vi_config_components(option$series)[[i]]
  profile<-theme[[s$type]]
  paint<-profile[intersect(names(profile),c("lineStyle","itemStyle","areaStyle","labelLine","select","blur","emphasis"))]
  if(is.null(paint))paint<-list()
  if(is.null(s$areaStyle))paint$areaStyle<-NULL
  if(identical(s$type,"pie")&&!is.null(profile$label))paint$label<-profile$label
  if(identical(s$type,"treemap"))paint$breadcrumb<-list(
   itemStyle=list(color=theme$backgroundColor,borderColor=face$color,borderWidth=1,textStyle=face),
   emphasis=list(itemStyle=list(color=face$color,textStyle=list(color=theme$backgroundColor))))
  for(state in intersect(c("select","blur","emphasis"),names(paint))) {
   paint[[state]]<-paint[[state]][intersect(names(paint[[state]]),c("itemStyle","lineStyle","label","areaStyle"))]
   if(!length(paint[[state]]))paint[[state]]<-NULL
  }
  # Existing identity keys let the owner's native resolver match the component.
  for(key in intersect(c("id","type","name"),names(s)))paint[[key]]<-s[[key]]
  own<-config$native_series
  if(i<=length(parts))own<-.vi_object_merge(own,parts[[i]]$options)
  for(key in intersect(names(own),names(paint)))paint[[key]]<-.vi_object_merge(paint[[key]],own[[key]])
  paint
 })
 patch
}
