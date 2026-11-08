# Prepared observations; no scientific estimation.
library(PlotEngine)
library(data.table)
out<-commandArgs(trailingOnly=TRUE)[[1L]]
dir.create(out,recursive=TRUE,showWarnings=FALSE)
for (dims in list(c(4,7),c(150,7),c(150,200))) {
 rows<-dims[[1]];cols<-dims[[2]]
 d<-data.table(column=rep(sprintf("C%03d",0:(cols-1)),rows),row=rep(sprintf("R%03d",0:(rows-1)),each=cols),value=as.numeric(0:(rows*cols-1)))
 if(rows>4)d[value==1,value:=1.0000000000000002]
 c<-Heatmap(d,x="column",y="row",value="value",TitleParams=TitleParams(text=sprintf("%d rows x %d columns",rows,cols)))
 name<-sprintf("matrix-%d-%d",rows,cols)
 f<-file.path(out,paste0(name,".rds"));Save(c,f);r<-Open(f)
 stopifnot(identical(names(r$prepared$data),names(d)),all(vapply(names(d),function(k)identical(r$prepared$data[[k]],d[[k]]),logical(1))))
 Export(r,file.path(out,name))
}
