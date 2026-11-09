# Native families consume supplied observations. No analytical values are inferred.
Radar <- function(dt=NULL,variables=NULL,bounds=NULL,label=NULL,data=NULL,title=NULL,group=NULL,display=NULL,design=NULL,registry=NULL,width=NULL,height=NULL,native=list(),theme=NULL) {
 dt<-.vi_role(dt,data,"data")
 presented<-.vi_present_groups(series=FALSE,roles=c("variables","bounds","label"));if(!is.null(presented))return(presented)
 if(!is.character(variables)||length(variables)<3L||anyNA(variables)||anyDuplicated(variables))stop("VI_RADAR: supply at least three distinct variables",call.=FALSE)
 z<-.vi_scientific_input(dt,variables,list());d<-z$data
 if(!is.list(bounds)||is.null(names(bounds))||!setequal(names(bounds),variables)||anyDuplicated(names(bounds)))stop("VI_RADAR_BOUNDS: explicit bounds required for each variable",call.=FALSE)
 indicators<-lapply(variables,function(n){b<-bounds[[n]]
  if(!is.numeric(b)||length(b)!=2L||any(!is.finite(b))||b[1]>=b[2])stop("VI_RADAR_BOUNDS: increasing finite bounds required",call.=FALSE)
  if(any(!is.finite(d[[n]]))||any(d[[n]]<b[1]|d[[n]]>b[2]))stop("VI_RADAR_BOUNDS: bounds must contain finite values; no clipping",call.=FALSE)
  list(name=n,min=b[1],max=b[2])
 })
 if(!is.null(label)).vi_columns(d,label)
 names_id<-if(is.null(label))paste("Row",seq_len(nrow(d))) else as.character(d[[label]])
 items<-lapply(seq_len(nrow(d)),function(i)list(id=paste0("profile-",i),name=names_id[i],value=lapply(variables,function(n)d[[n]][i])))
 option<-list(animation=FALSE,title=list(text=title),tooltip=list(trigger="item"),radar=list(indicator=indicators,center=list("50%","55%"),radius="60%"),series=list(list(id="supplied-profiles",type="radar",data=items)))
 chart<-vi_chart(option,metadata=c(z$metadata,list(meaning="Supplied profiles on explicit display domains; no normalization or aggregation")))
 if(!is.null(theme)){resolved<-.vi_public_theme(theme,design,registry);design<-resolved$design;registry<-resolved$registry}
 do.call(.vi_public_finish,c(list(chart=chart),mget(c("design","registry","width","height","native"),envir=environment(),inherits=FALSE)))
}

.vi_calendar_days <- function(x) {
 if(inherits(x,"Date"))return(format(x,"%Y-%m-%d"))
 if(!is.character(x)||anyNA(x)||any(!grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}$",x)))stop("VI_CALENDAR_DATE: valid YYYY-MM-DD required",call.=FALSE)
 parsed<-suppressWarnings(as.Date(x,format="%Y-%m-%d"))
 if(anyNA(parsed)||any(format(parsed,"%Y-%m-%d")!=x))stop("VI_CALENDAR_DATE: valid YYYY-MM-DD required",call.=FALSE)
 x
}
Calendar <- function(dt=NULL,date=NULL,value=NULL,data=NULL,date_range=NULL,domain=NULL,title=NULL,group=NULL,display=NULL,design=NULL,registry=NULL,width=NULL,height=NULL,native=list(),theme=NULL) {
 dt<-.vi_role(dt,data,"data")
 presented<-.vi_present_groups(series=FALSE,roles=c("date","value","date_range","domain"));if(!is.null(presented))return(presented)
 z<-if(inherits(dt,"vi_prepared_data"))dt else vi_data_snapshot(dt);d<-z$data;.vi_columns(d,c(date,value))
 days<-.vi_calendar_days(d[[date]])
 if(!length(days)||anyDuplicated(days))stop("VI_CALENDAR_CELL: one supplied row per calendar day required",call.=FALSE)
 vals<-d[[value]]
 if(!.vi_plain_numeric(vals)||any(is.infinite(vals)))stop("VI_CALENDAR_VALUE: finite or missing supplied values required",call.=FALSE)
 limits<-if(is.null(date_range))range(days) else .vi_calendar_days(date_range)
 if(length(limits)!=2L||limits[1]>limits[2]||any(days<limits[1]|days>limits[2]))stop("VI_CALENDAR_RANGE: two bounds must contain the supplied days",call.=FALSE)
 finite<-vals[is.finite(vals)];if(is.null(domain))domain<-if(length(finite))range(finite) else c(0,1)
 if(!is.numeric(domain)||length(domain)!=2L||any(!is.finite(domain))||domain[1]>domain[2])stop("VI_CALENDAR_DOMAIN: finite ordered display bounds required",call.=FALSE)
 option<-list(animation=FALSE,title=list(text=title),tooltip=list(trigger="item"),calendar=list(range=as.list(limits),orient="vertical",left=60,right=30,top=90,bottom=80,cellSize=list("auto","auto")),visualMap=list(min=domain[1],max=domain[2],dimension=1L,orient="horizontal",left="center",bottom=5),series=list(list(id="supplied-days",type="heatmap",coordinateSystem="calendar",dimensions=list("date","value"),encode=list(itemName=0L,value=1L,tooltip=list(0L,1L)),data=lapply(seq_along(days),function(i)list(days[i],vals[i])))))
 chart<-vi_chart(option,metadata=c(z$metadata,list(meaning="Supplied daily values; no resampling, aggregation or missing-day fill")))
 if(!is.null(theme)){resolved<-.vi_public_theme(theme,design,registry);design<-resolved$design;registry<-resolved$registry}
 do.call(.vi_public_finish,c(list(chart=chart),mget(c("design","registry","width","height","native"),envir=environment(),inherits=FALSE)))
}

.pe_calendar_axes <- function(cell) {
 num1 <- function(v) is.numeric(v) && length(v)==1L && is.finite(v)
 if(is.numeric(cell) && length(cell)%in%1:2 && all(is.finite(cell))) return(c("x","y"))
 if(is.list(cell) && length(cell)==2L) {
  a<-cell[[1]]; b<-cell[[2]]
  auto<-function(v) identical(v,"auto")
  if(num1(a)&&num1(b)) return(c("x","y"))
  if(num1(a)&&auto(b)) return("x")
  if(auto(a)&&num1(b)) return("y")
 }
 character()
}
.pe_calendar_items <- function(calendar) {
 if(!is.list(calendar)||!length(calendar)) return(list())
 if(!is.null(names(calendar))) return(list(calendar))
 calendar
}
.pe_release_calendar_fill <- function(option, authored=NULL) {
 if(!is.list(option)||is.null(option$calendar)) return(option)
 items<-.pe_calendar_items(option$calendar)
 many<-is.null(names(option$calendar))
 authored_items<-if(is.null(authored)) list() else .pe_calendar_items(authored)
 stretch<-list(x=c("right","width"), y=c("bottom","height"))
 out<-lapply(seq_along(items), function(i) {
  cal<-items[[i]]
  if(!is.list(cal)) return(cal)
  own<-if(i<=length(authored_items)&&is.list(authored_items[[i]])) authored_items[[i]] else list()
  cell<-if(!is.null(own$cellSize)) own$cellSize else cal$cellSize
  axes<-.pe_calendar_axes(cell)
  if(!length(axes)) return(cal)
  conflicts<-character()
  for(axis in axes) for(key in stretch[[axis]]) if(key%in%names(own)&&!is.null(own[[key]])) conflicts<-c(conflicts,key)
  if(length(conflicts)) stop("VI_CALENDAR: cellSize and ",paste(conflicts,collapse=", ")," cannot both own the calendar. Omit ",paste(conflicts,collapse=", ")," to size each cell, or omit cellSize to fill the frame.",call.=FALSE)
  for(axis in axes) cal[stretch[[axis]]]<-NULL
  cal
 })
 option$calendar<-if(isTRUE(many)) out else out[[1L]]
 option
}

Tree <- function(dt=NULL,id="id",parent="parent",label=NULL,value=NULL,data=NULL,orient="LR",layout="orthogonal",title=NULL,group=NULL,display=NULL,design=NULL,registry=NULL,width=NULL,height=NULL,native=list(),theme=NULL) {
 dt<-.vi_role(dt,data,"data")
 presented<-.vi_present_groups(series=FALSE,roles=c("id","parent","label","value","orient","layout"));if(!is.null(presented))return(presented)
 if(!orient%in%c("LR","RL","TB","BT")||!layout%in%c("orthogonal","radial"))stop("VI_TREE_LAYOUT: native orientation/layout required",call.=FALSE)
 z<-if(inherits(dt,"vi_prepared_data"))dt else vi_data_snapshot(dt);d<-z$data;.vi_columns(d,c(id,parent,label,value))
 ids<-d[[id]];parents<-d[[parent]];names_id<-if(is.null(label))ids else d[[label]]
 if(!length(ids)||!is.character(ids)||!is.character(names_id)||anyNA(ids)||anyNA(names_id)||any(!nzchar(ids))||any(!nzchar(names_id))||anyDuplicated(ids))stop("VI_TREE_ID: unique text ids and nonempty labels required",call.=FALSE)
 if(any(!is.na(parents)&!parents%in%ids))stop("VI_TREE_PARENT: every parent must be missing or a supplied id",call.=FALSE)
 parent_at<-match(parents,ids);done<-logical(length(ids))
 for(start in seq_along(ids)) {
  trail<-integer();at<-start
  while(!is.na(at)&&!done[at]) {
   if(at%in%trail)stop("VI_TREE_CYCLE: parent links contain a cycle",call.=FALSE)
   trail<-c(trail,at);at<-parent_at[at]
  }
  done[trail]<-TRUE
 }
 values<-if(is.null(value))NULL else d[[value]]
 if(!is.null(values)&&(!.vi_plain_numeric(values)||any(is.infinite(values))))stop("VI_TREE_VALUE: finite or missing annotations required",call.=FALSE)
 children<-lapply(seq_along(ids),function(i)which(!is.na(parent_at)&parent_at==i))
 make<-function(i) {
  node<-list(id=ids[i],name=names_id[i],children=lapply(children[[i]],make))
  if(!is.null(values))node$value<-values[i]
  node
 }
 roots<-lapply(which(is.na(parent_at)),make)
 option<-list(animation=FALSE,title=list(text=title),tooltip=list(trigger="item"),series=list(list(id="supplied-tree",type="tree",data=roots,orient=orient,layout=layout,expandAndCollapse=TRUE,initialTreeDepth=-1L,roam=TRUE,top=90,bottom=55,left=65,right=65,label=list(show=TRUE),leaves=list(label=list(show=TRUE)))))
 chart<-vi_chart(option,metadata=c(z$metadata,list(meaning="Explicit parent links and optional node annotations; no subtree sums")))
 if(!is.null(theme)){resolved<-.vi_public_theme(theme,design,registry);design<-resolved$design;registry<-resolved$registry}
 do.call(.vi_public_finish,c(list(chart=chart),mget(c("design","registry","width","height","native"),envir=environment(),inherits=FALSE)))
}

Bar3D <- function(dt=NULL,x=NULL,y=NULL,z=NULL,id=NULL,data=NULL,title=NULL,group=NULL,display=NULL,design=NULL,registry=NULL,width=NULL,height=NULL,native=list(),theme=NULL) {
 dt<-.vi_role(dt,data,"data")
 presented<-.vi_present_groups(series=FALSE,roles=c("x","y","z","id"));if(!is.null(presented))return(presented)
 input<-.vi_scientific_input(dt,c(x,y,z),list());d<-input$data
 for(n in c(x,y,z))if(any(!is.finite(d[[n]])))stop("VI_BAR3D_VALUE: finite coordinates required",call.=FALSE)
 if(anyDuplicated(d[,c(x,y),with=FALSE]))stop("VI_BAR3D_CELL: duplicate positions; no aggregation inferred",call.=FALSE)
 if(!is.null(id)).vi_columns(d,id)
 items<-lapply(seq_len(nrow(d)),function(i){v<-list(d[[x]][i],d[[y]][i],d[[z]][i]);if(is.null(id))v else list(id=as.character(d[[id]][i]),name=as.character(d[[id]][i]),value=v)})
 option<-list(animation=FALSE,title=list(text=title),grid3D=list(viewControl=list(projection="perspective")),xAxis3D=list(type="value",name=x),yAxis3D=list(type="value",name=y),zAxis3D=list(type="value",name=z),series=list(list(id="supplied-bars-3d",type="bar3D",coordinateSystem="cartesian3D",shading="lambert",animation=FALSE,data=items)))
 # Use the same existing supplied-span display rule as the other GL families.
 # Coordinates and native axis values stay untouched; caller grid3D wins later.
 option$grid3D<-.vi_object_merge(.vi_spatial_box(d[[x]],d[[y]],d[[z]]),option$grid3D)
 if(is.null(height))height<-720
 chart<-vi_chart(option,metadata=c(input$metadata,list(meaning="Supplied numeric positions and signed heights; no bins or aggregation")))
 if(!is.null(theme)){resolved<-.vi_public_theme(theme,design,registry);design<-resolved$design;registry<-resolved$registry}
 do.call(.vi_public_finish,c(list(chart=chart),mget(c("design","registry","width","height","native"),envir=environment(),inherits=FALSE)))
}
