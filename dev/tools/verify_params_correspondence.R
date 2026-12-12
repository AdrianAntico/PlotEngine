library(jsonlite)
a<-commandArgs(TRUE)
s<-read_json(file.path(a[[1]],"inst/schema/echarts-option-6.1.0.json"),simplifyVector=FALSE)$public_api$interface
reverse<-setNames(names(s$constructors),paste0(toupper(substr(names(s$constructors),1L,1L)),substring(names(s$constructors),2L),"Params"))
native_schema<-read_json(file.path(a[[1]],"inst/schema/echarts-option-6.1.0.json"))
flat<-setdiff(names(native_schema$nodes$TitleTextStyleOption$keys),names(native_schema$nodes$TitleOption$keys))
canonical<-function(x,context=NULL) {
 if(is.symbol(x)) {
  key<-as.character(x);if(key%in%names(reverse))return(as.name(reverse[[key]]))
  return(x)
 }
 if(is.expression(x))return(as.expression(lapply(x,canonical)))
 if(!is.call(x))return(x)
 fun<-x[[1L]]
 if(is.call(fun)&&identical(fun[[1L]],as.name("::"))&&identical(fun[[2L]],as.name("PlotEngine"))) {
  key<-as.character(fun[[3L]])
  native<-if(key%in%names(reverse))reverse[[key]]else key
  if(native%in%names(s$constructors))x[[1L]]<-as.name(native)
 }else if(is.symbol(fun)) {
  key<-as.character(fun);native<-if(key%in%names(reverse))reverse[[key]]else key
  if(key%in%names(reverse))x[[1L]]<-as.name(native)
 }else native<-NULL
 if(!is.null(native)) {
  fields<-s$constructors[[native]];if(is.null(fields))fields<-s$operations[[native]]
  ns<-names(x)
  if(length(ns))for(i in seq.int(2L,length(x))) {
   field<-fields[[ns[[i]]]]
   if(!is.null(field))ns[[i]]<-field$native
   if(native%in%names(s$operations)&&identical(ns[[i]],"title")&&is.character(x[[i]])&&length(x[[i]])==1L)x[[i]]<-call("title",text=x[[i]])
  }
  if(length(ns))names(x)<-ns
 }
 if(identical(native,"title")&&!identical(context,"series")) {
  args<-as.list(x)[-1L];selected<-which(names(args)%in%flat)
  if(length(selected)) {
   moved<-args[selected];args<-args[-selected]
   child<-args$textStyle
   if(is.null(child))child<-as.call(c(list(as.name("textStyle")),moved))else {
    if(!is.call(child)||any(names(moved)%in%names(as.list(child)[-1L])))stop("Ambiguous canonical title")
    child<-as.call(c(as.list(child),moved))
   }
   args["textStyle"]<-list(child);x<-as.call(c(list(x[[1L]]),args))
  }
 }
 values<-as.list(x)
 as.call(c(list(canonical(values[[1L]])),lapply(values[-1L],function(value)canonical(value,native))))
}
m<-read_json(file.path(a[[1]],"inst/examples/plotengine/readme/MANIFEST.json"))
rows<-lapply(Filter(function(v)identical(v$language,"r"),m$examples),function(item) {
 prior<-parse(file.path(a[[2]],basename(item$source)),keep.source=FALSE,encoding="UTF-8")
 after<-parse(file.path(a[[1]],item$source),keep.source=FALSE,encoding="UTF-8")
 left<-canonical(prior);right<-canonical(after)
 list(source=item$source,authored_ast_equal_after_native_name_normalization=identical(left,right),prior_native_ast_sha256=digest::digest(left,algo="sha256"),current_native_ast_sha256=digest::digest(right,algo="sha256"))
})
write_json(rows,a[[3]],auto_unbox=TRUE,pretty=TRUE)
cat("AST equivalent",sum(vapply(rows,function(r)r$authored_ast_equal_after_native_name_normalization,logical(1))),"of",length(rows),"\n")
