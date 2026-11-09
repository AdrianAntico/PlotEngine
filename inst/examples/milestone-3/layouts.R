# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Installed public APIs; supplied display fixtures only.
args<-commandArgs(TRUE);out<-args[[1]];dir.create(out,recursive=TRUE,showWarnings=FALSE)
library(PlotEngine)
data<-data.table::data.table(id=paste0("u",0:11),x=c(-0,1+2^-52,2:11),
 observed=c(3,4,NA,5,4,7,6,8,7,9,8,10),context=as.numeric((0:11)%%4+2),cohort=rep(c("A","B"),each=6))
data.table::fwrite(data,file.path(out,"supplied.csv"))
themes<-c("studio","nocturne","aurora","editorial","copper","ink")
for(theme in themes){
 trend<-Lines(data=data,x="x",y=c("observed","context"),theme=theme,TitleParams=TitleParams(text="Supplied trajectories"),height=440)
 relation<-Points(data=data,x="x",y="context",theme=theme,TitleParams=TitleParams(text="Unit relationship"),height=340)
 trend<-vi_selection(trend,keys="id",mode="multiple")
 relation<-vi_selection(relation,keys="id",mode="multiple")
 bars<-Bars(data=data,x="id",y="context",theme=theme,TitleParams=TitleParams(text="Supplied categories"),height=340)
 heatdata<-data.table::data.table(x=c("A","B","A","B"),y=c("P","P","Q","Q"),v=c(-1,0,NA,1))
 intensity<-Heatmap(data=heatdata,x="x",y="y",value="v",domain=c(-1,1),theme=theme,TitleParams=TitleParams(text="Supplied cells"),height=340)
 support<-Display(relationship=relation,categories=bars,columns=1,link="m3-units")
 board<-Display(main=trend,support=support,cells=intensity,
  layout=c("main main support","cells cells support"),widths=c(1,1,1),
  breakpoints=list("1000"=c("main main","cells support")),row_height=220,link="m3-units")
 vi_save(board,file.path(out,paste0(theme,".rds")))
 reopened<-vi_open(file.path(out,paste0(theme,".rds")))
 stopifnot(identical(vi_layout_inspect(board),vi_layout_inspect(reopened)))
 stopifnot(identical(lapply(reopened$panels[[1]]$chart$prepared$data,serialize,NULL),lapply(data,serialize,NULL)))
 vi_export(reopened,file.path(out,theme))
 edited<-vi_edit_view(reopened,list("support","relationship"),title="Retained unit relationship")
 stopifnot(identical(edited$panels[[1]],reopened$panels[[1]]))
 vi_save(edited,file.path(out,paste0(theme,"-edited.rds")))
 if(theme=="nocturne"){
  vi_export(edited,file.path(out,"edited"))
  vi_export(Display(trend,relation,bars,intensity,columns=2),file.path(out,"automatic"))
  vi_export(Display(primary=trend,detail=vi_tabs(list(relation,bars),titles=c("Relationship","Categories")),columns=2),file.path(out,"nested-tabs"))
  vi_export(Lines(data=data,x="x",y=c("observed","context"),group="cohort",theme=theme,TitleParams=TitleParams(text="Supplied trajectories"),height=440,display=list(type="grid",columns=2)),file.path(out,"facets"))
  shifted<-vi_relayout(board,layout=c("main main cells","support support support"),widths=NULL)
  stopifnot(identical(shifted$panels[[1]],board$panels[[1]]))
  vi_export(shifted,file.path(out,"relayout"))
  timings<-lapply(c(4,16),function(n){
   samples<-replicate(3,system.time(do.call(Display,c(rep(list(bars),n),list(columns=4))))[["elapsed"]])
   many<-do.call(Display,c(rep(list(bars),n),list(columns=4)))
   reflow<-replicate(3,system.time(vi_relayout(many,columns=2))[["elapsed"]])
   list(charts=n,construct_median_seconds=median(samples),relayout_median_seconds=median(reflow))
  })
  jsonlite::write_json(timings,file.path(out,"timings.json"),auto_unbox=TRUE,pretty=TRUE)
 }
}
