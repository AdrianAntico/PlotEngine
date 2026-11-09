# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Run from a clean R session with the installed package.
library(PlotEngine)
library(data.table)
product_completion_4 <- function(directory) {
 dir.create(directory,recursive=TRUE,showWarnings=FALSE)
 design<-vi_design_register(vi_design_registry(),"research",list(mode="dark",style="scientific",colors="#38bdf8",font_family="Georgia"))
 d<-data.table(id=c("North","Central","South"),orders=c(42,53,68),rate=c(.18,.24,.29))
 ordinary<-Bars(d,"id","orders",layers=list(vi_series("rate","line",axis=1L)),TitleParams=TitleParams(text="Orders and conversion"),secondary_label="Conversion",y_formatter="{value} orders",secondary_formatter="{value}",description="Supplied orders and conversion for three regions.")
 ordinary<-vi_design_apply(ordinary,"research",design)
 states<-rbindlist(lapply(c(0,3,11),function(t)data.table(t=t,id=d$id,value=d$orders+t)))
 player<-Evolution(states,"id","value",time="t",keys="id",type="bar",playback_group="regional",interval=1200,title="Supplied regional states")
 # These presentation edits retain the existing preloaded frame wire.
 player<-vi_customize(player,font_family="Georgia",y_formatter="{value} orders",title="Regional evolution")
 player<-vi_design_apply(player,vi_design(mode="dark",colors="#38bdf8"))
 field<-CJ(x=seq(-1,1,length.out=9),y=seq(-1,1,length.out=9))
 field[,z:=x*x+y*y] # Supplied example geometry; VI does not estimate a model.
 surface<-Surface3D(field,"x","y","z",TitleParams=TitleParams(text="Supplied geometry"),z_label="Height",design="research",registry=design,description="Supplied nine by nine surface grid.")
 nodes<-data.table(id=c("input","model","check","output"),label=c("Prepared data","Supplied model","Review","Analytical output"),group=c("prepare","analyse","analyse","deliver"))
 groups<-data.table(id=c("work","prepare","analyse","deliver"),parent=c(NA,"work","work","work"),label=c("Analysis","Prepare","Analyse","Deliver"))
 edges<-data.table(id=c("a","b","c","d","e"),source=c("input","model","check","check","model"),target=c("model","check","model","output","model"))
 process<-Scene(nodes,edges,groups=groups,TitleParams=TitleParams(text="Prepared process with feedback"),description="Review returns to the supplied model; the model also has a self relationship.")
 board<-Display(ordinary,player,columns=2,height=430)
 report<-vi_tabs(list(Overview=board,Scientific=surface,Process=process),height="auto",label="Analytical report views")
 vi_save(report,file.path(directory,"editable.rds"))
 report<-vi_customize(vi_open(file.path(directory,"editable.rds")),font_family="Georgia")
 vi_export(report,file.path(directory,"report"))
 vi_export(player,file.path(directory,"player"))
 vi_export(process,file.path(directory,"process"))
 vi_export(surface,file.path(directory,"surface"))
 invisible(list(report=report,player=player,ordinary=ordinary,surface=surface,process=process,designs=design,states=states))
}
