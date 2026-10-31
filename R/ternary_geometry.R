# Supplied barycentric fractions. Projection is display geometry, not estimation.
vi_ternary <- function(data,a,b,c,id=NULL,labels=c(a,b,c),
                       title="Supplied compositions",color="#2563eb",point_size=11,
                       grid=TRUE,metadata=list(),native=list(),controls=NULL) {
 z<-.vi_scientific_input(data,c(a,b,c),metadata);d<-z$data
 if(any(vapply(c(a,b,c),function(n)any(is.infinite(d[[n]])),logical(1))))
  .vi_data_stop("TERNARY_COORDINATES","coordinates","supply finite coordinates")
 if(!is.null(id)){.vi_columns(d,id);if(length(id)!=1L).vi_data_stop("GEOMETRY_ID","id","select one identity column")}
 if(!is.character(labels)||length(labels)!=3L||anyNA(labels))
  .vi_data_stop("TERNARY_LABELS","labels","supply three component labels in a,b,c order")
 if(!is.numeric(point_size)||length(point_size)!=1L||!is.finite(point_size)||point_size<=0)
  .vi_data_stop("GEOMETRY_STYLE","point_size","supply one positive pixel size")
 h<-sqrt(3)/2
 # One projected native table includes the exact original components; no duplicate payload.
 values<-cbind(d[[b]]+d[[c]]/2,h*d[[c]],d[[a]],d[[b]],d[[c]])
 dimnames(values)<-NULL
 items<-if(is.null(id))values else lapply(seq_len(nrow(d)),function(i)
  list(name=as.character(d[[id]][i]),value=as.list(values[i,])))
 outer<-list(list(coords=list(list(0,0),list(1,0),list(.5,h),list(0,0))))
 guides<-list()
 if(isTRUE(grid))for(t in c(.25,.5,.75))guides<-c(guides,list(
  list(coords=list(list(.5*(1-t),h*(1-t)),list(1-t,0))),
  list(coords=list(list(t,0),list(t+.5*(1-t),h*(1-t)))),
  list(coords=list(list(.5*t,h*t),list(1-.5*t,h*t)))))
 dimensions<-list("display_x","display_y",list(name="component_a",displayName=labels[1]),
  list(name="component_b",displayName=labels[2]),list(name="component_c",displayName=labels[3]))
 series<-list(
  list(id="ternary-boundary",type="lines",coordinateSystem="cartesian2d",polyline=TRUE,silent=TRUE,
   data=outer,lineStyle=list(color="#475569",width=2,opacity=1)),
  list(id="ternary-grid",type="lines",coordinateSystem="cartesian2d",silent=TRUE,
   data=guides,lineStyle=list(color="#94a3b8",width=1,curveness=0,opacity=1)),
  list(id="ternary-corners",type="scatter",silent=TRUE,symbolSize=1,itemStyle=list(color="transparent",opacity=1),
   data=list(list(value=list(0,0),label=list(show=TRUE,formatter=labels[1],position="left",color="#334155",fontWeight="bold")),
    list(value=list(1,0),label=list(show=TRUE,formatter=labels[2],position="right",color="#334155",fontWeight="bold")),
    list(value=list(.5,h),label=list(show=TRUE,formatter=labels[3],position="top",color="#334155",fontWeight="bold")))),
  list(id="supplied-compositions",name="Supplied fractions",type="scatter",dimensions=dimensions,
   encode=list(x=0L,y=1L,tooltip=list(2L,3L,4L)),symbolSize=point_size,
   itemStyle=list(color=color,opacity=.9),emphasis=list(focus="none"),data=items))
 m<-z$metadata;m$geometry<-list(type="supplied_ternary",mapping=list(a=a,b=b,c=c,id=id),
  labels=labels,input_rows=seq_len(nrow(d)),identities=if(is.null(id))NULL else data.table::copy(d[[id]]),
  projection="x=b+c/2; y=sqrt(3)*c/2",contract="Caller supplies fractional barycentric coordinates with a+b+c=1; no sum check, normalization, clamping or estimation is performed.")
 option<-list(animation=FALSE,title=list(text=title),grid=list(left="16%",right="16%",top=85,bottom=55),
  xAxis=list(type="value",min=-.12,max=1.12,show=FALSE),yAxis=list(type="value",min=-.08,max=h+.1,show=FALSE),
  tooltip=list(trigger="item"),series=series)
 chart<-.vi_scientific_finish(option,native,controls,m)
 if(!missing(color)) chart$presentation_native<-.vi_object_merge(list(series=list(
  list(type="lines"),list(type="lines"),list(type="scatter"),
  list(type="scatter",itemStyle=list(color=color)))),chart$presentation_native)
 chart
}
