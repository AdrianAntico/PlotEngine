# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(PlotEngine)
args<-commandArgs(TRUE);source<-args[1];out<-args[2];dir.create(out,recursive=TRUE,showWarnings=FALSE)
p<-data.table::fread(file.path(source,"phase.csv"),colClasses=c(frequency="character"));d<-data.table::fread(file.path(source,"probability.csv"))
phase<-vi_world(p,
 vi_scatter(p[1:3],"real","imag",group="frequency",title="A shift becomes rotation",x_label="Real coefficient",y_label="Imaginary coefficient",x_min=-1.2,x_max=1.2,y_min=-1.2,y_max=1.2,native=list(animation=FALSE,grid=list(containLabel=FALSE,outerBoundsMode="none",left=65,top=110,width=280,height=280),media=list(list(query=list(maxWidth=440),option=list(grid=list(width=210,height=210,containLabel=FALSE,outerBoundsMode="none",left=65,top=150)))))),
 vi_bar(p[1:3],"frequency",c("real","imag"),title="Cartesian components",legend="bottom",native=list(animation=FALSE)),
 time="shift",scenario="direction",keys="frequency",playback_group="fourier-shift",height=500,interval=650,caption="MathI DFT; discrete shift is NOT elapsed time",metadata=list(producer="MathI 8c0e17e",confidence="not_established"))
laws<-vi_world(d,
 vi_line(d[1:99],"quantile","density",title="Where does probability live?",x_label="Value",y_label="Density",native=list(animation=FALSE)),
 vi_line(d[1:99],"quantile","cumulative",title="Cumulative mass",x_label="Value",y_label="Cumulative probability",y_min=0,y_max=1,native=list(animation=FALSE)),
 time="location",scenario="spread",keys="level",height=500,interval=650,caption="Assumed normal laws; location is NOT time; no fitted prediction",metadata=list(producer="PE 48e0b1e",interval_meaning="distribution mass, not confidence"))
w<-vi_tabs(list(phase,laws),titles=c("Fourier shift","Probability mass"),height="1100px")
vi_save(w,file.path(out,"worlds.rds"));vi_save(w,file.path(out,"worlds.html"))
opened<-vi_open(file.path(out,"worlds.rds"));edited<-vi_edit_view(opened,list("Fourier shift",1L),title="Edited phase view; supplied values unchanged")
vi_save(edited,file.path(out,"edited.rds"));vi_save(edited,file.path(out,"edited.html"));stopifnot(identical(opened$widgets[[2]],edited$widgets[[2]]))
