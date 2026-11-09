# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

args<-commandArgs(TRUE);e<-args[1];dir.create(e,recursive=TRUE,showWarnings=FALSE)
library(PlotEngine)
library(shiny)
d<-data.table::data.table(id=paste0("u",0:3),x=c(-0,1+2^-52,2,3),y=c(2,3,4,5),other=c(3,4,3,2),cohort=c("A","A","B","B"))
a<-vi_selection(Lines(data=d,x="x",y=c("y","other"),theme="nocturne",TitleParams=TitleParams(text="Supplied grouped signal"),height=320),keys="id",mode="multiple")
b<-vi_selection(Points(data=d,x="x",y="y",theme="nocturne",TitleParams=TitleParams(text="Supplied relationship"),height=320),keys="id",mode="multiple")
bars<-Bars(data=d,x="id",y="y",design="nocturne",height=320)
flow<-Funnel(data=data.table::data.table(stage=c("Input","Retained"),n=c(8,3)),label="stage",value="n",design="nocturne",height=320)
support<-Display(points=b,bars=bars,columns=2,link="m3-integrated")
w<-Display(main=a,support=support,flow=flow,layout=c("main main support","flow flow support"),row_height=180,link="m3-integrated")
vi_export(Display(a,b,bars,flow,columns=2),file.path(e,"r-auto"))
vi_export(Lines(data=d,x="x",y=c("y","other"),group="cohort",theme="nocturne",TitleParams=TitleParams(text="Supplied grouped signal"),height=320,display=list(type="grid",columns=2)),file.path(e,"r-facet"))
ui<-fluidPage(actionButton("wide","Bento"),actionButton("nested","Nested"),actionButton("reverse","Reverse"),actionButton("edit","Edit panel"),actionButton("save","Save"),vi_board_html(w))
server<-function(input,output,session){
 retained<-w
 observeEvent(input$wide,{retained<<-vi_relayout(retained,layout=c("main main flow","support support support"),session=session)})
 observeEvent(input$reverse,{retained<<-vi_relayout(retained,layout=c("main main support","flow flow support"),session=session)})
 observeEvent(input$nested,{retained<<-vi_relayout(retained,view="support",columns=1,session=session)})
 observeEvent(input$edit,{retained<<-vi_edit_view(retained,list("support","points"),title="Targeted after live relayout");p<-vi_proxy(retained$panels[[2]]$widget$panels[[1]]$widget$elementId,session=session,chart=b);vi_update(p,title="Targeted after live relayout")})
 observeEvent(input[[paste0(w$layout_id,"_layout")]],{jsonlite::write_json(vi_layout_inspect(w,session),file.path(e,"r-layout-receipt.json"),auto_unbox=TRUE,pretty=TRUE)})
 observeEvent(input[[paste0(support$layout_id,"_layout")]],{jsonlite::write_json(vi_layout_inspect(support,session),file.path(e,"r-nested-receipt.json"),auto_unbox=TRUE,pretty=TRUE)})
 observeEvent(input$save,{vi_save(retained,file.path(e,"live-layout.rds"));r<-vi_open(file.path(e,"live-layout.rds"));stopifnot(identical(vi_layout_inspect(r),vi_layout_inspect(retained)));stopifnot(identical(lapply(r$panels[[1]]$chart$prepared$data,serialize,NULL),lapply(d,serialize,NULL)));vi_export(r,file.path(e,"r-reopened"))})
}
shiny::runApp(shinyApp(ui,server),host="127.0.0.1",port=as.integer(if(length(args)>1)args[2] else 58187),launch.browser=FALSE)
