# Native ECharts paths, using the configuration owner's existing parser.
vi_options <- function(...) {
 values<-list(...);nms<-names(values)
 if(!length(values))return(list())
 if(is.null(nms)||any(!nzchar(nms))||anyDuplicated(nms))stop("VI_OPTIONS: use unique named native paths",call.=FALSE)
 # Validate the existing parser's normalized paths before assembling any output.
 # Object and array representations cannot share a node in one native patch.
 paths<-lapply(nms,.vi_cfg_parse_path);containers<-list();leaves<-character()
 for(steps in paths) {
  tokens<-unlist(lapply(steps,function(step)c(paste0("k:",step$key),if(!is.na(step$index))paste0("i:",step$index))),use.names=FALSE)
  prefix<-"root"
  for(token in tokens) {
   kind<-if(startsWith(token,"i:"))"array" else "object"
   if(prefix%in%leaves)stop("VI_OPTIONS: overlapping native paths",call.=FALSE)
   if(!is.null(containers[[prefix]])&&!identical(containers[[prefix]],kind))stop("VI_OPTIONS: conflicting object/index native paths",call.=FALSE)
   containers[[prefix]]<-kind;prefix<-paste(prefix,token,sep="/")
  }
  if(prefix%in%leaves||!is.null(containers[[prefix]]))stop("VI_OPTIONS: overlapping native paths",call.=FALSE)
  leaves<-c(leaves,prefix)
 }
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
 for(i in seq_along(paths))out<-put(out,paths[[i]],values[[i]])
 out
}
