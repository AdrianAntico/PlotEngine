# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

.libPaths(c("C:/Users/Bizon/Documents/Codex/2026-10-23/task-3/transition-views/library-final",.libPaths()))
library(PlotEngine)
w<-vi_render(vi_chart(list(animation=FALSE,dataset=list(dimensions=list("a","b","c","d"),
 source=list(a=c(1,2),b=c(NA_real_,3),c=c(5,4),d=c(6,5))),
 parallel=list(left=80,right=80,top=80,bottom=50),parallelAxis=lapply(0:3,function(i)list(dim=i,name=letters[i+1])),
 series=list(list(type="parallel",encode=list(dim0="a",dim1="b",dim2="c",dim3="d"),connectNulls=FALSE)))),elementId="parallel",width=900,height=500)
htmlwidgets::saveWidget(w,"C:/Users/Bizon/Documents/Codex/2026-10-23/task-3/parameter-ensemble/output/missing.html",selfcontained=FALSE)
