# Supplied scientific geometry adapters, coordinated with Codex. Native ECharts
# draws the geometry; no fitting, density, contours or vector integration here.
.vi_scientific_input <- function(data,columns,metadata) {
  if(inherits(data,"vi_prepared_data")) {
    vi_validate_data_structure(data)
    if(length(metadata)).vi_data_stop("METADATA_REPLACEMENT","metadata","prepared input retains its metadata")
    metadata <- data$metadata;data <- data$data
  }
  .vi_table_check(data)
  if(any(vapply(columns,function(n)!is.character(n)||length(n)!=1L||is.na(n)||!nzchar(n),logical(1))))
    .vi_data_stop("GEOMETRY_MAPPING","coordinates","select one column per coordinate")
  for(n in unique(columns)) {
    .vi_columns(data,n)
    if(!.vi_plain_numeric(data[[n]]))
      .vi_data_stop("GEOMETRY_TYPE",n,"geometry coordinates require plain numeric storage")
    if(anyNA(data[[n]]))
      .vi_data_stop("MISSING_GEOMETRY",n,"supply separate complete paths or endpoints; missing coordinates cannot define a segment")
  }
  list(data=data,metadata=metadata)
}
.vi_scientific_option <- function(series,title,x_label,y_label,xlim,ylim) {
  # Inside zoom and a bottom slider are available through native=.
  # They are not on by default: a slider sits on the axis name.
  # Legend top 60 sits under a one-line provenance subtitle; grid top clears it.
  list(animation=FALSE,title=list(text=title),
    grid=list(left=28,right=28,top=96,bottom=52,containLabel=TRUE),
    xAxis=list(type="value",min=xlim[1],max=xlim[2],name=x_label,nameLocation="middle",nameGap=32,scale=TRUE),
    yAxis=list(type="value",min=ylim[1],max=ylim[2],name=y_label,nameLocation="middle",nameGap=40,scale=TRUE),
    tooltip=list(trigger="item"),legend=list(top=60),
    series=series)
}
.vi_scientific_finish <- function(option,native,controls,metadata) {
  if(!is.list(native)||is.data.frame(native)||(length(native)&&is.null(names(native))))
    .vi_data_stop("INVALID_OPTIONS","native","use a named native option list")
  merge_options <- function(base, override) {
    for(n in names(override)) {
      value <- override[[n]]
      if(is.list(value) && length(value) && !is.null(names(value)) &&
         is.list(base[[n]]) && !is.null(names(base[[n]])))
        base[n] <- list(merge_options(base[[n]],value))
      else base[n] <- list(value)
    }
    base
  }
  chart<-vi_chart(merge_options(option,native),controls,metadata=metadata)
  chart$presentation_native<-native
  # The scene plate is the generated frame. An explicit component rectangle
  # or an explicit color-scale position stays where the caller put it.
  if(isTRUE(chart$option$viSpatialPlate)&&is.list(native$grid3D)&&any(c("left","width","height") %in% names(native$grid3D)))
    chart$option$viSpatialPlate <- FALSE
  if(isTRUE(chart$option$viSpatialScale)&&is.list(native$visualMap)) {
    vm <- native$visualMap
    if(is.null(names(vm))&&length(vm)) vm <- vm[[1L]]
    if(is.list(vm)&&any(c("left","right","top","bottom","orient") %in% names(vm)))
      chart$option$viSpatialScale <- FALSE
  }
  chart
}
vi_vector_field <- function(data,x,y,xend,yend,id=NULL,title=NULL,
                            x_label=x,y_label=y,color="#1d4e89",width=1.5,
                            arrow_size=8,xlim=NULL,ylim=NULL,native=list(),controls=NULL,metadata=list(),aspect="equal") {
  if(!is.character(aspect)||length(aspect)!=1L||!aspect%in%c("equal","auto"))stop("Vectors.aspect requires equal or auto",call.=FALSE)
  z <- .vi_scientific_input(data,c(x,y,xend,yend),metadata);d <- z$data
  if(!is.null(id)).vi_columns(d,id)
  if(!is.null(id)&&length(id)!=1L).vi_data_stop("GEOMETRY_ID","id","select one supplied identity column")
  if(is.null(xlim))xlim <- if(nrow(d))range(d[[x]],d[[xend]]) else c(0,1)
  if(is.null(ylim))ylim <- if(nrow(d))range(d[[y]],d[[yend]]) else c(0,1)
  items <- lapply(seq_len(nrow(d)),function(i)list(id=paste0("vector-",i),
    name=if(is.null(id))as.character(i) else as.character(d[[id]][i]),
    coords=list(list(d[[x]][i],d[[y]][i]),list(d[[xend]][i],d[[yend]][i]))))
  s <- list(id="supplied-vectors",name="Supplied vectors",type="lines",coordinateSystem="cartesian2d",
    polyline=FALSE,large=FALSE,symbol=list("none","arrow"),symbolSize=arrow_size,
    lineStyle=list(color=color,width=width,opacity=.9,curveness=0),data=items,
    tooltip=list(formatter=.vi_js("function(p){var d=p.data;var n=String(d.name).replace(/[&<>\"]/g,function(c){return {'&':'&amp;','<':'&lt;','>':'&gt;','\"':'&quot;'}[c];});return n+'<br>Start: ('+d.coords[0].join(', ')+')<br>End: ('+d.coords[1].join(', ')+')';}")))
  m <- z$metadata;m$geometry <- list(type="supplied_vector_endpoints",
    mapping=list(x=x,y=y,xend=xend,yend=yend,id=id),input_rows=seq_len(nrow(d)),
    identities=if(is.null(id))NULL else data.table::copy(d[[id]]),
    interpolation="visual segment only; no analytical intermediate states")
  option<-.vi_scientific_option(list(s),title,x_label,y_label,xlim,ylim)
  option$viEqualUnit<-identical(aspect,"equal")
  chart<-.vi_scientific_finish(option,native,controls,m)
  if(!missing(color))chart$presentation_native<-.vi_object_merge(list(series=list(list(type="lines",lineStyle=list(color=color)))),native)
  chart
}
vi_contour_geometry <- function(data,x,y,path,level,title=NULL,x_label=x,y_label=y,
                                colors=c("#1d4e89","#e07a2f","#0e8f7a","#6b46c1"),
                                width=2,xlim=NULL,ylim=NULL,native=list(),controls=NULL,metadata=list(),
                                points=NULL,point_x=x,point_y=y,point_id=NULL,kind=NULL,
                                point_size=5,point_color="#475569") {
  z <- .vi_scientific_input(data,c(x,y),metadata);d <- z$data
  auto_x<-is.null(xlim);auto_y<-is.null(ylim)
  if(!is.null(kind)&&(!is.character(kind)||length(kind)!=1L||is.na(kind)))
    .vi_data_stop("GEOMETRY_MEANING","kind","supply one description or NULL")
  .vi_columns(d,path);.vi_columns(d,level)
  if(length(level)!=1L||level%in%path)
    .vi_data_stop("GEOMETRY_MAPPING","path/level","select path keys and one separate supplied level column")
  if(!is.character(colors)||!length(colors)||anyNA(colors))
    .vi_data_stop("GEOMETRY_STYLE","colors","supply at least one display color")
  # Project only the keys and coordinates; data.table grouping preserves typed
  # tuples, path first occurrence and supplied vertex order.
  if(is.null(xlim))xlim <- if(nrow(d))range(d[[x]]) else c(0,1)
  if(is.null(ylim))ylim <- if(nrow(d))range(d[[y]]) else c(0,1)
  cols <- unique(c(path,level,x,y))
  dt <- if(data.table::is.data.table(d))d[,cols,with=FALSE] else data.table::as.data.table(d[cols])
  g <- dt[,list(list(.I)),by=c(level,path)]
  rowsets <- g[[ncol(g)]]
  if(any(lengths(rowsets)<2L))
    .vi_data_stop("GEOMETRY_PATH","path","each supplied path needs at least two vertices")
  levels <- unique(dt[,level,with=FALSE])
  level_index <- levels[g,on=level,which=TRUE]
  series <- lapply(seq_len(nrow(levels)),function(j) {
    ii <- which(level_index==j)
    items <- lapply(ii,function(i) {
      r <- rowsets[[i]]
      list(id=paste0("path-",i),name=paste(as.character(unlist(g[i,path,with=FALSE])),collapse=" / "),
        value=as.character(g[[level]][i]),coords=lapply(r,function(k)list(dt[[x]][k],dt[[y]][k])))
    })
    list(id=paste0("level-",j),name=if(is.null(kind))as.character(levels[[level]][j]) else paste(kind,"/ supplied level",levels[[level]][j]),type="lines",
      coordinateSystem="cartesian2d",polyline=TRUE,large=FALSE,
      lineStyle=list(color=colors[(j-1L)%%length(colors)+1L],width=width,opacity=1),data=items)
  })
  m <- z$metadata;m$geometry <- list(type="supplied_contour_vertices",mapping=list(x=x,y=y,path=path,level=level),
    paths=list(keys=data.table::copy(g[,c(level,path),with=FALSE]),input_rows=rowsets),interpolation="visual connections only; vertices and closure are supplied")
  if(!is.null(kind))m$geometry$kind<-kind
  if(!is.null(points)) {
    p<-.vi_scientific_input(points,c(point_x,point_y),list());pd<-p$data
    if(any(is.infinite(pd[[point_x]]))||any(is.infinite(pd[[point_y]])))
      .vi_data_stop("GEOMETRY_TYPE","points","supply finite point coordinates")
    if(!is.null(point_id)){.vi_columns(pd,point_id);if(length(point_id)!=1L).vi_data_stop("GEOMETRY_ID","point_id","select one identity column")}
    if(!is.numeric(point_size)||length(point_size)!=1L||!is.finite(point_size)||point_size<=0)
      .vi_data_stop("GEOMETRY_STYLE","point_size","supply one positive pixel size")
    values<-cbind(pd[[point_x]],pd[[point_y]]);dimnames(values)<-NULL
    items<-if(is.null(point_id))values else lapply(seq_len(nrow(pd)),function(i)
      list(name=as.character(pd[[point_id]][i]),value=as.list(values[i,])))
    series[[length(series)+1L]]<-list(id="supplied-contour-points",name="Supplied draws",type="scatter",
      dimensions=list(point_x,point_y),encode=list(x=0L,y=1L,tooltip=list(0L,1L)),
      symbolSize=point_size,itemStyle=list(color=point_color,opacity=.75),emphasis=list(focus="none"),data=items)
    m$geometry$points<-list(mapping=list(x=point_x,y=point_y,id=point_id),input_rows=seq_len(nrow(pd)),
      identities=if(is.null(point_id))NULL else data.table::copy(pd[[point_id]]),metadata=p$metadata,
      relationship="Supplied overlay only; no inferred containment, pairing, probability mass or coverage.")
    if(auto_x&&nrow(pd))xlim<-range(c(d[[x]],pd[[point_x]]))
    if(auto_y&&nrow(pd))ylim<-range(c(d[[y]],pd[[point_y]]))
  }
  .vi_scientific_finish(.vi_scientific_option(series,title,x_label,y_label,xlim,ylim),native,controls,m)
}
