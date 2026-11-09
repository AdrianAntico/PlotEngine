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
# supplied data rectangles never enter this patch; native presentation resolves afterwards.
.vi_theme_calendar_gap <- function(axis) {
 formatter<-axis$axisLabel$formatter
 if(identical(axis$type,"time")&&is.character(formatter)&&length(formatter)==1L&&
    grepl("viCalendarDate",formatter,fixed=TRUE)) axis$nameGap else NULL
}
.vi_theme_axis_options <- function(option,theme) {
 # ECharts themes describe an axis style once. A resolved chart can contain
 # several independent axes; a singleton option must not replace that array.
 keys<-c("axisLine","axisTick","axisLabel","splitLine","splitArea","minorTick","minorSplitLine","axisPointer","nameTextStyle","nameGap","nameRotate","nameLocation")
 for(key in intersect(c("xAxis","yAxis"),names(theme))) {
  axes<-.vi_config_components(option[[key]])
  if(!length(axes)){theme[[key]]<-NULL;next}
  templates<-.vi_config_components(theme[[key]])
  if(!length(templates)){theme[[key]]<-NULL;next}
  paints<-lapply(seq_along(axes),function(i) {
   template<-templates[[min(i,length(templates))]]
   paint<-template[intersect(names(template),keys)]
   gap<-.vi_theme_calendar_gap(axes[[i]])
   if(!is.null(gap))paint$nameGap<-gap
   if(!is.null(axes[[i]]$id))paint$id<-axes[[i]]$id
   paint
  })
  theme[[key]]<-if(length(axes)==1L)paints[[1L]] else paints
 }
 theme
}

.vi_theme_component_paint <- function(option,theme,config=NULL,parts=list()) {
 patch<-list()
 face<-theme$textStyle
 if(!is.null(config$foreground))face$color<-config$foreground
 if(!is.null(config$font_size))face$fontSize<-config$font_size
 paper<-theme$backgroundColor;ink<-face$color
 if(!is.null(option$matrix))patch$matrix<-list(x=list(label=face),y=list(label=face))
 if(!is.null(option$calendar))patch$calendar<-list(
  top=138,left=64,right=24,bottom=84,
  itemStyle=list(color=paper,borderColor=.vi_wash(ink,.16),borderWidth=1),
  splitLine=list(lineStyle=list(color=.vi_wash(ink,.45),width=1)),
  dayLabel=.vi_object_merge(face,list(margin=12)),monthLabel=.vi_object_merge(face,list(margin=14)),
  yearLabel=.vi_object_merge(face,list(position="top",margin=48,fontSize=20,fontWeight=600)))
 if(!is.null(option$radar))patch$radar<-list(
  radius="52%",nameGap=12,
  axisName=.vi_object_merge(face,list(fontWeight=600)),axisLine=list(lineStyle=list(color=.vi_wash(ink,.32))),
  splitLine=list(lineStyle=list(color=.vi_wash(ink,.24))),
  splitArea=list(areaStyle=list(color=list(.vi_wash(ink,.025),.vi_wash(ink,.055)))))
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
  if(key=="visualMap"&&(!is.null(option$calendar)||identical(option$visualMap$id,"pe-domain-values")))allowed<-c(allowed,"inRange")
  paint<-theme[[key]][intersect(names(theme[[key]]),allowed)]
  if(key=="visualMap"&&identical(option$visualMap$id,"pe-domain-values")&&!length(paint$inRange$color)) {
   accent<-if(length(theme$color))theme$color[[1L]] else ink
   paint$inRange<-list(color=list(.vi_wash(accent,.18),accent))
  }
  patch[[key]]<-lapply(.vi_config_components(option[[key]]),function(x){
    # Paint is a coat. Zoom type and the generated id stay on the component so
    # a later authored zoom can still replace the navigator by identity.
    painted<-if(identical(key,"dataZoom")).vi_object_merge(x,paint) else paint
    if(identical(key,"dataZoom"))for(keep in intersect("id",names(x)))painted[[keep]]<-x[[keep]]
    painted
  })
  if(!is.null(names(option[[key]])))patch[[key]]<-patch[[key]][[1L]]
 }
 if(length(option$series))patch$series<-lapply(seq_along(.vi_config_components(option$series)),function(i) {
  s<-.vi_config_components(option$series)[[i]]
  profile<-theme[[s$type]]
  paint<-profile[intersect(names(profile),c("lineStyle","itemStyle","areaStyle","labelLine","select","blur","emphasis"))]
  if(is.null(paint))paint<-list()
  if(identical(s$type,"flowGL"))paint$itemStyle<-list(color=if(length(theme$color))theme$color[[1L]] else ink,opacity=.85)
  if(identical(s$type,"map"))paint$label<-.vi_object_merge(face,list(backgroundColor=paper,padding=list(2,4),borderRadius=3))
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
  for(key in intersect(names(own),names(paint))) {
   base<-paint[[key]];value<-own[[key]]
   paint[key]<-list(if(is.list(base)&&is.list(value)) .vi_object_merge(base,value) else value)
  }
  paint
 })
 patch
}
