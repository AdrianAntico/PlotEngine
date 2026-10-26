# Cartesian 3D adapters over the vendored echarts-gl 2.1.0. The ECharts 6.1.0
# pin is unchanged. A surface is one complete rectangular grid. A path keeps
# supplied vertex order. A vector is the two supplied endpoints. A density is
# a supplied column drawn as point color or size, not a volume.
.vi_spatial_palette <- c("#1d4e89","#e07a2f","#0e8f7a","#c43b52","#6b46c1","#3c7ea6","#c4962c","#4a6741")
.vi_spatial_ramp <- c("#d6e4f0","#1d4e89","#e07a2f")
.vi_spatial_column <- function(data,name,field) {
  if(is.null(name))return(NULL)
  .vi_columns(data,name,field)
  if(length(name)!=1L).vi_data_stop("GEOMETRY_MAPPING",field,"select one column")
  if(!.vi_plain_numeric(data[[name]]))
    .vi_data_stop("GEOMETRY_TYPE",field,"this column requires plain numeric storage")
  if(anyNA(data[[name]])||any(is.infinite(data[[name]])))
    .vi_data_stop("MISSING_GEOMETRY",field,"supply finite numbers; missing coordinates are not filled")
  data[[name]]
}
.vi_spatial_limits <- function(values,limits,field) {
  if(is.null(limits))return(if(length(values))NULL else c(0,1))
  if(!is.numeric(limits)||length(limits)!=2L||anyNA(limits)||any(is.infinite(limits))||limits[2]<limits[1])
    .vi_data_stop("GEOMETRY_LIMITS",field,"supply a finite min,max pair")
  limits
}
.vi_spatial_axis <- function(label,limits,readings=NULL) {
  # nameGap is in the same world units as the box, not pixels. A large
  # gap projects the title outside the view. Axis labels rotate with the camera.
  ax <- list(type="value",name=if(is.null(label))"" else label,scale=TRUE,nameGap=18,
    axisLabel=list(margin=10,hideOverlap=TRUE),
    nameTextStyle=list(fontSize=13,fontWeight="600"))
  if(!is.null(readings)) {
    ax <- .vi_axis_reading(ax,.vi_reading_policy(readings))
    finite <- readings[is.finite(readings)]
    if(length(finite) >= 2L) {
      span <- diff(range(finite))
      scale <- max(abs(finite))
      # A quiet span still receives one full reading. Fewer ticks keep those
      # readings from stacking on the projected axis.
      if(is.finite(span) && is.finite(scale) && scale > 0 && span / scale < 0.02) ax$splitNumber <- 4L
    }
  }
  if(!is.null(limits)){ax$min<-limits[1];ax$max<-limits[2]}
  ax
}
.vi_spatial_label_room <- function(readings, floor = 88L) {
  finite <- readings[is.finite(readings)]
  if(!length(finite)) return(as.integer(floor))
  policy <- .vi_reading_policy(finite)
  ends <- range(finite)
  labels <- c(.vi_reading_label(ends[[1L]], policy), .vi_reading_label(ends[[2L]], policy))
  chars <- max(nchar(labels), 1L, na.rm = TRUE)
  as.integer(max(as.integer(floor), min(176L, 56L + chars * 10L)))
}
.vi_spatial_matrix <- function(...) {
  m <- cbind(...)
  dimnames(m) <- NULL
  m
}
.vi_spatial_scene <- function(series,title,x_label,y_label,z_label,xlim,ylim,zlim,legend=FALSE,visual=NULL,shadow=FALSE,controls=NULL,x_readings=NULL,y_readings=NULL,z_readings=NULL) {
  # The GL axis-name offset for x and y lands inside the box. Those titles
  # sit in the margin. The z title stays on the axis, where it is readable.
  theme <- if(is.null(controls)||is.null(controls$theme))"" else controls$theme
  dark <- grepl("dark|midnight", theme, ignore.case=TRUE)
  ink <- if(dark)"#e8eef6" else "#5c6b80"
  font <- "600 13px \"Segoe UI\", system-ui, sans-serif"
  z_room <- .vi_spatial_label_room(z_readings, 88L)
  option <- list(
    animation=FALSE,
    tooltip=list(trigger="item"),
    xAxis3D=.vi_spatial_axis(NULL,xlim,x_readings),
    yAxis3D=.vi_spatial_axis(NULL,ylim,y_readings),
    zAxis3D=.vi_spatial_axis(z_label,zlim,z_readings),
    grid3D=list(
      top=72,bottom=46,left=z_room,right=if(is.null(visual))48 else 112,
      boxWidth=120,boxDepth=120,boxHeight=84,
      axisPointer=list(show=TRUE,lineStyle=list(color="#1d4e89")),
      light=list(
        main=list(intensity=1.15,shadow=shadow,shadowQuality="medium",alpha=40,beta=35),
        ambient=list(intensity=0.5)
      ),
      viewControl=list(
        projection="perspective",autoRotate=FALSE,damping=0.82,
        rotateSensitivity=1,zoomSensitivity=1,panSensitivity=1,
        alpha=24,beta=40,distance=180,minDistance=40,maxDistance=480
      )
    ),
    series=series
  )
  if(dark) {
    option$backgroundColor <- "#0f172a"
    option$grid3D$environment <- "#0f172a"
    for(key in c("xAxis3D","yAxis3D","zAxis3D")) {
      option[[key]]$axisLabel$color <- ink
      option[[key]]$nameTextStyle$color <- ink
      option[[key]]$axisLine <- list(lineStyle=list(color="#94a3b8"))
      option[[key]]$splitLine <- list(lineStyle=list(color="#4b6078"))
    }
  }
  if(!is.null(title))option$title <- list(text=title)
  option$legend <- list(show=legend,top=36)
  margin_title <- function(text,position) if(is.null(text)||!nzchar(text))NULL else c(position,list(type="text",style=list(text=text,fill=ink,font=font)))
  graphic <- Filter(Negate(is.null),list(
    margin_title(x_label,list(left="center",bottom=8)),
    margin_title(y_label,list(right=if(is.null(visual))16 else 120,bottom=28))
  ))
  if(length(graphic))option$graphic <- graphic
  if(!is.null(visual))option$visualMap <- visual
  if(is.null(option$media))option$media <- .vi_spatial_media(x_label, y_label, ink = ink, font = font, label_room = z_room)
  # Explicit native opt-in enables matched-vertex paint. Ordinary updates keep
  # supplied coordinates in native readback until the public motion boundary is qualified.
  option$viVisualMotion <- FALSE
  option
}
.vi_spatial_visual <- function(values,dimension,series_index) {
  precision <- .vi_visual_precision(min(values), max(values))
  list(show=TRUE,calculable=precision<=2L,dimension=as.integer(dimension),seriesIndex=series_index,
    min=min(values),max=max(values),text=.vi_endpoint_text(min(values),max(values)),
    precision=precision,
    orient="vertical",right=12,top="middle",
    inRange=list(color=.vi_spatial_ramp))
}
.vi_spatial_pixels <- function(values,size_range) {
  if(is.null(size_range)) {
    if(any(values<=0)).vi_data_stop("GEOMETRY_STYLE","size","pixel sizes must be positive; or supply size_range")
    return(values)
  }
  if(!is.numeric(size_range)||length(size_range)!=2L||anyNA(size_range)||any(is.infinite(size_range))||any(size_range<=0)||size_range[2]<size_range[1])
    .vi_data_stop("GEOMETRY_STYLE","size_range","supply two positive pixel sizes, low then high, or NULL to use the column as pixels")
  lo <- min(values);hi <- max(values)
  if(hi==lo)rep(mean(size_range),length(values)) else size_range[1]+(values-lo)/(hi-lo)*(size_range[2]-size_range[1])
}
vi_points_3d <- function(data,x,y,z,color=NULL,size=NULL,id=NULL,title=NULL,
                         x_label=x,y_label=y,z_label=z,point_size=10,size_range=c(6,22),
                         xlim=NULL,ylim=NULL,zlim=NULL,native=list(),controls=NULL,metadata=list()) {
  zcol <- .vi_scientific_input(data,c(x,y,z),metadata);d <- zcol$data
  color_values <- .vi_spatial_column(d,color,"color")
  size_values <- .vi_spatial_column(d,size,"size")
  if(!is.null(id)){.vi_columns(d,id);if(length(id)!=1L).vi_data_stop("GEOMETRY_ID","id","select one supplied identity column")}
  if(!is.numeric(point_size)||length(point_size)!=1L||is.na(point_size)||!is.finite(point_size)||point_size<=0)
    .vi_data_stop("GEOMETRY_STYLE","point_size","supply one positive point size in pixels")
  pixels <- if(is.null(size_values))NULL else .vi_spatial_pixels(size_values,size_range)
  xv <- d[[x]];yv <- d[[y]];zv <- d[[z]]
  use_objects <- !is.null(pixels)||!is.null(id)
  items <- if(!nrow(d)) list() else if(!use_objects) {
    if(is.null(color_values)).vi_spatial_matrix(xv,yv,zv) else .vi_spatial_matrix(xv,yv,zv,color_values)
  } else {
    names_id <- if(is.null(id))NULL else as.character(d[[id]])
    lapply(seq_len(nrow(d)),function(i){
      value <- list(xv[i],yv[i],zv[i])
      if(!is.null(color_values))value[[4]] <- color_values[i]
      item <- list(value=value)
      if(!is.null(pixels))item$symbolSize <- pixels[i]
      if(!is.null(names_id)){item$name <- names_id[i];item$id <- names_id[i]}
      item
    })
  }
  series <- list(list(
    id="supplied-points",name=if(is.null(color))z else color,type="scatter3D",coordinateSystem="cartesian3D",
    symbolSize=point_size,selectedMode="single",
    itemStyle=if(is.null(color_values))list(color="#1d4e89",opacity=.9) else list(opacity=.9),
    emphasis=list(itemStyle=list(opacity=1),label=list(show=FALSE)),
    animation=FALSE,animationDurationUpdate=0,data=items
  ))
  visual <- if(is.null(color_values)||!length(color_values))NULL else .vi_spatial_visual(color_values,3L,0L)
  m <- zcol$metadata
  m$geometry <- list(type="supplied_points",mapping=list(x=x,y=y,z=z,color=color,size=size,id=id),
    input_rows=seq_len(nrow(d)),identities=if(is.null(id))NULL else data.table::copy(d[[id]]),
    size=if(is.null(size_values))"constant" else if(is.null(size_range))"supplied pixel size" else "linear visual scale of the supplied column",
    interpolation="none; points are the supplied rows",
    motion="matched vertices may glide between supplied frames; that paint is visual and the frame option stays supplied")
  .vi_scientific_finish(.vi_spatial_scene(series,title,x_label,y_label,z_label,
    .vi_spatial_limits(xv,xlim,"xlim"),.vi_spatial_limits(yv,ylim,"ylim"),.vi_spatial_limits(zv,zlim,"zlim"),
    legend=FALSE,visual=visual,shadow=FALSE,controls=controls,x_readings=xv,y_readings=yv,z_readings=zv),native,controls,m)
}
vi_surface_3d <- function(data,x,y,z,color=NULL,title=NULL,x_label=x,y_label=y,z_label=z,
                          xlim=NULL,ylim=NULL,zlim=NULL,native=list(),controls=NULL,metadata=list()) {
  zcol <- .vi_scientific_input(data,c(x,y,z),metadata);d <- zcol$data
  color_values <- .vi_spatial_column(d,color,"color")
  xv <- d[[x]];yv <- d[[y]];zv <- d[[z]]
  series <- list()
  rows <- integer()
  shape <- NULL
  paint <- zv
  if(nrow(d)) {
    xs <- unique(xv);ys <- unique(yv)
    if(length(xs)<2L||length(ys)<2L)
      .vi_data_stop("SURFACE_GRID","x/y","a surface needs at least two distinct x values and two distinct y values; use vi_points_3d or vi_path_3d for a lower-dimensional sample")
    pairs <- data.table::data.table(V1=xv,V2=yv)
    if(anyDuplicated(pairs,by=c("V1","V2")))
      .vi_data_stop("SURFACE_GRID","x/y","each x,y pair must occur once; missing cells are not filled")
    # y is the row, x is the column. dataShape is c(rows, columns).
    key <- data.table::data.table(V1=rep(xs,times=length(ys)),V2=rep(ys,each=length(xs)))
    src <- data.table::data.table(V1=xv,V2=yv,i=seq_len(nrow(d)))
    rows <- src[key,i,on=c("V1","V2"),mult="first"]
    if(length(rows)!=nrow(key)||anyNA(rows))
      .vi_data_stop("SURFACE_GRID","x/y","supply one z at every combination of the distinct x and y values; use vi_points_3d for an incomplete sample")
    ordered_z <- zv[rows]
    ordered_color <- if(is.null(color_values))NULL else color_values[rows]
    pts <- if(is.null(ordered_color)).vi_spatial_matrix(key$V1,key$V2,ordered_z) else .vi_spatial_matrix(key$V1,key$V2,ordered_z,ordered_color)
    shape <- as.integer(c(length(ys),length(xs)))
    paint <- if(is.null(ordered_color))ordered_z else ordered_color
    series <- list(list(
      id="supplied-surface",name=if(is.null(color))z else color,type="surface",
      data=pts,dataShape=shape,shading="lambert",
      wireframe=list(show=TRUE,lineStyle=list(width=.6,color="rgba(71,85,105,0.28)")),
      animation=FALSE,animationDurationUpdate=0
    ))
  }
  visual <- if(!length(paint)||!nrow(d))NULL else .vi_spatial_visual(paint,if(is.null(color_values))2L else 3L,0L)
  m <- zcol$metadata
  m$geometry <- list(type="supplied_surface_grid",mapping=list(x=x,y=y,z=z,color=color),
    data_shape=shape,input_rows=rows,
    interpolation="none; each quad joins four supplied grid nodes",
    motion="matched vertices may glide between supplied frames; that paint is visual and the frame option stays supplied")
  .vi_scientific_finish(.vi_spatial_scene(series,title,x_label,y_label,z_label,
    .vi_spatial_limits(xv,xlim,"xlim"),.vi_spatial_limits(yv,ylim,"ylim"),.vi_spatial_limits(zv,zlim,"zlim"),
    legend=FALSE,visual=visual,shadow=TRUE,controls=controls,x_readings=xv,y_readings=yv,z_readings=zv),native,controls,m)
}
vi_path_3d <- function(data,x,y,z,path,color=NULL,title=NULL,x_label=x,y_label=y,z_label=z,
                       colors=.vi_spatial_palette,width=3,xlim=NULL,ylim=NULL,zlim=NULL,
                       native=list(),controls=NULL,metadata=list()) {
  zcol <- .vi_scientific_input(data,c(x,y,z),metadata);d <- zcol$data
  .vi_columns(d,path)
  if(!length(path)||any(path %in% c(x,y,z)))
    .vi_data_stop("GEOMETRY_MAPPING","path","select path keys separate from the coordinates")
  color_values <- .vi_spatial_column(d,color,"color")
  if(!is.character(colors)||!length(colors)||anyNA(colors))
    .vi_data_stop("GEOMETRY_STYLE","colors","supply at least one display color")
  if(!is.numeric(width)||length(width)!=1L||is.na(width)||!is.finite(width)||width<=0)
    .vi_data_stop("GEOMETRY_STYLE","width","supply one positive line width")
  series <- list();rowsets <- list();keys <- NULL
  if(nrow(d)) {
    # First appearance, not alphabetical order. Vertex order inside a path stays as supplied.
    key <- do.call(paste,c(lapply(path,function(n)as.character(d[[n]])),list(sep="\r")))
    groups <- unique(key)
    rowsets <- lapply(groups,function(g)which(key==g))
    if(any(lengths(rowsets)<2L))
      .vi_data_stop("GEOMETRY_PATH","path","each supplied path needs at least two vertices")
    first <- vapply(rowsets,`[`,integer(1),1L)
    keys <- data.table::as.data.table(stats::setNames(lapply(path,function(n)d[[n]][first]),path))
    series <- lapply(seq_along(rowsets),function(i){
      r <- rowsets[[i]]
      pts <- if(is.null(color_values)).vi_spatial_matrix(d[[x]][r],d[[y]][r],d[[z]][r]) else .vi_spatial_matrix(d[[x]][r],d[[y]][r],d[[z]][r],color_values[r])
      item <- list(id=paste0("path:", groups[[i]]),name=paste(as.character(unlist(keys[i])),collapse=" / "),
        type="line3D",coordinateSystem="cartesian3D",data=pts,
        lineStyle=list(width=width),animation=FALSE,animationDurationUpdate=0)
      if(is.null(color_values))item$lineStyle$color <- colors[(i-1L)%%length(colors)+1L]
      item
    })
  }
  visual <- if(is.null(color_values)||!nrow(d))NULL else .vi_spatial_visual(color_values,3L,as.list(seq_along(series)-1L))
  m <- zcol$metadata
  m$geometry <- list(type="supplied_paths",mapping=list(x=x,y=y,z=z,path=path,color=color),
    paths=list(keys=if(is.null(keys))data.table::data.table() else data.table::copy(keys),input_rows=rowsets),
    interpolation="visual connections only; vertex order is supplied",
    motion="matched vertices may glide between supplied frames; that paint is visual and the frame option stays supplied")
  .vi_scientific_finish(.vi_spatial_scene(series,title,x_label,y_label,z_label,
    .vi_spatial_limits(d[[x]],xlim,"xlim"),.vi_spatial_limits(d[[y]],ylim,"ylim"),.vi_spatial_limits(d[[z]],zlim,"zlim"),
    legend=length(series)>1L,visual=visual,shadow=FALSE,controls=controls,
    x_readings=d[[x]],y_readings=d[[y]],z_readings=d[[z]]),native,controls,m)
}
vi_vectors_3d <- function(data,x,y,z,xend,yend,zend,id=NULL,title=NULL,
                          x_label=x,y_label=y,z_label=z,color="#1d4e89",width=2,
                          xlim=NULL,ylim=NULL,zlim=NULL,native=list(),controls=NULL,metadata=list()) {
  zcol <- .vi_scientific_input(data,c(x,y,z,xend,yend,zend),metadata);d <- zcol$data
  if(!is.null(id)){.vi_columns(d,id);if(length(id)!=1L).vi_data_stop("GEOMETRY_ID","id","select one supplied identity column")}
  if(!is.character(color)||length(color)!=1L||is.na(color)||!nzchar(color))
    .vi_data_stop("GEOMETRY_STYLE","color","supply one display color")
  if(!is.numeric(width)||length(width)!=1L||is.na(width)||!is.finite(width)||width<=0)
    .vi_data_stop("GEOMETRY_STYLE","width","supply one positive line width")
  # echarts-gl lines3D lays out globe and geo3D only. Each cartesian vector is
  # its own line3D of the two supplied endpoints, with a mark on the end.
  # A supplied id is the series identity, so a later frame can glide that vector.
  names_id <- if(is.null(id))as.character(seq_len(nrow(d))) else as.character(d[[id]])
  if(!is.null(id)&&anyDuplicated(names_id))
    .vi_data_stop("GEOMETRY_ID","id","each supplied vector id must be unique")
  series <- lapply(seq_len(nrow(d)),function(i)list(
    id=if(is.null(id))paste0("vector-",i) else paste0("vector:",names_id[i]),
    name=names_id[i],type="line3D",coordinateSystem="cartesian3D",
    data=.vi_spatial_matrix(c(d[[x]][i],d[[xend]][i]),c(d[[y]][i],d[[yend]][i]),c(d[[z]][i],d[[zend]][i])),
    lineStyle=list(width=width,color=color),animation=FALSE,animationDurationUpdate=0
  ))
  if(nrow(d))series[[length(series)+1L]] <- list(
    id="supplied-vector-ends",name="Endpoints",type="scatter3D",coordinateSystem="cartesian3D",
    symbolSize=8,itemStyle=list(color=color,opacity=1),
    data=.vi_spatial_matrix(d[[xend]],d[[yend]],d[[zend]]),
    animation=FALSE,animationDurationUpdate=0
  )
  m <- zcol$metadata
  m$geometry <- list(type="supplied_vector_endpoints",
    mapping=list(x=x,y=y,z=z,xend=xend,yend=yend,zend=zend,id=id),
    input_rows=seq_len(nrow(d)),identities=if(is.null(id))NULL else data.table::copy(d[[id]]),
    interpolation="visual segment only; no analytical intermediate states",
    motion="matched vertices may glide between supplied frames; that paint is visual and the frame option stays supplied")
  .vi_scientific_finish(.vi_spatial_scene(series,title,x_label,y_label,z_label,
    .vi_spatial_limits(c(d[[x]],d[[xend]]),xlim,"xlim"),
    .vi_spatial_limits(c(d[[y]],d[[yend]]),ylim,"ylim"),
    .vi_spatial_limits(c(d[[z]],d[[zend]]),zlim,"zlim"),
    legend=FALSE,visual=NULL,shadow=FALSE,controls=controls,
    x_readings=c(d[[x]],d[[xend]]),y_readings=c(d[[y]],d[[yend]]),z_readings=c(d[[z]],d[[zend]])),native,controls,m)
}
