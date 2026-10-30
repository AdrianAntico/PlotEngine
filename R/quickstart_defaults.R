.vi_quickstart_defaults <- function(option,rows,zoom=NULL,native=list(),legend_auto=TRUE,quiet=FALSE,legend_bottom=FALSE,paper=NULL) {
 if(!length(option$xAxis)||!length(option$yAxis))return(list())
 ss<-.vi_config_components(option$series);cart<-vapply(ss,function(s)s$type%in%c("bar","line","scatter"),logical(1))
 if(!any(cart))return(list())
 # Grouped sources already exist in the compiled option: inspect lengths only.
 if(length(option$dataset)) {
  datasets<-.vi_config_components(option$dataset)
  counts<-vapply(datasets,function(d){z<-d$source;if(is.list(z)&&length(z)&&!is.null(names(z)))length(z[[1L]]) else if(is.matrix(z))nrow(z) else rows},numeric(1))
  if(length(counts))rows<-max(counts)
 }
 if(!length(option$dataset)&&length(ss)&&all(vapply(ss,function(s)!is.null(s$data),logical(1))))rows<-max(vapply(ss,function(s)length(s$data),integer(1)))
 dense<-rows>240L&&any(vapply(ss,function(s)identical(s$type,"line"),logical(1)))
 pure_scatter<-length(ss)&&all(vapply(ss,function(s)identical(s$type,"scatter"),logical(1)))
 if(!is.character(paper)||length(paper)!=1L||is.na(paper)||!nzchar(paper))paper<-"#ffffff"
 patch<-list(tooltip=list(confine=TRUE,borderWidth=0,padding=vi_array(c(12,16))),toolbox=list(show=TRUE,right=20,top=18,itemSize=15,feature=list(saveAsImage=list(title="Save image",pixelRatio=2))))
 if(pure_scatter&&is.null(native$tooltip$axisPointer))patch$tooltip$axisPointer<-list(type="cross")
 if(dense&&!identical(zoom,FALSE)) {
  patch$dataZoom<-list(list(type="inside",filterMode="none",xAxisIndex=0L),list(type="slider",filterMode="none",xAxisIndex=0L,height=22,bottom=12))
  patch$grid<-list(bottom=96)
  if(legend_auto&&is.null(native$legend))patch$legend<-list(top="auto",bottom=50)
  patch$toolbox$feature$dataZoom<-list(title=list(zoom="Select range",back="Previous range"),yAxisIndex="none")
 }
 patch$series<-lapply(ss,function(s){
  z<-list(type=s$type)
  if(s$type%in%c("line","scatter"))z$emphasis<-list(focus=if(length(ss)>1L)"series" else "self")
  if(s$type=="line") {xa<-.vi_config_components(option$xAxis);category<-length(xa)&&identical(xa[[1]]$type,"category");z$showSymbol<-if(!is.null(s$areaStyle))FALSE else !is.null(s$viKeyDimension)||rows<=48L;if(category)z$showAllSymbol<-"auto";z$symbolSize<-7;z$emphasis$lineStyle<-list(width=4)}
  if(identical(s$type,"scatter")) {
   if(is.null(s$itemStyle$borderWidth))z$itemStyle$borderWidth<-1
   if(is.null(s$itemStyle$borderColor))z$itemStyle$borderColor<-paper
   # ECharts paints an unset scatter opacity at 0.8. Small pure scatters stay solid.
   if(pure_scatter&&is.null(s$itemStyle$opacity))z$itemStyle$opacity<-if(rows>48L)0.8 else 1
   z$emphasis$scale<-1.45
   z$emphasis$itemStyle$borderWidth<-1.5
   if(is.null(s$labelLayout))z$labelLayout<-list(hideOverlap=TRUE)
  }
  if(s$type=="bar") {z$barMaxWidth<-52;z$emphasis<-list(focus=if(length(ss)>1L)"series" else "self",itemStyle=list(shadowBlur=12,shadowColor="rgba(20,40,70,0.18)"))}
  z
 })
 if(pure_scatter)for(key in c("xAxis","yAxis")) {
  parts<-.vi_config_components(option[[key]])
  if(length(parts)==1L&&identical(parts[[1L]]$type,"value")&&is.null(parts[[1L]]$scale)&&is.null(parts[[1L]]$min)&&is.null(parts[[1L]]$max))patch[[key]]<-list(scale=TRUE)
 }
 # Native media queries are presentation only and explicitly reversible.
 if(!quiet&&is.null(native$media)&&is.null(zoom)&&is.null(native$dataZoom)&&any(vapply(ss,function(s)s$type%in%c("line","bar"),logical(1)))) {
  spacing<-if(any(vapply(ss,function(s)identical(s$type,"bar"),logical(1))))24 else 4
  threshold<-rows*spacing+140
  if(threshold>280+spacing) {
   xa<-.vi_config_components(option$xAxis);ya<-.vi_config_components(option$yAxis)
   horizontal<-length(xa)&&length(ya)&&identical(xa[[1]]$type,"value")&&identical(ya[[1]]$type,"category")
   axis<-if(horizontal)"yAxisIndex" else "xAxisIndex"
   zi<-list(id="vi-adaptive-inside",type="inside",filterMode="none",disabled=TRUE);zi[[axis]]<-0L
   zs<-list(id="vi-adaptive-slider",type="slider",filterMode="none",disabled=TRUE,show=FALSE,height=22,bottom=12);zs[[axis]]<-0L
   patch$dataZoom<-list(zi,zs);media<-list()
   for(active in c(TRUE,FALSE)) {
    z1<-zi;z2<-zs;z1$disabled<-z2$disabled<-!active;z2$show<-active;p<-list(dataZoom=list(z1,z2))
    grids<-.vi_config_components(option$grid);ng<-.vi_config_components(native$grid)
    if(!length(ng)||is.null(ng[[1]]$bottom))p$grid<-list(bottom=if(active)96 else if(length(grids)&&!is.null(grids[[1]]$bottom))grids[[1]]$bottom else 65)
    legends<-.vi_config_components(option$legend)
    if(legend_auto&&is.null(native$legend))p$legend<-list(bottom=if(active)50 else if(legend_bottom)12 else if(length(legends)&&!is.null(legends[[1]]$bottom))legends[[1]]$bottom else 12,top=if(active||legend_bottom)"auto" else if(length(legends)&&!is.null(legends[[1]]$top))legends[[1]]$top else "auto")
    if(is.null(native$toolbox$feature$dataZoom)){p$toolbox$feature$dataZoom<-list(show=active,title=list(zoom="Select range",back="Previous range"));p$toolbox$feature$dataZoom[[if(horizontal)"xAxisIndex" else "yAxisIndex"]]<-"none"}
    media[[length(media)+1L]]<-list(query=if(active)list(maxWidth=threshold) else list(minWidth=threshold+1),option=p)
   }
   patch$media<-c(option$media,media)
  }
 }
 patch
}
