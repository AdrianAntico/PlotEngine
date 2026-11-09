# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Explicit geometric/display fixtures, no inferred estimates or coverage.
args<-commandArgs(TRUE);out<-args[1];dir.create(out,recursive=TRUE,showWarnings=FALSE)
library(PlotEngine)
mesh<-data.table::data.table(x=c(-1,-1,-1,0,0,0,1,1,1),y=c(-1,0,1,-1,0,1,-1,0,1),z=c(0,1,0,1,2,1,0,1,0))
supplied<-data.table::data.table(label=LETTERS[1:12],
 estimate=c(-.5,.1,.4,-.2,.3,.5,0,-.4,.2,.6,-.1,.4),
 lo=c(-.8,-.1,.2,-.5,.1,.2,-.2,-.7,0,.4,-.4,.2),
 hi=c(-.2,.3,.6,.1,.5,.8,.2,-.1,.4,.8,.2,.6))
triangle<-data.table::data.table(a=c(1,0,0,.2),b=c(0,1,0,.3),c=c(0,0,1,.5))
surface<-Surface3D(mesh,"x","y","z",TitleParams=TitleParams(text="Supplied nine-cell surface"),design="nocturne")
intervals<-Forest(supplied,"label","estimate","lo","hi",TitleParams=TitleParams(text="Supplied interval endpoints - fixture"),design="nocturne")
phase<-Ternary(triangle,"a","b","c",TitleParams=TitleParams(text="Supplied compositions"),design="nocturne")
support<-Display(phase=phase,aspects=list(phase=1))
board<-Display(surface=surface,intervals=intervals,context=support,
 layout=c("surface surface intervals","context context intervals"),
 breakpoints=list("1000"=c("surface surface","context intervals")))
vi_save(board,file.path(out,"scientific.rds"))
vi_export(vi_open(file.path(out,"scientific.rds")),file.path(out,"scientific"))
vi_export(support,file.path(out,"aspect"))
