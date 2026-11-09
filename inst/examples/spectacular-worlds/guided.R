# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(PlotEngine);library(data.table)
args<-commandArgs(TRUE);source<-args[[1]];out<-args[[2]];dir.create(out,recursive=TRUE)
p<-fread(file.path(source,"phase.csv"),colClasses=c(frequency="character"))
p[,chapter:=fifelse(shift==0,"1 / Start with the supplied signal",fifelse(shift<16,"2 / Follow a frequency identity","3 / Reverse and compare"))]
p[,explanation:="Compare complex rotation with the same supplied real and imaginary coefficients. Select a frequency identity."]
motion<-list(animation=TRUE,animationDurationUpdate=420,animationEasingUpdate="cubicInOut")
guide<-list(heading="chapter",text="explanation")
fft<-vi_world(p,
 vi_scatter(p[1:3],"real","imag",group="frequency",title="A shift becomes phase",legend="bottom",x_min=-1.2,x_max=1.2,y_min=-1.2,y_max=1.2,native=c(motion,list(grid=list(containLabel=FALSE,outerBoundsMode="none",left=65,top=150,width=260,height=260),media=list(list(query=list(maxWidth=440),option=list(grid=list(width=210,height=210,containLabel=FALSE,outerBoundsMode="none"))))))),
 vi_bar(p[1:3],"frequency",c("real","imag"),title="The same supplied coefficients",legend="bottom",native=motion),
 time="shift",scenario="direction",keys="frequency",guide=guide,interval=850,height=700,caption="MathI FFT; shift is NOT time; confidence not established.")
d<-fread(file.path(source,"probability.csv"))
d[,chapter:=fifelse(location<0,"1 / Locate the mass",fifelse(location==0,"2 / Read the two views together","3 / Change perspective, then rewind"))]
d[,explanation:="The cumulative curve reports supplied probability mass. Location changes an assumed law, not elapsed time."]
d[,c("view_min","view_max"):=.(min(quantile),max(quantile)),by=.(spread,location)]
laws<-vi_world(d,vi_line(d[1:99],"quantile","density",title="Where probability lives",native=motion),vi_line(d[1:99],"quantile","cumulative",title="How mass accumulates",y_min=0,y_max=1,native=motion),time="location",scenario="spread",keys="level",guide=c(guide,list(xlim=c("view_min","view_max"))),interval=850,height=700,caption="PE assumed normal laws. Distribution mass is NOT confidence.")
views<-list(fft,laws);titles<-c("Fourier motion","Probability evolution")
if(length(args)>2){
 supplied<-jsonlite::fromJSON(args[[3]],simplifyVector=FALSE)
 units<-rbindlist(lapply(supplied$branches,function(b){s<-as.data.table(lapply(b$states,unlist));u<-as.data.table(lapply(b$units,unlist));u[,step:=s$step[match(state_id,s$state_id)]];u[,scenario:=b$scenario];u}),fill=TRUE)
 units[,chapter:="Explore a returned allocation"];units[,explanation:="Select a persistent unit and compare supplied constraint branches. No uncertainty or calendar trajectory is supplied."]
 decision<-vi_world(units,vi_scatter(units[1:3],"resource","outcome",title="Returned allocation and outcome",native=motion),vi_bar(units[1:3],"unit_id","resource",title="Resources by unit",native=motion),vi_scatter(units[1:3],"resource","marginal",title="Owner-returned marginal",native=motion),time="step",scenario="scenario",keys="unit_id",guide=guide,height=700,interval=850,caption="DI deterministic fixture. Traversal is NOT calendar time. Uncertainty UNAVAILABLE.")
 views[[3]]<-decision;titles<-c(titles,"Decision branches")
}
w<-vi_tabs(views,titles=titles,height="1200px");vi_save(w,file.path(out,"experience.rds"));vi_save(w,file.path(out,"experience.html"))
o<-vi_open(file.path(out,"experience.rds"));v<-vi_evolution(o,interval=1000);vi_save(v,file.path(out,"slower.rds"))
