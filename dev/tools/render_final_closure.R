# Installed public-package fixtures; no analytical calculations.
library(PlotEngine)
library(data.table)
args<-commandArgs(trailingOnly=TRUE)
if(!length(args))stop("Provide a new external output directory")
out<-normalizePath(args[[1L]],mustWork=FALSE)
dir.create(out,recursive=TRUE,showWarnings=FALSE)
for(theme in c("nocturne","editorial")) {
 d<-data.table(x=c(0,10,0,10),y=c(0,0,10,10),caption=c("Left lower endpoint with literal {c} and full supplied label","Right lower endpoint with a long supplied label","Left upper endpoint with a long supplied label","Right upper endpoint with literal <b> markup"),other=c(10,10,0,0))
 g<-Points(data=d,x="x",y=c("y","other"),theme=theme,LabelParams=LabelParams(show=TRUE,formatter="{@caption}",position="top"),TitleParams=TitleParams(text="Exact supplied endpoint labels"))
 name<-paste0("r-labels-",theme);f<-file.path(out,paste0(name,".rds"));Save(g,f);Export(Open(f),file.path(out,paste0(name,".html")))
 single<-Points(data=d,x="x",y="y",theme=theme,LabelParams=LabelParams(show=TRUE,formatter="{@caption}",position="top"),TitleParams=TitleParams(text="Full supplied endpoint labels"))
 name<-paste0("r-labels-single-",theme);f<-file.path(out,paste0(name,".rds"));Save(single,f);Export(Open(f),file.path(out,paste0(name,".html")))
 v<-Vectors(data=data.table(x=c(-0,0,0),y=c(0,0,0),xe=c(4,0,1),ye=c(0,1+2^-52,1)),x="x",y="y",xend="xe",yend="ye",theme=theme,TitleParams=TitleParams(text="Equal physical units: supplied vectors"))
 for(mode in c("equal","auto")) {name<-paste0("r-vectors-",mode,"-",theme);g<-if(mode=="auto")Update(v,aspect=mode,GridParams=GridParams(left=64,top=160,width="60%",height="30%")) else Update(v,aspect=mode);f<-file.path(out,paste0(name,".rds"));Save(g,f);Export(Open(f),file.path(out,paste0(name,".html")))}
 d<-data.table(x=c(0,1,0,1),y=c(0,0,1,1),z=c(0,1,2,3),path="supplied")
 for(family in c("Points3D","Path3D","Surface3D")) {args<-list(data=d,x="x",y="y",z="z",theme=theme,TitleParams=TitleParams(text="A deliberately long scientific heading describing exact supplied three dimensional observations"));if(family=="Path3D")args$path<-"path";g<-do.call(get(family),args);name<-paste0("r-",family,"-",theme);f<-file.path(out,paste0(name,".rds"));Save(g,f);Export(Open(f),file.path(out,paste0(name,".html")))}
}
