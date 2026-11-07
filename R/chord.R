# Supplied nonnegative relationship masses; native angles are display placement.
Chord <- function(nodes,relationships,id="id",label="label",source="source",target="target",value="value",relationship_id=NULL,title=NULL,
 design=NULL,registry=NULL,palette=NULL,legend=NULL,zoom=NULL,labels=NULL,font_size=NULL,font_family=NULL,padding=NULL,background=NULL,foreground=NULL,tooltip_digits=NULL,tooltip_formatter=NULL,description=NULL,on_click=NULL,on_hover=NULL,x_formatter=NULL,y_formatter=NULL,secondary_formatter=NULL,label_overlap=NULL,label_width=NULL,width=NULL,height=NULL,native=list(),group=NULL,display=NULL) {
 if(!is.null(group)||(!is.null(display)&&!identical(display,"single")))stop("VI_DISPLAY: build independent relationship charts and compose with Display",call.=FALSE)
 n<-.vi_raw_read(nodes);e<-.vi_raw_read(relationships);.vi_columns(n,id);.vi_columns(e,c(source,target,value));ids<-n[[id]]
 if(!is.character(ids)||!length(ids)||anyNA(ids)||any(!nzchar(ids))||anyDuplicated(ids)).vi_data_stop("CHORD_ID",id,"distinct nonempty text node ids required")
 if(!label%in%names(n))label<-id
 if(!is.character(n[[label]])||anyNA(n[[label]])).vi_data_stop("CHORD_LABEL",label,"supplied text labels required")
 for(col in c(source,target))if(!is.character(e[[col]])||anyNA(e[[col]])||any(!e[[col]]%in%ids)).vi_data_stop("DANGLING_ID",col,"every endpoint must identify a supplied node")
 w<-e[[value]];if(!.vi_plain_numeric(w)||!length(w)||any(!is.finite(w))||any(w<0)||!any(w>0)).vi_data_stop("CHORD_VALUE",value,"finite nonnegative supplied masses and one positive mass required")
 role<-if(!is.null(relationship_id))relationship_id else if("id"%in%names(e))"id" else NULL
 ek<-.vi_entity_keys(e,if(is.null(role))c(source,target) else role,"relationship")
 if(anyDuplicated(ek)||(!is.null(role)&&anyNA(e[[role]]))).vi_data_stop("RELATIONSHIP_IDENTITY",role,"distinct relationship IDs required for parallel edges")
 nk<-.vi_entity_keys(n,id,"node")
 marks<-lapply(seq_along(ids),function(i)list(id=ids[[i]],name=n[[label]][[i]],viKey=nk[[i]]))
 links<-lapply(seq_len(nrow(e)),function(i)list(id=ek[[i]],viKey=ek[[i]],source=e[[source]][[i]],target=e[[target]][[i]],value=w[[i]],viLabel=if(is.null(role))paste(e[[source]][[i]],"->",e[[target]][[i]]) else as.character(e[[role]][[i]])))
 option<-list(tooltip=list(trigger="item",confine=TRUE,formatter=.vi_js("function(p){return VIGraphRelations.tooltip(p);} ")),series=list(list(id="vi:chord",type="chord",viHeaderAuto=TRUE,selectedMode="multiple",data=marks,links=links)))
 metadata<-list(geometry=list(type="chord",angles="native display layout from supplied edge masses",node_totals="not asserted; node hover names only",input_order="retained"),supplied=list(nodes=data.table::copy(n),relationships=data.table::copy(e)))
 chart<-.vi_scientific_finish(option,list(),NULL,metadata)
 do.call(.vi_public_finish,c(list(chart=chart),mget(.vi_public_settings,envir=environment(),inherits=FALSE)))
}
