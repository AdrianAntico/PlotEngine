# Presentation payloads only. No scientific coordinates, identities or values change.
.vi_design_native_patch <- function(option,design,palette,fg,size) {
 out<-list();dark<-design$mode=="dark"
 colors<-if(length(palette))palette else if(is.character(option$color))option$color else c("#2563eb","#e07a2f")
 paper<-if(is.character(design$native$backgroundColor)&&length(design$native$backgroundColor)==1L&&nzchar(design$native$backgroundColor)) design$native$backgroundColor else if(isTRUE(dark)) "#0f172a" else "#ffffff"
 if(length(palette)&&!is.null(option$visualMap))out$visualMap<-lapply(.vi_config_components(option$visualMap),function(v){v$inRange$color<-colors;v$textStyle$color<-fg;v})
 ss<-.vi_config_components(option$series)
 out$series<-lapply(seq_along(ss),function(i){
  s<-ss[[i]];pseries<-list(type=s$type);col<-colors[[(i-1L)%%length(colors)+1L]]
  if(design$labels!="auto")pseries$label<-list(show=design$labels=="all",color=fg,fontSize=size)
  if(identical(s$type,"heatmap"))pseries$label<-.vi_object_merge(if(is.null(pseries$label))list() else pseries$label,list(color=vi_null(),textBorderWidth=0))
  if(identical(s$type,"bar")&&!identical(design$labels,"none"))pseries$labelLayout<-.vi_label_layout()
  if(identical(s$type,"graph"))pseries$labelLayout<-list(hideOverlap=TRUE)
  if(identical(s$type,"boxplot")) {
   pseries$itemStyle<-list(color=grDevices::adjustcolor(col, alpha.f=0.48), borderColor=col, borderWidth=1.5)
  } else if(identical(s$type,"custom")&&identical(s$name,"Supplied bin counts")) {
   pseries$itemStyle<-list(color=if(identical(design$fill,"gradient")).vi_bar_gradient(col) else col, borderColor=paper, borderWidth=1)
  } else if(length(palette)&&is.null(option$visualMap)&&s$type%in%c("bar","line","scatter","lines","scatter3D","line3D")) {
   pseries$itemStyle$color<-if(design$fill=="gradient"&&s$type=="bar").vi_bar_gradient(col) else col
   if(s$type%in%c("line","lines","line3D"))pseries$lineStyle$color<-col
  }
  if(identical(s$type,"pie")) {
   if(is.null(pseries$itemStyle))pseries$itemStyle<-list()
   pseries$itemStyle$borderColor<-paper
   if(is.null(pseries$label))pseries$label<-list()
   pseries$label$color<-fg
  }
  if(identical(s$type,"scatter")&&identical(s$name,"Supplied outliers")) {
   if(is.null(pseries$itemStyle)) pseries$itemStyle<-list()
   pseries$itemStyle$borderColor<-paper
   if(is.null(pseries$itemStyle$borderWidth)) pseries$itemStyle$borderWidth<-1
  }
  if(identical(s$type,"bar")&&design$style%in%c("scientific","minimal")){
   if(is.null(pseries$itemStyle))pseries$itemStyle<-list()
   pseries$itemStyle$borderRadius<-c(0,0,0,0)
  }
  if(!is.null(s$itemPayload)&&startsWith(s$id,"vi-scene-")) {
   font<-paste0("600 ",size,"px ",if(is.null(design$font_family))"system-ui, sans-serif" else design$font_family)
   p<-s$itemPayload;p$font<-font;p$labelShow<-design$labels!="none"
   if(s$id=="vi-scene-nodes") {
    fills<-vapply(s$data,function(r){col<-r$itemStyle$color;if(is.character(col)&&length(col)==1L&&!is.na(col))col else ""}, "")
    distinct<-length(unique(fills[nzchar(fills)]))>1L
    if(!distinct) {
     painted<-if(length(palette))colors[[1L]] else if(dark)"#38bdf8" else if(length(fills)&&nzchar(fills[[1L]]))fills[[1L]] else p$fill
     if(is.list(painted)&&!is.null(painted$colorStops))painted<-utils::tail(painted$colorStops,1L)[[1L]]$color
     p$label<-if(is.character(painted)).vi_ink_on(painted) else if(dark)"#0f172a" else "#ffffff"
     p$fill<-painted
     if(design$fill=="gradient"&&is.character(p$fill))p$fill<-.vi_bar_gradient(p$fill)
     pseries$data<-lapply(s$data,function(r){r$itemStyle$color<-if(is.list(p$fill))painted else p$fill;r$itemStyle$fill<-r$itemStyle$color;r$itemStyle$stroke<-if(dark)"#7dd3fc" else "#164e63";r$viLabelInk<-p$label;r})
    } else {
     pseries$data<-lapply(s$data,function(r){r$viLabelInk<-.vi_ink_on(r$itemStyle$color);r})
    }
   }
   if(s$id=="vi-scene-edges"){p$color<-if(dark)"#cbd5e1" else "#52657a";p$label<-fg;p$background<-if(dark)"#0f172a" else "#ffffff";pseries$data<-lapply(s$data,function(r){r$itemStyle$color<-p$color;r$itemStyle$stroke<-p$color;r})}
   if(s$id=="vi-scene-groups"){p$fill<-if(dark)"rgba(56,189,248,0.10)" else "rgba(37,99,235,0.06)";p$stroke<-"#94a3b8";p$label<-fg;pseries$data<-lapply(s$data,function(r){r$itemStyle$fill<-p$fill;r$itemStyle$color<-p$fill;r$itemStyle$stroke<-p$stroke;r})}
   if(s$id=="vi-scene-notes")p$color<-fg
   pseries$itemPayload<-p
  }
  pseries
 })
 if(length(palette)&&any(vapply(ss,function(s) identical(s$type,"pie"),logical(1)))) out$color<-as.list(unname(colors))
 out
}
