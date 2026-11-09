# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Compact metadata and shared VI specifications only. R data stays external.
agent_fixture <- function() {
  list(effects=data.table::data.table(term=c("A","B"),effect=c(.8,1.3),adjusted=c(.9,1.2),lower=c(.6,1.1),upper=c(1,1.6)),
    contours=data.table::data.table(x=c(0,1,1,0,0),y=c(0,0,1,1,0),path="boundary",level=.7),
    draws=data.table::data.table(id=c("A","B"),x=c(.2,.6),y=c(.3,.7)),
    states=data.table::data.table(scenario=c(rep("baseline",5),rep("alternative",4)),
      time=c(0,0,.5,.5,3,0,0,2,2),id=c("A","B","B","A","A","A","B","B","A"),
      x=c(0,1,2,1,3,0,1,4,2),y=c(1,2,4,3,5,2,3,6,4),
      xend=c(.5,1.5,2.5,1.5,3.5,.5,1.5,4.5,2.5),yend=c(1.5,2.5,4.5,3.5,5.5,2.5,3.5,6.5,4.5),
      energy=c(10,20,25,15,18,12,22,29,19)))
}
agent_queries <- function() list(
 effects=list(intent="compare supplied effect intervals",roles=c("label","estimate","lower","upper"),input_kind="table",interactions="multi_view"),
 posterior=list(intent="joint posterior",roles=c("x","y","path","level"),input_kind="table",interactions="multi_view"),
 phase=list(intent="phase space",roles=c("x","y","xend","yend"),input_kind="table",interactions="supplied_frames"))
agent_pick <- function(query) do.call(vi_discover,c(query,list(limit=1L,compact=TRUE,executable=TRUE)))[[1]]
agent_specs <- function() {
 q<-agent_queries();cards<-lapply(q,agent_pick)
 effects<-cards$effects$constructors[[1]]$minimal_spec;effects$data<-"effects"
 effects_changed<-vi_spec_modify(effects,mapping=list(label="term",estimate="adjusted",lower="lower",upper="upper"),
   style=list(mode="dark",colors="#38bdf8",style="scientific",fill="flat"))
 posterior<-cards$posterior$constructors[[1]]$minimal_spec;posterior$data<-"contours"
 posterior<-vi_spec_modify(posterior,args=list(points=list(data_ref="draws"),point_x="x",point_y="y",point_id="id",kind="supplied density ordinate",title="Supplied boundaries and draws"),
   style=list(mode="light",colors="#1d4e89",style="scientific"))
 vector<-cards$phase$constructors[[1]]$minimal_spec;vector$data<-"initial"
 frames<-list(data_ref="states",time="time",keys="id",scenario="scenario",interval=600,loop=FALSE,playback_group="agent-supplied-state",
   metadata=list(state_kind="simulated",source=list(id="explicit synthetic upstream states")))
 vector<-vi_spec_modify(vector,args=list(id="id",title="Supplied state vectors",xlim=c(-1,5),ylim=c(0,7)),frames=frames)
 point_card<-agent_pick(list(intent="parameter relationship",roles=c("x","y"),input_kind="table",interactions=c("identity_selection","supplied_frames")))
 point<-point_card$constructors[[1]]$minimal_spec;point$data<-"initial"
 position<-vi_spec_modify(point,mapping=list(x="x",y="y"),args=list(title="Supplied positions",x_min=-1,x_max=5,y_min=0,y_max=7),
   interactions=list(selection=list(keys="id",scope="row")),frames=frames)
 energy<-vi_spec_modify(position,mapping=list(x="x",y="energy"),args=list(title="Supplied energy",x_min=-1,x_max=5,y_min=0,y_max=35))
 scene<-vi_spec("board",children=list(vector,position,energy),args=list(columns=3,link="agent-entities",link_mode="selection"),
   style=list(mode="light",colors="#1d4e89",style="scientific",fill="flat"))
 list(cards=cards,specs=list(effects=effects,effects_changed=effects_changed,posterior=posterior,scene=scene))
}
agent_metrics <- function() {
 encode<-function(x)jsonlite::toJSON(unclass(x),auto_unbox=TRUE,null="null",digits=17,pretty=FALSE)
 lapply(agent_queries(),function(q){
  full<-do.call(vi_discover,c(q,list(limit=1L,executable=TRUE)))
  compact<-do.call(vi_discover,c(q,list(limit=1L,executable=TRUE,compact=TRUE)))
  raw<-vi_discover(q$intent,limit=100L)
  list(full_bytes=nchar(encode(full),type="bytes"),compact_bytes=nchar(encode(compact),type="bytes"),
    selected_capabilities=length(compact),unfiltered_capabilities=length(raw),
    constructor=compact[[1]]$constructors[[1]]$name,tokens=NULL,
    tokens_status="unmeasured; no tokenizer",method="Identical filtered result set, compact vs full UTF-8 JSON; no whitespace, auto_unbox TRUE, digits17")
 })
}
