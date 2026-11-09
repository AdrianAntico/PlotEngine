# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Use installed public APIs; owner-produced FFT rows remain unchanged.
library(PlotEngine)
library(data.table)
args<-commandArgs(TRUE);source<-args[[1]];out<-args[[2]];dir.create(out,recursive=TRUE)
d<-fread(file.path(source,"phase.csv"),colClasses=c(frequency="character"))
d[,chapter:="Follow the supplied coefficient"]
d[,scope:="MathI FFT. Shift is NOT time; confidence not established."]
d[,note:=paste0("Frequency ",frequency,": supplied complex coefficient")]
d[,note_x:=real];d[,note_y:=imag];d[shift==8,c("note_x","note_y","note"):=list(NA_real_,NA_real_,NA_character_)]
native<-list(animation=TRUE,animationDurationUpdate=400,grid=list(left=65,top=140,width=260,height=260,containLabel=FALSE,outerBoundsMode="none"),media=list(list(query=list(maxWidth=440),option=list(grid=list(width=210,height=210,containLabel=FALSE,outerBoundsMode="none")))))
phase<-vi_evolution(vi_selection(vi_scatter(d[1:3],"real","imag",group="frequency",title="An exact supplied coefficient",legend="bottom",x_min=-1.2,x_max=1.2,y_min=-1.2,y_max=1.2,native=native),keys="frequency",scope="entity"),d,time="shift",scenario="direction",keys="frequency",
playback_group="supplied-fft-callout",height=700,interval=850,guide=list(heading="chapter",text="scope",point=c("note_x","note_y","note")))
components<-vi_evolution(vi_selection(vi_bar(d[1:3],"frequency",c("real","imag"),title="The same supplied components",legend="bottom"),keys="frequency",scope="entity"),d,time="shift",scenario="direction",keys="frequency",
playback_group="supplied-fft-callout",height=700,interval=850,guide=list(heading="chapter"))
w<-vi_board(list(vi_panel(phase,height="700px"),vi_panel(components,height="700px")),columns=2,link="supplied-frequency",link_mode="selection")
vi_save(w,file.path(out,"callouts.rds"));vi_save(w,file.path(out,"callouts.html"))
