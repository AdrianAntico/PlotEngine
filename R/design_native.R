# Presentation payloads only. No scientific coordinates, identities or values change.
.vi_design_native_patch <- function(option,design,palette,fg,size) {
 out<-list();dark<-design$mode=="dark"
 colors<-if(length(palette))palette else if(is.character(option$color))option$color else c("#2563eb","#e07a2f")
 if(length(palette)&&!is.null(option$visualMap))out$visualMap<-lapply(.vi_config_components(option$visualMap),function(v){v$inRange$color<-colors;v$textStyle$color<-fg;v})
 ss<-.vi_config_components(option$series)
 out$series<-lapply(seq_along(ss),function(i){
  s<-ss[[i]];pseries<-list(type=s$type);col<-colors[[(i-1L)%%length(colors)+1L]]
  if(design$labels!="auto")pseries$label<-list(show=design$labels=="all",color=fg,fontSize=size)
  if(length(palette)&&is.null(option$visualMap)&&s$type%in%c("bar","line","scatter","lines","boxplot","scatter3D","line3D")) {
   pseries$itemStyle$color<-if(design$fill=="gradient"&&s$type=="bar").vi_bar_gradient(col) else col
   if(s$type%in%c("line","lines","line3D"))pseries$lineStyle$color<-col
  }
  if(!is.null(s$itemPayload)&&startsWith(s$id,"vi-scene-")) {
   font<-paste0("600 ",size,"px ",if(is.null(design$font_family))"system-ui, sans-serif" else design$font_family)
   p<-s$itemPayload;p$font<-font;p$labelShow<-design$labels!="none"
   if(s$id=="vi-scene-nodes") {
    p$fill<-if(length(palette))colors[[1]] else if(dark)"#38bdf8" else p$fill;p$label<-if(dark)"#0f172a" else "#ffffff"
    if(is.list(p$fill)&&!is.null(p$fill$colorStops))p$fill<-utils::tail(p$fill$colorStops,1L)[[1L]]$color
    if(design$fill=="gradient")p$fill<-.vi_bar_gradient(p$fill)
    pseries$data<-lapply(s$data,function(r){r$itemStyle$color<-p$fill;r$itemStyle$fill<-p$fill;r$itemStyle$stroke<-if(dark)"#7dd3fc" else "#164e63";r})
   }
   if(s$id=="vi-scene-edges"){p$color<-if(dark)"#cbd5e1" else "#52657a";p$label<-fg;p$background<-if(dark)"#0f172a" else "#ffffff";pseries$data<-lapply(s$data,function(r){r$itemStyle$color<-p$color;r$itemStyle$stroke<-p$color;r})}
   if(s$id=="vi-scene-groups"){p$fill<-if(dark)"rgba(56,189,248,0.10)" else "rgba(37,99,235,0.06)";p$stroke<-if(dark)"#64748b" else "#94a3b8";p$label<-fg;pseries$data<-lapply(s$data,function(r){r$itemStyle$fill<-p$fill;r$itemStyle$color<-p$fill;r$itemStyle$stroke<-p$stroke;r})}
   if(s$id=="vi-scene-notes")p$color<-fg
   pseries$itemPayload<-p
  }
  pseries
 })
 out
}
