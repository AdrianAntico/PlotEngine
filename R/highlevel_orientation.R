# A display-coordinate adapter: supplied data, identities and values stay unchanged.
.vi_orient_option <- function(option,orientation=NULL,native=list()) {
 if(is.null(orientation)||orientation=="vertical")return(option)
 series<-.vi_config_components(option$series)
 if(any(!vapply(series,function(s)s$type%in%c("bar","line","scatter"),logical(1))))stop("VI_ORIENTATION: horizontal orientation supports Cartesian bar/line/scatter layers",call.=FALSE)
 category<-option$xAxis;option$xAxis<-option$yAxis;option$yAxis<-category
 option$xAxis<-lapply(.vi_config_components(option$xAxis),function(a){if(!is.null(a$position))a$position<-if(a$position=="right")"top" else "bottom";a})
 option$yAxis<-lapply(.vi_config_components(option$yAxis),function(a){a$position<-"left";a})
 for(i in seq_along(series)) {
  s<-series[[i]]
  xa<-s$xAxisIndex;ya<-s$yAxisIndex;s$xAxisIndex<-if(is.null(ya))0L else ya;s$yAxisIndex<-if(is.null(xa))0L else xa
  if(!is.null(s$encode)){x<-s$encode$x;s$encode$x<-s$encode$y;s$encode$y<-x}
  else if(length(s$data))s$data<-lapply(s$data,function(r){record<-is.list(r)&&!is.null(r$value);v<-if(record)r$value else r;if(length(v)>=2L)v[c(1L,2L)]<-v[c(2L,1L)];if(record){r$value<-v;r}else v})
  series[[i]]<-s
 }
 option$series<-series
 if(length(option$dataZoom))option$dataZoom<-lapply(.vi_config_components(option$dataZoom),function(z){
  x<-z$xAxisIndex;z$xAxisIndex<-if(is.null(z$yAxisIndex))list() else z$yAxisIndex;z$yAxisIndex<-if(is.null(x))0L else x;z$orient<-"vertical"
  if(identical(z$type,"slider")){z$left<-NULL;z$right<-2;z$top<-60;z$bottom<-50;z$height<-NULL;z$width<-18}
  z
 })
 if(length(native)) {
  after<-vi_resolve_config(defaults=option,user=native,allow_unknown=TRUE)$option
  .vi_config_mapping_check(option,after);option<-after
 }
 option
}
