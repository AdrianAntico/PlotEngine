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
  ax <- list(type="value",name=if(is.null(label))"" else label,scale=TRUE,nameGap=18,nameLocation="middle",
    axisLabel=list(margin=12,hideOverlap=TRUE,fontSize=16,fontWeight="600"),
    nameTextStyle=list(fontSize=18,fontWeight="650"))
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
# Display box only. A flat supplied span keeps a floor so the axis stays visible.
# The coordinates themselves are not rescaled.
.vi_spatial_box <- function(x, y, z) {
  span <- function(v) {
    v <- v[is.finite(v)]
    if(length(v) < 2L) return(NA_real_)
    diff(range(v))
  }
  sx <- span(x); sy <- span(y); sz <- span(z)
  fallback <- list(boxWidth=120, boxDepth=120, boxHeight=84)
  if(!all(is.finite(c(sx, sy, sz)))) return(fallback)
  longest <- max(sx, sy, sz)
  if(!is.finite(longest) || longest <= 0) return(fallback)
  side <- function(s) as.integer(max(48L, min(140L, round(max(s, longest * 0.34) / longest * 120))))
  list(boxWidth=side(sx), boxDepth=side(sy), boxHeight=side(sz))
}
.vi_spatial_count_size <- function(n, sparse, mid, dense, heavy) {
  n <- suppressWarnings(as.integer(n))
  if(!length(n) || is.na(n) || n <= 16L) sparse else if(n <= 80L) mid else if(n <= 500L) dense else heavy
}
.vi_spatial_tip <- function() {
  .vi_js("function(p){var raw=p&&p.data;var v=(raw&&raw.value)||(Array.isArray(raw)?raw:(p&&p.value))||[];function shown(x){if(x===null||x===undefined||x==='')return 'missing';if(typeof x==='number'&&Object.is(x,-0))return '-0';return String(x);}var name=(p&&(p.name||p.seriesName))||'';var lines=[];if(name)lines.push(String(name));if(v.length>=3){lines.push('x '+shown(v[0]));lines.push('y '+shown(v[1]));lines.push('z '+shown(v[2]));}if(v.length>=6){lines.push('end x '+shown(v[3]));lines.push('end y '+shown(v[4]));lines.push('end z '+shown(v[5]));}return lines.join('<br>');}")
}
.vi_spatial_display <- function(option) {
  view <- option$grid3D$viewControl
  list(
    projection=if(is.null(view$projection)) "perspective" else view$projection,
    alpha=view$alpha, beta=view$beta, distance=view$distance,
    box=list(width=option$grid3D$boxWidth, depth=option$grid3D$boxDepth, height=option$grid3D$boxHeight),
    rule="display box and camera only; supplied coordinates are not rescaled, interpolated, or normalized"
  )
}
.vi_spatial_present <- function(chart, design=NULL) {
  if(is.null(chart$display$width)) chart$display$width <- "100%"
  if(is.null(chart$display$height)) chart$display$height <- 720
  vi_design_apply(chart, if(is.null(design)) "studio" else design)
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
  ink <- if(dark)"#e8eef6" else "#14253d"
  font <- "650 18px \"Segoe UI\", system-ui, sans-serif"
  z_room <- .vi_spatial_label_room(z_readings, 88L)
  box <- .vi_spatial_box(x_readings, y_readings, z_readings)
  # Perspective looks down on the front edge, so the box sits low. The shift is
  # a fraction of the display depth. Supplied coordinates are not moved.
  look <- c(0, as.numeric(-round(0.34 * box$boxDepth)), 0)
  quiet_axis <- list(lineStyle=list(color="#64748b", width=1.35))
  quiet_split <- list(show=TRUE, lineStyle=list(color="rgba(36,48,68,0.20)"))
  option <- list(
    animation=FALSE,
    tooltip=list(trigger="item", confine=TRUE, formatter=.vi_spatial_tip()),
    xAxis3D=.vi_spatial_axis(NULL,xlim,x_readings),
    yAxis3D=.vi_spatial_axis(NULL,ylim,y_readings),
    zAxis3D=.vi_spatial_axis(z_label,zlim,z_readings),
    grid3D=list(
      top=48,bottom=40,left=z_room,right=if(is.null(visual))48 else 112,
      boxWidth=box$boxWidth,boxDepth=box$boxDepth,boxHeight=box$boxHeight,
      axisPointer=list(show=TRUE,lineStyle=list(color="#2458A6", width=1.15)),
      light=list(
        main=list(intensity=1.22,shadow=shadow,shadowQuality="medium",alpha=42,beta=32),
        ambient=list(intensity=0.46)
      ),
      viewControl=list(
        projection="perspective",autoRotate=FALSE,damping=0.82,
        rotateSensitivity=1,zoomSensitivity=1,panSensitivity=1,
        alpha=24,beta=40,distance=180,minDistance=40,maxDistance=480,center=look
      )
    ),
    series=series
  )
  for(key in c("xAxis3D","yAxis3D","zAxis3D")) {
    if(is.null(option[[key]]$axisLine)) option[[key]]$axisLine <- quiet_axis
    if(is.null(option[[key]]$splitLine)) option[[key]]$splitLine <- quiet_split
  }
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
  # x and y titles are margin graphics. The layout pass docks them on the
  # scene plate. A GL nameGap large enough to clear the box leaves the view.
  margin_title <- function(text, position, id) {
    if(is.null(text)||!nzchar(text)) return(NULL)
    c(position, list(id=id, type="text", style=list(text=text, fill=ink, font=font)))
  }
  graphic <- Filter(Negate(is.null),list(
    margin_title(x_label, list(left="center", bottom=14), "vi-axis-x"),
    margin_title(y_label, list(left=18, bottom=36), "vi-axis-y")
  ))
  if(length(graphic))option$graphic <- graphic
  if(!is.null(visual))option$visualMap <- visual
  if(!is.null(visual)&&length(series)&&is.list(series[[1L]])&&is.character(series[[1L]]$name)&&length(series[[1L]]$name)==1L&&nzchar(series[[1L]]$name))
    option$viScaleName <- series[[1L]]$name
  option$viSpatialPlate <- TRUE
  option$viSpatialScale <- !is.null(visual)
  if(is.null(option$media))option$media <- .vi_spatial_media(x_label, y_label, ink = ink, font = font, label_room = z_room, legend = legend, scale = !is.null(visual))
  # Explicit native opt-in enables matched-vertex paint. Ordinary updates keep
  # supplied coordinates in native readback until the public motion boundary is qualified.
  option$viVisualMotion <- FALSE
  option
}
.vi_spatial_visual <- function(values,dimension,series_index) {
  precision <- .vi_visual_precision(min(values), max(values))
  list(show=TRUE,calculable=FALSE,dimension=as.integer(dimension),seriesIndex=series_index,
    min=min(values),max=max(values),text=.vi_endpoint_text(min(values),max(values)),
    precision=precision,
    orient="vertical",right=18,top="middle",itemWidth=18L,itemHeight=240L,
    textStyle=list(fontSize=15,fontWeight="650"),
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
                         xlim=NULL,ylim=NULL,zlim=NULL,native=list(),controls=NULL,metadata=list(),design=NULL) {
  zcol <- .vi_scientific_input(data,c(x,y,z),metadata);d <- zcol$data
  color_values <- .vi_spatial_column(d,color,"color")
  size_values <- .vi_spatial_column(d,size,"size")
  if(!is.null(id)){.vi_columns(d,id);if(length(id)!=1L).vi_data_stop("GEOMETRY_ID","id","select one supplied identity column")}
  if(missing(point_size)) point_size <- .vi_spatial_count_size(nrow(d), 16, 11, 7, 4)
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
    itemStyle=if(is.null(color_values))list(color="#1d4e89",opacity=.92,borderWidth=.8) else list(opacity=.92),
    emphasis=list(itemStyle=list(opacity=1),scale=1.12,label=list(show=FALSE)),
    animation=FALSE,animationDurationUpdate=0,data=items
  ))
  visual <- if(is.null(color_values)||!length(color_values))NULL else .vi_spatial_visual(color_values,3L,0L)
  m <- zcol$metadata
  m$geometry <- list(type="supplied_points",mapping=list(x=x,y=y,z=z,color=color,size=size,id=id),
    input_rows=seq_len(nrow(d)),identities=if(is.null(id))NULL else data.table::copy(d[[id]]),
    size=if(is.null(size_values))"constant" else if(is.null(size_range))"supplied pixel size" else "linear visual scale of the supplied column",
    mark=if(is.null(size_values)) point_size else "column",
    interpolation="none; points are the supplied rows",
    motion="matched vertices may glide between supplied frames; that paint is visual and the frame option stays supplied")
  option <- .vi_spatial_scene(series,title,x_label,y_label,z_label,
    .vi_spatial_limits(xv,xlim,"xlim"),.vi_spatial_limits(yv,ylim,"ylim"),.vi_spatial_limits(zv,zlim,"zlim"),
    legend=FALSE,visual=visual,shadow=FALSE,controls=controls,x_readings=xv,y_readings=yv,z_readings=zv)
  m$geometry$display <- .vi_spatial_display(option)
  .vi_spatial_present(.vi_scientific_finish(option,native,controls,m), design)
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
      data=pts,dataShape=shape,shading="realistic",viDefaultMaterial=TRUE,
      # echarts-gl keeps one normal per triangle. On a coarse supplied saddle
      # the fold reads as a dark crease. Vertices are not added to hide it.
      realisticMaterial=list(roughness=0.42,metalness=0),
      wireframe=list(show=TRUE,lineStyle=list(width=.9,color="rgba(71,85,105,0.28)")),
      animation=FALSE,animationDurationUpdate=0
    ))
  }
  visual <- if(!length(paint)||!nrow(d))NULL else .vi_spatial_visual(paint,if(is.null(color_values))2L else 3L,0L)
  m <- zcol$metadata
  m$geometry <- list(type="supplied_surface_grid",mapping=list(x=x,y=y,z=z,color=color),
    data_shape=shape,input_rows=rows,
    interpolation="none; each quad joins four supplied grid nodes",
    motion="matched vertices may glide between supplied frames; that paint is visual and the frame option stays supplied")
  option <- .vi_spatial_scene(series,title,x_label,y_label,z_label,
    .vi_spatial_limits(xv,xlim,"xlim"),.vi_spatial_limits(yv,ylim,"ylim"),.vi_spatial_limits(zv,zlim,"zlim"),
    legend=FALSE,visual=visual,shadow=FALSE,controls=controls,x_readings=xv,y_readings=yv,z_readings=zv)
  m$geometry$display <- .vi_spatial_display(option)
  chart <- .vi_scientific_finish(option,native,controls,m)
  if(is.null(chart$display$height)) chart$display$height <- 720
  chart
}
vi_path_3d <- function(data,x,y,z,path,color=NULL,title=NULL,x_label=x,y_label=y,z_label=z,
                       colors=.vi_spatial_palette,width=3,xlim=NULL,ylim=NULL,zlim=NULL,
                       native=list(),controls=NULL,metadata=list(),design=NULL,order=NULL) {
  zcol <- .vi_scientific_input(data,c(x,y,z),metadata);d <- zcol$data
  .vi_columns(d,path)
  if(!length(path)||any(path %in% c(x,y,z)))
    .vi_data_stop("GEOMETRY_MAPPING","path","select path keys separate from the coordinates")
  if(any(vapply(path,function(n)anyNA(d[[n]]),logical(1)))) .vi_data_stop("GEOMETRY_PATH","path","supply complete path identities")
  if(!is.null(order)) {
    .vi_columns(d,order)
    if(length(order)!=1L||anyNA(d[[order]])) .vi_data_stop("GEOMETRY_ORDER","order","supply one complete ordering column")
  }
  color_values <- .vi_spatial_column(d,color,"color")
  authored_colors <- !missing(colors)
  if(!is.character(colors)||!length(colors)||anyNA(colors))
    .vi_data_stop("GEOMETRY_STYLE","colors","supply at least one display color")
  if(missing(width)) width <- .vi_spatial_count_size(nrow(d), 3.4, 2.6, 1.8, 1.2)
  if(!is.numeric(width)||length(width)!=1L||is.na(width)||!is.finite(width)||width<=0)
    .vi_data_stop("GEOMETRY_STYLE","width","supply one positive line width")
  series <- list();rowsets <- list();keys <- NULL
  if(nrow(d)) {
    # First appearance, not alphabetical order. Vertex order inside a path stays as supplied.
    key <- .vi_entity_keys(d,path,"path")
    groups <- unique(key)
    rowsets <- data.table::data.table(vi_path_key=key,vi_source_row=seq_len(nrow(d)))[,list(rows=list(vi_source_row)),by="vi_path_key"]$rows
    if(any(lengths(rowsets)<2L))
      .vi_data_stop("GEOMETRY_PATH","path","each supplied path needs at least two vertices")
    if(!is.null(order)) rowsets<-lapply(rowsets,function(r)r[base::order(d[[order]][r],method="radix")])
    first <- vapply(rowsets,`[`,integer(1),1L)
    keys <- data.table::as.data.table(stats::setNames(lapply(path,function(n)d[[n]][first]),path))
    path_ids<-if(length(path)==1L&&(is.character(d[[path]])||is.factor(d[[path]])))paste0("path:",as.character(d[[path]][first])) else groups
    series <- lapply(seq_along(rowsets),function(i){
      r <- rowsets[[i]]
      pts <- if(is.null(color_values)).vi_spatial_matrix(d[[x]][r],d[[y]][r],d[[z]][r]) else .vi_spatial_matrix(d[[x]][r],d[[y]][r],d[[z]][r],color_values[r])
      item <- list(id=path_ids[[i]],name=paste(as.character(unlist(keys[i])),collapse=" / "),
        type="line3D",coordinateSystem="cartesian3D",data=pts,
        lineStyle=list(width=width),animation=FALSE,animationDurationUpdate=0)
      if(isTRUE(authored_colors)) item$viAuthoredInk <- TRUE
      if(is.null(color_values))item$lineStyle$color <- colors[(i-1L)%%length(colors)+1L]
      item
    })
    starts <- lapply(seq_along(rowsets), function(i) {
      r <- rowsets[[i]][[1L]]
      list(name=series[[i]]$name, value=list(d[[x]][r], d[[y]][r], d[[z]][r]))
    })
    ends <- lapply(seq_along(rowsets), function(i) {
      r <- rowsets[[i]][[length(rowsets[[i]])]]
      list(name=series[[i]]$name, value=list(d[[x]][r], d[[y]][r], d[[z]][r]))
    })
    series[[length(series)+1L]] <- list(
      id="supplied-path-starts", name="Starts", type="scatter3D", coordinateSystem="cartesian3D",
      symbol="circle", symbolSize=if(nrow(d)<=40L) 10 else 6, data=starts,
      itemStyle=list(color="#1d4e89", opacity=1, borderWidth=1.2),
      animation=FALSE, animationDurationUpdate=0
    )
    series[[length(series)+1L]] <- list(
      id="supplied-path-ends", name="Ends", type="scatter3D", coordinateSystem="cartesian3D",
      symbol="diamond", symbolSize=if(nrow(d)<=40L) 12 else 7, data=ends,
      itemStyle=list(color="#e07a2f", opacity=1),
      animation=FALSE, animationDurationUpdate=0
    )
  }
  path_n <- sum(vapply(series, function(s) isTRUE(startsWith(s$id, "path:")), logical(1)))
  visual <- if(is.null(color_values)||path_n<1L)NULL else .vi_spatial_visual(color_values,3L,as.list(seq_len(path_n)-1L))
  m <- zcol$metadata
  m$geometry <- list(type="supplied_paths",mapping=list(x=x,y=y,z=z,path=path,color=color,order=order),
    paths=list(keys=if(is.null(keys))data.table::data.table() else data.table::copy(keys),input_rows=rowsets,identities=if(nrow(d))path_ids else character()),
    interpolation="visual connections only; vertex order is supplied",
    motion="matched vertices may glide between supplied frames; that paint is visual and the frame option stays supplied",
    ends="start and end marks repeat the first and last supplied vertices")
  option <- .vi_spatial_scene(series,title,x_label,y_label,z_label,
    .vi_spatial_limits(d[[x]],xlim,"xlim"),.vi_spatial_limits(d[[y]],ylim,"ylim"),.vi_spatial_limits(d[[z]],zlim,"zlim"),
    legend=path_n>1L,visual=visual,shadow=FALSE,controls=controls,
    x_readings=d[[x]],y_readings=d[[y]],z_readings=d[[z]])
  m$geometry$display <- .vi_spatial_display(option)
  .vi_spatial_present(.vi_scientific_finish(option,native,controls,m), design)
}
vi_vectors_3d <- function(data,x,y,z,xend,yend,zend,id=NULL,title=NULL,
                          x_label=x,y_label=y,z_label=z,color="#1d4e89",width=2,
                          xlim=NULL,ylim=NULL,zlim=NULL,native=list(),controls=NULL,metadata=list(),design=NULL) {
  zcol <- .vi_scientific_input(data,c(x,y,z,xend,yend,zend),metadata);d <- zcol$data
  if(!is.null(id)){.vi_columns(d,id);if(length(id)!=1L).vi_data_stop("GEOMETRY_ID","id","select one supplied identity column")}
  authored_color <- !missing(color)
  if(!is.character(color)||length(color)!=1L||is.na(color)||!nzchar(color))
    .vi_data_stop("GEOMETRY_STYLE","color","supply one display color")
  if(missing(width)) width <- if(nrow(d)<=12L) 2.4 else if(nrow(d)<=80L) 1.6 else 1.05
  if(!is.numeric(width)||length(width)!=1L||is.na(width)||!is.finite(width)||width<=0)
    .vi_data_stop("GEOMETRY_STYLE","width","supply one positive line width")
  head <- if(nrow(d)<=12L) 11 else if(nrow(d)<=80L) 8 else 5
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
    symbol="diamond",symbolSize=head,itemStyle=list(color=color,opacity=1),
    data=.vi_spatial_matrix(d[[xend]],d[[yend]],d[[zend]]),
    animation=FALSE,animationDurationUpdate=0
  )
  if(nrow(d))series[[length(series)+1L]] <- list(
    id="supplied-vector-origins",name="Origins",type="scatter3D",coordinateSystem="cartesian3D",
    symbol="circle",symbolSize=max(4, head-5),itemStyle=list(color=color,opacity=.72),
    data=.vi_spatial_matrix(d[[x]],d[[y]],d[[z]]),
    animation=FALSE,animationDurationUpdate=0
  )
  if(isTRUE(authored_color)) for(i in seq_along(series)) if(is.list(series[[i]])) series[[i]]$viAuthoredInk <- TRUE
  m <- zcol$metadata
  m$geometry <- list(type="supplied_vector_endpoints",
    mapping=list(x=x,y=y,z=z,xend=xend,yend=yend,zend=zend,id=id),
    input_rows=seq_len(nrow(d)),identities=if(is.null(id))NULL else data.table::copy(d[[id]]),
    interpolation="visual segment only; no analytical intermediate states",
    magnitude="supplied endpoint difference; not normalized",
    motion="matched vertices may glide between supplied frames; that paint is visual and the frame option stays supplied")
  option <- .vi_spatial_scene(series,title,x_label,y_label,z_label,
    .vi_spatial_limits(c(d[[x]],d[[xend]]),xlim,"xlim"),
    .vi_spatial_limits(c(d[[y]],d[[yend]]),ylim,"ylim"),
    .vi_spatial_limits(c(d[[z]],d[[zend]]),zlim,"zlim"),
    legend=FALSE,visual=NULL,shadow=FALSE,controls=controls,
    x_readings=c(d[[x]],d[[xend]]),y_readings=c(d[[y]],d[[yend]]),z_readings=c(d[[z]],d[[zend]]))
  m$geometry$display <- .vi_spatial_display(option)
  .vi_spatial_present(.vi_scientific_finish(option,native,controls,m), design)
}
