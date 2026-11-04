# Explicit public names preserve the existing Transitions default.
TransitionBoard <- function(states,transitions,...,display="board") {
 if(!display%in%c("board","grid","tabs","sections"))stop("VI_DISPLAY: TransitionBoard requires a composition display",call.=FALSE)
 .pe_family_engines$Transitions(states,transitions,...,display=display)
}
TransitionGraph <- function(states,transitions,id="id",label="label",source="from",target="to",value="value",focus=NULL,
 layout="circular",x=NULL,y=NULL,title=NULL,design=NULL,registry=NULL,palette=NULL,legend=NULL,zoom=NULL,labels=NULL,font_size=NULL,font_family=NULL,padding=NULL,background=NULL,foreground=NULL,tooltip_digits=NULL,tooltip_formatter=NULL,description=NULL,on_click=NULL,on_hover=NULL,x_formatter=NULL,y_formatter=NULL,secondary_formatter=NULL,label_overlap=NULL,label_width=NULL,width=NULL,height=NULL,native=list(),relationship_id=NULL) {
 s<-.vi_raw_read(states);t<-.vi_raw_read(transitions);.vi_columns(s,c(id,label));.vi_columns(t,c(source,target,if(!is.null(value))value))
 nodes<-data.table::copy(s);edges<-data.table::copy(t)
 data.table::setnames(nodes,c(id,label),c("id","label"));data.table::setnames(edges,c(source,target),c("source","target"))
 chart<-vi_network(vi_prepare_network(nodes,edges),label="label",weight=NULL,layout=layout,x=x,y=y,title=title,focus=focus,relationship_id=relationship_id)
 chart$specification$mapping$weight<-value
 chart$specification$settings$signed_weights<-TRUE
 chart$metadata$transition_system<-list(view="graph",states=data.table::copy(s),transitions=data.table::copy(t),focus=focus,self_transitions="retained",values="supplied unchanged; no normalization or estimates")
 do.call(.vi_public_finish,c(list(chart=chart),mget(.vi_public_settings,envir=environment(),inherits=FALSE)))
}
