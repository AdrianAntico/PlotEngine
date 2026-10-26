.libPaths(c(commandArgs(TRUE)[1],"C:/Users/Bizon/Documents/AnalyticsWorkstation-evidence/Weekly-Product-Release-4/runtime-candidate/library",.libPaths()))
library(VisualizationIntelligence)
e<-commandArgs(TRUE)[2];dir.create(e,recursive=TRUE,showWarnings=FALSE)
d<-data.frame(id=c("a","b","c"),value=c(1+.Machine$double.eps,2,3))
a<-vi_selection(Bars(d,"id","value",controls=vi_controls(group="maturity-linked")),"id",scope="entity")
b<-Bars(d,"id","value")
mapped<-vi_selection(Lines(d,"id","value",controls=vi_controls(group="maturity-linked")),"id",scope="entity")
vi_export(Display(a,b,columns=2,height=360),file.path(e,"board"))
vi_export(mapped,file.path(e,"mapped"))
