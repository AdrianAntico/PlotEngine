# Adapt already-owned widget packets, never construct another rendering model.
.vi_controls_from_widget <- function(w) {
 out<-vi_controls()
 keys<-c(renderer="renderer",theme="theme",on="on",register_theme="registerTheme",init="init",group="group",connect="connect",update="update",replace_merge="replaceMerge",register_series="registerSeries",register_maps="registerMaps")
 for(n in names(keys))if(keys[[n]]%in%names(w))out[n]<-list(w[[keys[[n]]]])
 out
}
.vi_wire_read <- function(wire) {
 envelope<-jsonlite::fromJSON(wire,simplifyVector=FALSE)
 restore<-function(x,parts) {
  if(!length(parts)){js<-htmlwidgets::JS(x);attr(js,"vi_authorized")<-TRUE;return(js)}
  key<-gsub("\\.",".",parts[[1L]],fixed=TRUE)
  at<-if(key%in%names(x))key else if(grepl("^[0-9]+$",key))as.integer(key)+1L else key
  x[at]<-list(restore(x[[at]],parts[-1L]));x
 }
 for(path in unlist(envelope$evals,use.names=FALSE))envelope$x<-restore(envelope$x,strsplit(path,"(?<!\\\\)\\.",perl=TRUE)[[1L]])
 envelope$x
}
.vi_widget_transform <- function(widget,fn) {
 recipe<-attr(widget,"vi_evolution_recipe")
 if(!is.null(recipe)&&!is.null(recipe$chart)) {
  recipe$chart<-fn(recipe$chart);attr(widget,"vi_evolution_recipe")<-recipe
 }
 apply<-function(payload) {
  chart<-vi_chart(payload$option,controls=.vi_controls_from_widget(payload$controls))
  chart$presentation_native<-attr(payload,"vi_presentation_native")
  styled<-fn(chart)
  payload$option<-styled$option;payload$controls<-vi_controls_for_widget(styled$controls)
  attr(payload,"vi_presentation_native")<-styled$presentation_native
  payload
 }
 initial<-apply(.vi_message_widget(widget,NULL))
 attr(widget,"vi_message_callbacks")<-.vi_message_callbacks(initial)
 fast<-.vi_style_widget(widget,initial);if(!is.null(fast))return(fast)
 for(i in seq_along(widget$jsHooks$render)) {
  hook<-widget$jsHooks$render[[i]]
  if(!is.null(hook$data$wire)&&identical(hook$code,"function(el,x,data){PlotEngine.registerFrames(el,data.wire,x);}")) {
   message<-.vi_wire_read(hook$data$wire);spec<-message$spec
   overlays<-Filter(function(h)identical(h$code,.vi_style_hook),widget$jsHooks$render)
   if(length(overlays))for(j in seq_along(spec$frames))if(!is.null(spec$frames[[j]]$widget))spec$frames[[j]]$widget$option<-.vi_style_apply_r(spec$frames[[j]]$widget$option,attr(overlays[[1]],"vi_style_ops"))
   intent<-attr(hook,"vi_frame_presentation");next_intent<-vector("list",length(spec$frames))
   for(j in seq_along(spec$frames))if(!is.null(spec$frames[[j]]$widget)) {
    payload<-spec$frames[[j]]$widget
    if(length(intent)>=j)attr(payload,"vi_presentation_native")<-intent[[j]]
    if(is.null(payload$controls))payload$controls<-spec$controls
    if(length(overlays)){for(n in names(attr(overlays[[1]],"vi_style_controls")))payload$controls[n]<-attr(overlays[[1]],"vi_style_controls")[n];attr(payload,"vi_presentation_native")<-attr(overlays[[1]],"vi_style_intent")}
    spec$frames[[j]]$widget<-apply(payload)
    next_intent[j]<-list(attr(spec$frames[[j]]$widget,"vi_presentation_native"))
   }
   # Each frame owns its styled controls; do not leave an old shared fallback.
   spec$controls<-NULL;message$spec<-spec
   hook$data$wire<-.vi_live_wire(message);attr(hook,"vi_frame_presentation")<-next_intent;widget$jsHooks$render[[i]]<-hook
  }
 }
 widget$jsHooks$render<-Filter(function(h)!identical(h$code,.vi_style_hook),widget$jsHooks$render)
 widget$x<-initial
 widget
}

.vi_chart_presentation_intent <- function(chart) {
 if(!inherits(chart,"vi_visualization"))return(chart$presentation_native)
 config<-chart$specification$configuration
 out<-chart$specification[["design_base_native"]]
 if(is.null(out))out<-config$native
 if(is.null(out))out<-list()
 if(!is.null(config$palette))out$color<-config$palette
 if(!is.null(config$font_size)) {
  out$textStyle$fontSize<-config$font_size
  for(key in c("xAxis","yAxis"))if(is.null(out[[key]]))out[[key]]<-list(axisLabel=list(fontSize=config$font_size),nameTextStyle=list(fontSize=config$font_size))
 }
 out
}
