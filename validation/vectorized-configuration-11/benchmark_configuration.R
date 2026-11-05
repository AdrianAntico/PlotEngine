library(PlotEngine)
library(data.table)
args<-commandArgs(trailingOnly=TRUE);stopifnot(length(args)==1L);E<-normalizePath(args[[1]],mustWork=TRUE)
T<-paste('Series',seq_len(24));d<-data.table(x=c(1,2,3))
for(i in seq_along(T))data.table::set(d,j=T[[i]],value=c(i-1,i,i+1))
W<-as.numeric(1+(seq_along(T)-1)%%5)
create<-function()Lines(d,x='x',y=T)
vector<-function(c)Update(c,series=series(target=T,lineStyle=lineStyle(width=W)))
successive<-function(c){for(i in seq_along(T))c<-Update(c,series=series(target=T[[i]],lineStyle=lineStyle(width=W[[i]])));c}
c<-create();stopifnot(identical(PlotOption(vector(c)),PlotOption(successive(c))))
functions<-list(construction=create,retained_vector=function()vector(c),retained_successive=function()successive(c))
results<-lapply(names(functions),function(name){
 fn<-functions[[name]];times<-numeric(5)
 for(i in seq_along(times)){gc();times[[i]]<-system.time(value<-fn())[['elapsed']]}
 path<-file.path(E,paste0('R-allocation-',name,'.out'));Rprofmem(path);value<-fn();Rprofmem(NULL)
 lines<-readLines(path,warn=FALSE);bytes<-suppressWarnings(as.numeric(sub(' .*','',lines)));bytes<-bytes[is.finite(bytes)]
 list(name=name,samples_seconds=times,median_seconds=median(times),r_profile_allocated_bytes=sum(bytes),allocation_events=length(bytes))
})
jsonlite::write_json(list(series=24,rows=3,supplied_values=72,vector_successive_exact_native_equal=TRUE,measurements=results,scope='Five ordered workstation samples. Rprofmem allocation events are not peak RSS, browser or GPU memory.'),file.path(E,'CONFIGURATION-PERFORMANCE-R.json'),pretty=TRUE,auto_unbox=TRUE,digits=NA)
print(results)
