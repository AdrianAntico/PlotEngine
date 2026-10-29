# Native ECharts paths, using the configuration owner's existing parser.
vi_options <- function(...) {
 values<-list(...);nms<-names(values)
 if(!length(values))return(list())
 if(is.null(nms)||any(!nzchar(nms))||anyDuplicated(nms))stop("VI_OPTIONS: use unique named native paths",call.=FALSE)
 for(a in nms)for(b in setdiff(nms,a))if(startsWith(b,paste0(a,"."))||startsWith(b,paste0(a,"[")))stop("VI_OPTIONS: overlapping native paths",call.=FALSE)
 put<-function(node,steps,value) {
  step<-steps[[1]];key<-step$key
  if(key%in%c("__proto__","constructor","prototype"))stop("VI_OPTIONS: unsafe key",call.=FALSE)
  if(is.null(node))node<-stats::setNames(list(),character())
  if(is.na(step$index))node[key]<-list(if(length(steps)==1L)value else put(node[[key]],steps[-1L],value)) else {
   array<-node[[key]];if(is.null(array))array<-list();at<-step$index+1L
   while(length(array)<at)array[[length(array)+1L]]<-stats::setNames(list(),character())
   array[at]<-list(if(length(steps)==1L)value else put(array[[at]],steps[-1L],value));node[key]<-list(array)
  }
  node
 }
 out<-stats::setNames(list(),character())
 for(n in nms)out<-put(out,.vi_cfg_parse_path(n),values[[n]])
 out
}
