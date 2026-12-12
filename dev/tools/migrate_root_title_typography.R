# Development migration only: no runtime aliases or alternate option compiler.
library(jsonlite)
a<-commandArgs(TRUE)
s<-read_json(a[[2]],simplifyVector=FALSE)
flat<-setdiff(names(s$nodes$TitleTextStyleOption$keys),names(s$nodes$TitleOption$keys))
roots<-c(names(s$public_api$interface$operations),"option","OptionParams","options","OptionsParams","baseOption","BaseOptionParams")
call_name<-function(fun) {
 if(is.symbol(fun))return(as.character(fun))
 if(is.call(fun)&&identical(fun[[1L]],as.name("::"))&&identical(fun[[2L]],as.name("PlotEngine")))return(as.character(fun[[3L]]))
 NULL
}
files<-list.files(a[[1]],pattern="[.]R$",full.names=TRUE,recursive=TRUE)
report<-list()
for(path in files) {
 lines<-readLines(path,warn=FALSE,encoding="UTF-8");text<-paste(lines,collapse="\n");starts<-c(0L,cumsum(nchar(lines,type="chars")+1L))
 pd<-getParseData(parse(text=text,keep.source=TRUE));edits<-list()
 children<-split(pd,pd$parent)
 is_call<-function(id)any(children[[as.character(id)]]$text=="(")
 piece<-function(row)substr(text,starts[[row$line1]]+row$col1,starts[[row$line2]]+row$col2)
 candidates<-pd[pd$token=="SYMBOL_FUNCTION_CALL"&pd$text%in%c("TitleParams","title"),,drop=FALSE]
 for(j in seq_len(nrow(candidates))) {
  id<-candidates$parent[[j]]
  while(id!=0L&&!is_call(id))id<-pd$parent[match(id,pd$id)]
  if(id==0L)next
  row<-pd[match(id,pd$id),,drop=FALSE];value<-parse(text=piece(row),keep.source=FALSE)[[1L]]
  values<-as.list(value)[-1L];chosen<-which(names(values)%in%flat)
  if(!length(chosen))next
  parent<-row$parent;owner<-NULL
  while(parent!=0L) {
   if(is_call(parent)) {
    outer<-parse(text=piece(pd[match(parent,pd$id),,drop=FALSE]),keep.source=FALSE)[[1L]]
    owner<-call_name(outer[[1L]])
    if(!is.null(owner)&&!owner%in%c("list","c"))break
   }
   parent<-pd$parent[match(parent,pd$id)]
  }
  if(is.null(owner)||!owner%in%roots)next
  ownname<-call_name(value[[1L]]);field<-if(identical(ownname,"title"))"textStyle"else"TextStyleParams"
  nested<-values[[field]];moved<-values[chosen];kept<-values[-chosen]
  if(!is.null(nested)) {
   if(!is.call(nested)||any(names(moved)%in%names(as.list(nested)[-1L])))stop("Opaque or conflicting title typography: ",path)
   nested<-as.call(c(as.list(nested),moved))
  }else {
   fun<-if(is.call(value[[1L]]))as.call(list(as.name("::"),as.name("PlotEngine"),as.name(field)))else as.name(field)
   nested<-as.call(c(list(fun),moved))
  }
  kept[field]<-list(nested);value<-as.call(c(list(value[[1L]]),kept))
  edits[[length(edits)+1L]]<-list(start=starts[[row$line1]]+row$col1,end=starts[[row$line2]]+row$col2,value=paste(deparse(value,width.cutoff=100L),collapse="\n"))
 }
 if(length(edits)) {
  for(edit in edits[order(vapply(edits,function(e)e$start,integer(1)),decreasing=TRUE)])text<-paste0(substr(text,1L,edit$start-1L),edit$value,substring(text,edit$end+1L))
  parse(text=text,keep.source=FALSE)
  writeLines(enc2utf8(text),path,useBytes=TRUE)
 }
 report[[length(report)+1L]]<-list(file=path,root_typography_edits=length(edits))
}
write_json(report,a[[3]],pretty=TRUE,auto_unbox=TRUE)
cat("Root typography R:",sum(vapply(report,function(r)r$root_typography_edits,integer(1))),"calls\n")
