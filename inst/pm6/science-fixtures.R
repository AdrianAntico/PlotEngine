.libPaths(c(commandArgs(TRUE)[1],"C:/Users/Bizon/Documents/AnalyticsWorkstation-evidence/Weekly-Product-Release-4/runtime-candidate/library",.libPaths()))

library(PlotEngine)

e<-commandArgs(TRUE)[2];dir.create(e,recursive=TRUE,showWarnings=FALSE)

d<-data.frame(x=1:1500,value=seq_len(1500)/16)

c<-Lines(d,"x","value",TitleParams=TitleParams(text="Supplied values"),on_click=htmlwidgets::JS("function(){window.viClicks=(window.viClicks||0)+1;}"))

if(!dir.exists(file.path(e,"ordinary")))vi_export(c,file.path(e,"ordinary"))

f<-data.frame(x=rep(seq_len(15),15),y=rep(seq_len(15),each=15));f$z<-f$x+f$y;f$z[224]<-1+.Machine$double.eps;f$z[225]<- -0

s<-vi_points_3d(f,"x","y","z",title="Supplied geometry",native=list(viVisualMotion="matched-vertices",animation=FALSE))

vi_export(s,file.path(e,"spatial"))

