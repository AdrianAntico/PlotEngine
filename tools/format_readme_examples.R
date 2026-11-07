args<-commandArgs(TRUE)
library(jsonlite)
normalize<-function(x) {
 if(!is.call(x))return(x)
 if(identical(x[[1L]],as.name("::"))&&identical(x[[2L]],as.name("PlotEngine")))return(x[[3L]])
 for(i in seq_along(x))if(!identical(x[[i]],quote(expr=)))x[i]<-list(normalize(x[[i]]))
 if(identical(x[[1L]],as.name("paste0"))&&length(x)>1L&&all(vapply(as.list(x)[-1L],function(v)is.character(v)&&length(v)==1L,logical(1))))return(paste0(unlist(as.list(x)[-1L]),collapse=""))
 x
}
fmt<-function(x,indent=0L) {
 pad<-strrep(" ",indent);flat<-paste(deparse(x,width.cutoff=500L),collapse=" ")
 if(is.character(x)&&length(x)==1L&&nchar(pad)+nchar(flat)>76L) {
  starts<-seq.int(1L,nchar(x),by=54L);pieces<-substring(x,starts,pmin(nchar(x),starts+53L))
  return(paste0("paste0(\n",paste0(pad,"  ",vapply(pieces,function(v)encodeString(v,quote='"'),""),collapse=",\n"),"\n",pad,")"))
 }
 if(!is.call(x))return(flat)
 head<-as.character(x[[1L]])[[1L]]
 if(head%in%c("<-","="))return(paste0(fmt(x[[2L]],indent)," ",head," ",fmt(x[[3L]],indent)))
 if(head%in%c("{","function","for","while","if","$","[","[[","::","+","-","*","/",":","%in%","%>%","==","!","&&","||"))return(paste(deparse(x,width.cutoff=70L),collapse=paste0("\n",pad)))
 if(head%in%c("library","print","c","seq","seq_len","seq_along","rep","length","is.null")&&nchar(pad)+nchar(flat)<=72L)return(flat)
 values<-as.list(x)[-1L];names<-names(values)
 if(!length(values))return(flat)
 if(head=="c"&&is.null(names)&&all(vapply(values,function(v)is.atomic(v)&&length(v)==1L,logical(1)))) {
  rows<-character();row<-paste0(pad,"  ")
  for(i in seq_along(values)) {
   piece<-paste0(fmt(values[[i]],0L),if(i<length(values))", "else"")
   if(nchar(paste0(row,piece))>76L&&nzchar(trimws(row))){rows<-c(rows,trimws(row,which="right"));row<-paste0(pad,"  ")}
   row<-paste0(row,piece)
  }
  if(nzchar(trimws(row)))rows<-c(rows,trimws(row,which="right"))
  return(paste0("c(\n",paste(rows,collapse="\n"),"\n",pad,")"))
 }

 rendered<-vapply(seq_along(values),function(i)paste0(pad,"  ",if(!is.null(names)&&nzchar(names[[i]]))paste0(paste(deparse(as.name(names[[i]]),backtick=TRUE),collapse="")," = ")else"",fmt(values[[i]],indent+2L)),"")
 paste0(paste(deparse(x[[1L]]),collapse=""),"(\n",paste(rendered,collapse=",\n"),"\n",pad,")")
}
records<-read_json(file.path(args[[1L]],"MANIFEST.json"))$examples
files<-file.path(args[[1L]],basename(vapply(Filter(function(v)v$language=="r",records),`[[`,"","source")));receipts<-list()
for(file in files) {
 cat(basename(file),"\n")
 before<-parse(file=file,keep.source=FALSE);normalized<-as.expression(lapply(before,normalize))
 out<-paste(vapply(normalized,fmt,""),collapse="\n\n")
 after<-parse(text=out,keep.source=FALSE)
 stopifnot(identical(as.expression(lapply(after,normalize)),normalized))
 original<-parse(file=file.path(args[[3L]],basename(file)),keep.source=TRUE)
 comments<-getParseData(original);comments<-comments$text[comments$token=="COMMENT"]
 if(length(comments))out<-paste(paste(comments,collapse="\n"),out,sep="\n\n")
 writeLines(enc2utf8(out),file,useBytes=TRUE)
 receipts[[length(receipts)+1L]]<-list(source=basename(file),parsed_semantics_equal=TRUE)
}
write_json(receipts,args[[2L]],pretty=TRUE,auto_unbox=TRUE)
