# One-call relationship families reuse the maintained semantic preparation.
#' Draw supplied flows without constructing a preparation envelope
#' @param dt,data A prepared edge table; no aggregation or balance estimation. Supply the table once.
#' @param source,target,value Existing source, target and numeric value columns.
#' @param title Optional title.
#' @param design,registry,palette,legend,labels,font_size,font_family,padding,background,foreground,width,height,native Existing shared presentation controls.
#' @return An ordinary retained chart, compatible with save/open, customization and rendering.
#' @export
Sankey <- function(dt=NULL,source="source",target="target",value="value",title=NULL,
 design=NULL,registry=NULL,palette=NULL,legend=NULL,labels=NULL,font_size=NULL,
 font_family=NULL,padding=NULL,background=NULL,foreground=NULL,width=NULL,height=NULL,native=list(),data=NULL,theme=NULL,from=NULL,to=NULL) {
 if(!is.null(theme)){resolved<-.vi_public_theme(theme,design,registry);design<-resolved$design;registry<-resolved$registry}

 dt<-.vi_role(dt, data, "data")
 if(!is.null(from)){if(!missing(source))stop("VI_ARGUMENT: supply source or from, not both",call.=FALSE);source<-from}
 if(!is.null(to)){if(!missing(target))stop("VI_ARGUMENT: supply target or to, not both",call.=FALSE);target<-to}
 d<-.vi_raw_read(dt);.vi_columns(d,c(source,target,value))
 # Only endpoint/index structure is derived, never scientific flow values.
 links<-d[,c(source,target,value),with=FALSE]
 data.table::setnames(links,c(source,target,value),c("source","target","value"))
 nodes<-data.table::data.table(id=unique(c(links$source,links$target)))
 chart<-vi_sankey(vi_prepare_network(nodes,links),label="id",title=title)
 do.call(.vi_public_finish,c(list(chart=chart),mget(c("design","registry","palette","legend","labels","font_size","font_family","padding","background","foreground","width","height","native"),envir=environment(),inherits=FALSE)))
}

#' Draw supplied node relationships using the ordinary public lifecycle
#' @param nodes,relationships Prepared node and edge tables. Nodes use id; edges use source/target.
#' @param label Optional node label column.
#' @param x,y Optional supplied position columns.
#' @param weight Optional links-table numeric column. NULL draws topology only.
#' @param layout Native graph layout. Supplied x/y default to none.
#' @rdname Sankey
#' @export
Network <- function(nodes,relationships,label="label",x=NULL,y=NULL,weight=NULL,
 layout=if(is.null(x)&&is.null(y))"force" else "none",title=NULL,
 design=NULL,registry=NULL,palette=NULL,legend=NULL,labels=NULL,font_size=NULL,
 font_family=NULL,padding=NULL,background=NULL,foreground=NULL,width=NULL,height=NULL,native=list(),relationship_id=NULL,theme=NULL) {
 if(!is.null(theme)){resolved<-.vi_public_theme(theme,design,registry);design<-resolved$design;registry<-resolved$registry}

 chart<-vi_network(vi_prepare_network(nodes,relationships),label=label,weight=weight,layout=layout,x=x,y=y,title=title,relationship_id=relationship_id)
 do.call(.vi_public_finish,c(list(chart=chart),mget(c("design","registry","palette","legend","labels","font_size","font_family","padding","background","foreground","width","height","native"),envir=environment(),inherits=FALSE)))
}
