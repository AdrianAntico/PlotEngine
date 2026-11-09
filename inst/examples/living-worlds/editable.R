# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(PlotEngine)
out<-commandArgs(TRUE)[1];dir.create(out,recursive=TRUE,showWarnings=FALSE)
d<-data.frame(t=rep(c(0,2,7),each=2),id=rep(c("A","B"),3),x=rep(c(-0,1.0000000000000002),3),y=1:6)
p<-vi_evolution(Points(d[1:2,],"x","y",native=list(animation=FALSE)),d,time="t",keys="id",interval=700)
vi_save(p,file.path(out,"original.rds"))
reopened<-vi_customize(vi_open(file.path(out,"original.rds")),title="Revised supplied states",palette=c("#123456","#abcdef"))
changed<-d;changed$y[6]<-6.9
edited<-vi_evolution(reopened,changed,interval=250,index=3)
vi_save(edited,file.path(out,"edited.rds"))
stopifnot(isTRUE(all.equal(vi_open(file.path(out,"edited.rds")),edited,tolerance=0)),identical(d$y,1:6))
vi_export(edited,file.path(out,"edited"))
