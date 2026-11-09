# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(PlotEngine)
args<-commandArgs(TRUE)
d<-data.table::data.table(x=LETTERS[1:4],y=as.numeric(1:4))
leaf<-Bars(data=d,x="x",y="y",theme="nocturne")
sample<-function(fn,batch=1L){
 median(replicate(5,{start<-proc.time()[["elapsed"]];for(i in seq_len(batch))fn();(proc.time()[["elapsed"]]-start)/batch}))
}
rows<-lapply(c(4L,16L,64L),function(n){
 make<-function()do.call(Display,c(rep(list(leaf),n),list(columns=4)))
 w<-make()
 target<-function()vi_edit_view(w,view=paste0("view_",n),title="Reviewed")
 edited<-target()
 for(i in seq_len(n-1L))stopifnot(identical(w$panels[[i]],edited$panels[[i]]))
 list(charts=n,construction_median_seconds=sample(make),
 retained_relayout_median_seconds=sample(function()vi_relayout(w,columns=2),100L),
 retained_target_edit_median_seconds=sample(target))
})
jsonlite::write_json(list(samples_per_operation=5L,scope="Warm local R4.5.2 construction/retained edits; relayout uses100-operation batches to exceed timer granularity; not native paint or peak memory",measurements=rows),args[1],auto_unbox=TRUE,pretty=TRUE,digits=17)
