# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Execute the documented R cards using the installed public package.
# Rscript --vanilla run.R NEW_OUTPUT [case_id ...]
library(PlotEngine)
library(data.table)
args<-commandArgs(TRUE);out<-args[[1]];selected<-args[-1]
if(dir.exists(out))stop("Use a fresh output directory")
dir.create(out,recursive=TRUE)
file_arg<-grep("^--file=",commandArgs(),value=TRUE)
here<-dirname(normalizePath(sub("^--file=","",file_arg[[1]]),winslash="/"))
raw<-jsonlite::fromJSON(file.path(here,"fixtures.json"),simplifyVector=FALSE)
native<-jsonlite::fromJSON(file.path(here,"native.json"),simplifyVector=FALSE)
env<-new.env(parent=.GlobalEnv);for(n in names(raw))env[[n]]<-as.data.table(lapply(raw[[n]],unlist));env$native<-native
cases<-jsonlite::fromJSON(file.path(here,"cases.json"),simplifyVector=FALSE)$cases
option<-function(chart){
 if(inherits(chart,"vi_visualization"))return(vi_render(chart)$x$option)
 if(inherits(chart,"htmlwidget"))return(chart$x$option)
 if(inherits(chart,"vi_chart"))return(vi_render(chart)$x$option)
 if(inherits(chart,"vi_board"))return(list(children=lapply(chart$panels,function(p)option(p$widget))))
 NULL
}
numbers<-function(x){if(is.numeric(x))return(as.numeric(x));if(is.list(x))return(unlist(lapply(x,numbers),use.names=FALSE));numeric()}
clean<-function(x){if(inherits(x,c("JS_EVAL","JS_Function")))return(as.character(x));if(is.list(x))return(lapply(x,clean));x}
receipts<-list()
for(case in cases){
 if(is.null(case$r)||length(selected)&&!case$id%in%selected)next
 target<-file.path(out,case$id);dir.create(target);start<-proc.time()[[3]]
 rec<-tryCatch({
  chart<-eval(parse(text=case$r),env);vi_save(chart,file.path(target,"chart.rds"));vi_save(chart,file.path(target,"chart.html"))
  reopened<-vi_open(file.path(target,"chart.rds"));a<-option(chart);b<-option(reopened)
  stopifnot(isTRUE(all.equal(numbers(a),numbers(b),tolerance=0)))
  jsonlite::write_json(clean(a),file.path(target,"option.json"),auto_unbox=TRUE,digits=17,use_signif=TRUE,null="null",pretty=TRUE)
  list(id=case$id,status="PASS",seconds=unname(proc.time()[[3]]-start),code=case$r,option_numbers_equal=TRUE)
 },error=function(e)list(id=case$id,status="FAIL",seconds=unname(proc.time()[[3]]-start),code=case$r,error=conditionMessage(e)))
 jsonlite::write_json(rec,file.path(target,"receipt.json"),auto_unbox=TRUE,pretty=TRUE);receipts[[length(receipts)+1L]]<-rec;cat(case$id,rec$status,"\n")
}
jsonlite::write_json(receipts,file.path(out,"RECEIPTS.json"),auto_unbox=TRUE,pretty=TRUE)
if(any(vapply(receipts,function(r)r$status=="FAIL",logical(1))))quit(status=1)
