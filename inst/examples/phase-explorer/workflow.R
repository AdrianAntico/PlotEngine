# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Supplied scientific states only. This file defines builders; it starts no app.
library(PlotEngine)
library(data.table)
phase_fixture<-function(){
 dir<-system.file("examples","phase-explorer",package="PlotEngine")
 states<-fread(file.path(dir,"states.csv"));registry<-fread(file.path(dir,"frames.csv"));field<-fread(file.path(dir,"field.csv"))
 frames<-vi_prepare_frames(states,"time","path",state_kind="state_kind",frame_registry=registry,
  metadata=list(source=list(id="illustrative supplied phase trajectories"),limitations="No integration, prediction or intermediate analytical states computed by VI"))
 paths<-unique(states$path);colors<-c("#2563eb","#d97706")
 base<-vi_vector_field(field,"x","y","xend","yend",id="id",title="Supplied phase space",
  x_label="State x",y_label="State y",xlim=c(0,3.2),ylim=c(0,2.3),color="#94a3b8",width=1,
  metadata=list(source=list(id="supplied reference vector endpoints")))
 metadata<-function(frame){list(source=list(id="illustrative supplied phase trajectories"),frame=frame$metadata$frame,
  phase=list(state_kinds=as.list(frame$data$state_kind),present_paths=as.list(frame$data$path),
   absent_paths=as.list(paths[!paths%in%frame$data$path]),
   meaning="Only exact supplied states are marked; absent entities remain absent. Connecting lines are visual paths, not intermediate analytical states."))}
 current_series<-function(frame,xcol,ycol){lapply(seq_along(paths),function(i){
  rows<-which(frame$data$path==paths[i]);list(id=paste0("current-",i),name=paths[i],type="scatter",symbolSize=15,
   itemStyle=list(color=colors[i],borderColor="#ffffff",borderWidth=2),z=10,
   data=lapply(rows,function(j)list(id=paste0("entity-",frame$metadata$frame$entity_index[j]),
    name=paste(paths[i],frame$data$state_kind[j]),value=list(frame$data[[xcol]][j],frame$data[[ycol]][j]))))})}
 trajectories<-function(xcol,ycol){lapply(seq_along(paths),function(i){d<-states[states$path==paths[i]]
  list(id=paste0("path-",i),name=paths[i],type="line",smooth=FALSE,showSymbol=FALSE,connectNulls=FALSE,
   lineStyle=list(color=colors[i],width=2,type=if(d$state_kind[1]=="simulated")"dashed" else "solid"),
   data=lapply(seq_len(nrow(d)),function(j)list(d[[xcol]][j],d[[ycol]][j])))})}
 phase_lines<-trajectories("x","y");x_lines<-trajectories("time","x");y_lines<-trajectories("time","y")
 phase<-function(frame){o<-base$option;o$title$subtext<-paste("Exact supplied time",frame$metadata$frame$key$time,";",nrow(frame$data),"present states; no nearest-state substitution")
  o$legend$data<-as.list(paths);o$series<-c(o$series,phase_lines,current_series(frame,"x","y"))
  vi_chart(o,metadata=metadata(frame))}
 history<-function(frame,column,lines){vi_chart(list(animation=FALSE,title=list(text=paste("Supplied",column,"through time"),subtext="Curves connect supplied coordinates visually; markers are exact current states"),
  grid=list(left=60,right=25,top=90,bottom=55,containLabel=TRUE),legend=list(data=as.list(paths),top=50),tooltip=list(trigger="item"),
  xAxis=list(type="value",name="Time",min=0,max=6),yAxis=list(type="value",name=column,min=0,max=if(column=="x")3.2 else 2.3),
  series=c(lines,current_series(frame,"time",column))),metadata=metadata(frame))}
 list(frames=frames,builders=list(phase=phase,x=function(frame)history(frame,"x",x_lines),y=function(frame)history(frame,"y",y_lines)))
}
