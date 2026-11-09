# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(PlotEngine)
inputs <- list(heatmap=data.table::data.table(x=c("A","B"),y=c("row","row"),value=c(0,7)),
 histogram=data.table::data.table(lower=c(0,1),upper=c(1,3),count=c(2,5)))
before <- data.table::copy(inputs)
queries <- c(heatmap="supplied heatmap cells",histogram="supplied histogram bins")
charts <- lapply(names(queries),function(n){
 card <- vi_discover(queries[[n]],limit=1,compact=TRUE,executable=TRUE,input_kind="table")[[1]]
 spec <- card$constructors[[1]]$minimal_spec
 vi_spec_render(spec,data=list(supplied=inputs[[n]]),render=FALSE)
})
names(charts) <- names(queries)
stopifnot(identical(inputs,before))
args <- commandArgs(trailingOnly=TRUE)
if(length(args)){dir.create(args[1],recursive=TRUE,showWarnings=FALSE);for(n in names(charts))vi_export(charts[[n]],file.path(args[1],n))}
invisible(charts)
