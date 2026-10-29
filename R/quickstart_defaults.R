.vi_quickstart_defaults <- function(option,rows,zoom=NULL) {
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
 patch<-list(tooltip=list(confine=TRUE,borderWidth=0,padding=vi_array(c(12,16))),toolbox=list(show=TRUE,right=18,top=48,itemSize=15,feature=list(saveAsImage=list(title="Save image",pixelRatio=2))))
 if(dense&&!identical(zoom,FALSE)) {
  patch$dataZoom<-list(list(type="inside",filterMode="none",xAxisIndex=0L),list(type="slider",filterMode="none",xAxisIndex=0L,height=22,bottom=12))
  patch$grid<-list(bottom=96)
  patch$toolbox$feature$dataZoom<-list(title=list(zoom="Select range",back="Previous range"),yAxisIndex="none")
 }
 patch$series<-lapply(ss,function(s){
  z<-list(type=s$type)
  if(s$type%in%c("line","scatter"))z$emphasis<-list(focus=if(length(ss)>1L)"series" else "self")
  if(s$type=="line") {z$showSymbol<-!dense;z$symbolSize<-7;z$emphasis$lineStyle<-list(width=4)}
  if(s$type=="bar") {z$barMaxWidth<-52;z$emphasis<-list(focus=if(length(ss)>1L)"series" else "self",itemStyle=list(shadowBlur=12,shadowColor="rgba(20,40,70,0.18)"))}
  z
 })
 patch
}
