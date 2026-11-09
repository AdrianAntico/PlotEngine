# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(shiny)
library(PlotEngine)
n<-data.frame(t=c(rep(1,3),rep(2,3)),id=c("ingest","fit","review","review","ingest","publish"),label=c("Prepare","Prepare","Review","Review","Prepare","Publish"),member=c("source","model","root","root","source","root"),x=c(10,45,80,80,10,115),y=20,value=c(1.0000000000000002,2,3,4,5,6))
e<-data.frame(t=c(1,1,1,1,2,2),id=c("input","output","retry","feedback","approved","retry"),from=c("ingest","fit","fit","review","review","ingest"),to=c("fit","review","fit","ingest","publish","ingest"),kind=c("Input","Review","Retry","Feedback","Approve","Retry"))
process<-vi_process_structure(vi_prepare_relationship_frames(vi_prepare_frames(n,"t","id"),vi_prepare_frames(e,"t","id"),"from","to"),node_label="label",relationship_type="kind",group="member",groups=data.frame(id=c("root","source","model"),parent=c(NA,"root","root"),label=c("Workflow","Sources","Modeling")))
a<-vi_process_scene(process,transition=FALSE,title="Model review and feedback",x_range=c(-20,150),y_range=c(0,65))
processB<-vi_process_structure(vi_prepare_relationship_frames(vi_prepare_frames(n[c(3,1,2,6,4,5),],"t","id"),vi_prepare_frames(e[c(4,2,1,3,6,5),],"t","id"),"from","to"),node_label="label",relationship_type="kind",group="member",groups=data.frame(id=c("root","source","model"),parent=c(NA,"root","root"),label=c("Workflow","Sources","Modeling")))
b<-vi_process_scene(processB,transition=FALSE,title="Coordinated alternate order")
# Independent supplied frame order/identity index order, same typed keys.
nodeFrames<-vi_prepare_frames(n,"t","id");ordinary<-vi_selection(vi_bar(vi_frame_data(nodeFrames,1),"id","value"),"id")
widget<-function(c,id)vi_widget(c,elementId=id)
display<-vi_tabs(list(Process=widget(a,"sceneA"),Linked=widget(b,"sceneB")),link="process-completion11",height="360px")
ui<-fluidPage(h2("Process review"),
 actionButton("selectModel","Select model"),actionButton("selectGroup","Select workflow"),actionButton("clear","Clear selection"),
 actionButton("frameOne","Initial review"),actionButton("frameTwo","Approved workflow"),
 vi_tabs_html(display),vi_sections_html(vi_sections(list(Values=list(widget(ordinary,"monitor"))),link="process-completion11",height="230px")))
server<-function(input,output,session){
 views<-list(vi_proxy("sceneA",session,a),vi_proxy("sceneB",session,b),vi_proxy("monitor",session,ordinary))
 observeEvent(input$selectModel,vi_select(views[[1]],"fit",replace=TRUE))
 observeEvent(input$selectGroup,vi_select(views[[1]],"root",kind="group",replace=TRUE))
 observeEvent(input$clear,vi_select(views[[1]],replace=TRUE))
 show<-function(i)vi_update_many(views,frames=list(process,processB,nodeFrames),index=i)
 observeEvent(input$frameOne,show(1));observeEvent(input$frameTwo,show(2))
}
shinyApp(ui,server)
