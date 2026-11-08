# Typed host presentation configuration; uses the existing grouping/layout engine.
#' Typed grouped-chart display configuration
#' @rdname DisplayParams
#' @export
DisplayBreakpointParams <- function(max_width,layout) {
 if(!is.numeric(max_width)||length(max_width)!=1L||is.na(max_width)||!is.finite(max_width)||max_width!=as.integer(max_width)||max_width<240||max_width>10000)stop('DisplayBreakpointParams.max_width requires an integer in 240..10000',call.=FALSE)
 .pe_display_rows(layout)
 structure(list(max_width=as.integer(max_width),layout=unname(layout)),class='pe_display_breakpoint_params')
}
#' @rdname DisplayParams
#' @export
DisplayAspectParams <- function(id,ratio) {
 if(!is.character(id)||length(id)!=1L||is.na(id)||!grepl('^[A-Za-z][A-Za-z0-9_-]*$',id))stop('DisplayAspectParams.id requires a letter-led panel id',call.=FALSE)
 if(!is.numeric(ratio)||length(ratio)!=1L||is.na(ratio)||!is.finite(ratio)||ratio<=0)stop('DisplayAspectParams.ratio must be positive and finite',call.=FALSE)
 structure(list(id=id,ratio=ratio),class='pe_display_aspect_params')
}
.pe_display_rows <- function(rows) {
 if(!is.character(rows)||!length(rows)||anyNA(rows)||any(!nzchar(trimws(rows))))stop('DisplayParams.layout requires nonempty panel-id row strings',call.=FALSE)
}
.pe_display_collection <- function(value,cls,name) {
 if(is.null(value))return(list())
 if(inherits(value,cls))return(list(value))
 if(!inherits(value,'pe_components_params')||!all(vapply(value$items,inherits,logical(1),cls)))stop('DisplayParams.',name,' requires named Params constructors',call.=FALSE)
 value$items
}
#' @rdname DisplayParams
#' @export
DisplayParams <- function(type='single',columns=NULL,layout=NULL,widths=NULL,breakpoints=NULL,ids=NULL,gap=NULL,min_column=NULL,row_height=NULL,aspects=NULL,height=NULL,label=NULL) {
 if(!is.character(type)||length(type)!=1L||is.na(type)||!type%in%c('single','grid','tabs','sections'))stop('DisplayParams.type is single, grid, tabs, or sections',call.=FALSE)
 vals<-as.list(environment());spatial<-c('columns','layout','widths','breakpoints','ids','gap','min_column','row_height','aspects')
 if(type!='grid'&&any(!vapply(vals[spatial],is.null,logical(1))))stop('DisplayParams spatial fields require type=grid',call.=FALSE)
 if(type=='single'&&(!is.null(height)||!is.null(label)))stop('DisplayParams single has no panel height or label',call.=FALSE)
 if(!is.null(label)&&(type!='tabs'||!is.character(label)||length(label)!=1L||is.na(label)||!nzchar(trimws(label))))stop('DisplayParams.label is a nonempty tab-strip label for type=tabs',call.=FALSE)
 if(!is.null(columns)&&(!is.numeric(columns)||length(columns)!=1L||is.na(columns)||!is.finite(columns)||columns!=floor(columns)||columns<1||columns>100))stop('DisplayParams.columns requires an integer in 1..100',call.=FALSE)
 for(k in c('gap','min_column','row_height'))if(!is.null(vals[[k]])) {
  v<-vals[[k]];low<-if(k=='gap')0 else 100
  if(!is.numeric(v)||length(v)!=1L||is.na(v)||!is.finite(v)||v<low||v>2000)stop('DisplayParams.',k,' requires finite pixels in ',low,'..2000',call.=FALSE)
 }
 if(!is.null(layout)).pe_display_rows(layout)
 if(!is.null(widths)&&(!is.numeric(widths)||!length(widths)||anyNA(widths)||any(!is.finite(widths)|widths<=0)))stop('DisplayParams.widths requires positive finite weights',call.=FALSE)
 if(!is.null(ids)&&(!is.character(ids)||!length(ids)||anyNA(ids)||any(!grepl('^[A-Za-z][A-Za-z0-9_-]*$',ids))||anyDuplicated(ids)))stop('DisplayParams.ids requires unique letter-led ids',call.=FALSE)
 if(!is.null(height)) {
  ok<-is.numeric(height)&&length(height)==1L&&!is.na(height)&&is.finite(height)&&height>0&&height<=100000
  if(is.character(height)&&length(height)==1L&&!is.na(height))ok<-height=='auto'||(grepl('^[0-9]+(\\.[0-9]+)?px$',height)&&as.numeric(sub('px$','',height))>0)
  if(!ok)stop('DisplayParams.height requires auto, positive pixels, or a px string',call.=FALSE)
 }
 bp<-.pe_display_collection(breakpoints,'pe_display_breakpoint_params','breakpoints');ap<-.pe_display_collection(aspects,'pe_display_aspect_params','aspects')
 if(anyDuplicated(vapply(bp,function(b)b$max_width,integer(1))))stop('Duplicate DisplayParams breakpoint width',call.=FALSE)
 if(anyDuplicated(vapply(ap,function(a)a$id,'')))stop('Duplicate DisplayParams aspect id',call.=FALSE)
 if(!is.null(breakpoints))vals$breakpoints<-stats::setNames(lapply(bp,function(b)b$layout),vapply(bp,function(b)as.character(b$max_width),''))
 if(!is.null(aspects))vals$aspects<-stats::setNames(lapply(ap,function(a)a$ratio),vapply(ap,function(a)a$id,''))
 structure(vals[!vapply(vals,is.null,logical(1))],class='pe_display_params')
}
.pe_display_value <- function(value) {
 if(is.null(value))return(NULL)
 if(!inherits(value,'pe_display_params'))stop('DisplayParams requires DisplayParams(...), not a string or anonymous list',call.=FALSE)
 if(identical(value$type,'single'))'single' else unclass(value)
}

.pe_layout_collection_value <- function(value,name) {
 cls<-if(name=='breakpoints')'pe_display_breakpoint_params' else 'pe_display_aspect_params'
 vals<-.pe_display_collection(value,cls,name)
 keys<-vapply(vals,function(v)if(name=='breakpoints')as.character(v$max_width)else v$id,'')
 if(anyDuplicated(keys))stop('Duplicate layout key',call.=FALSE)
 stats::setNames(lapply(vals,function(v)if(name=='breakpoints')v$layout else v$ratio),keys)
}
GuideParams <- function(heading=NULL,text=NULL,xlim=NULL,ylim=NULL,point=NULL) {
 vals<-Filter(Negate(is.null),as.list(environment()))
 if(!length(vals))stop('GuideParams requires at least one supplied role',call.=FALSE)
 for(k in names(vals)) {
  v<-vals[[k]];n<-if(k=='point')3L else if(k%in%c('xlim','ylim'))2L else 1L
  if(!is.character(v)||length(v)!=n||anyNA(v)||any(!nzchar(v)))stop('GuideParams roles name exact supplied columns',call.=FALSE)
 }
 structure(vals,class='pe_guide_params')
}
.pe_guide_value <- function(value) {
 if(is.null(value))return(NULL)
 if(!inherits(value,'pe_guide_params'))stop('GuideParams requires GuideParams(...), not an anonymous list',call.=FALSE)
 unclass(value)
}
