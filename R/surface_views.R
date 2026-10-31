# Supplied regular-grid fields and exact cross-sections, never estimated surfaces.
vi_surface_views <- function(data,x,y,value,x_values=NULL,
                             y_values=NULL,at_x=NULL,at_y=NULL,
                             x_label=x,y_label=y,value_label=value,domain=NULL,
                             palette=c("#f1f5f9","#2563eb","#172554"),
                             metadata=list(),controls=NULL) {
  z <- .vi_scientific_input(data,c(x,y),metadata);d <- z$data
  .vi_columns(d,value)
  if(!.vi_plain_numeric(d[[value]])).vi_data_stop("GEOMETRY_TYPE",value,"requires numeric supplied cell values")
  if(is.null(x_values))x_values <- unique(d[[x]])
  if(is.null(y_values))y_values <- unique(d[[y]])
  if(is.null(at_x))at_x <- x_values[1L]
  if(is.null(at_y))at_y <- y_values[1L]
  if(length(x)!=1L||length(y)!=1L||length(value)!=1L||anyDuplicated(c(x,y,value)))
    .vi_data_stop("SURFACE_MAPPING","x/y/value","select three distinct supplied columns")
  axis_registry <- function(v,field) {
    if(!.vi_plain_numeric(v)||!length(v)||anyNA(v)||any(!is.finite(v))||anyDuplicated(v))
      .vi_data_stop("SURFACE_AXIS",field,"supply unique finite numeric grid centers in axis order")
    if(length(v)>1L) {
      step <- diff(v)
      # Only a display-spacing safeguard; supplied coordinates are never modified.
      tol <- 32*.Machine$double.eps*max(abs(step))
      if(any(!is.finite(step))||any(sign(step)!=sign(step[1L]))||any(abs(step-step[1L])>tol))
        .vi_data_stop("SURFACE_SPACING",field,"native heatmap requires equally spaced ordered centers; irregular cell geometry needs a dedicated renderer")
    }
    v
  }
  xs <- axis_registry(x_values,"x_values");ys <- axis_registry(y_values,"y_values")
  xi <- match(d[[x]],xs);yi <- match(d[[y]],ys)
  if(anyNA(xi)||anyNA(yi)).vi_data_stop("SURFACE_COORDINATE","x/y","every cell must map to supplied grid centers")
  keys <- data.table::data.table(xi=xi,yi=yi)
  if(anyDuplicated(keys)).vi_data_stop("SURFACE_CELL","data","select one supplied value per cell; no aggregation is inferred")
  focus <- function(v,axis,field) {
    i <- match(v,axis)
    if(length(i)!=1L||is.na(i)).vi_data_stop("SURFACE_FOCUS",field,"select one supplied grid center")
    i
  }
  fx <- focus(at_x,xs,"at_x");fy <- focus(at_y,ys,"at_y")
  if(is.null(domain)) {
    finite <- d[[value]][is.finite(d[[value]])]
    domain <- if(length(finite))range(finite) else c(0,1)
  }
  if(!.vi_plain_numeric(domain)||length(domain)!=2L||any(!is.finite(domain)))
    .vi_data_stop("SURFACE_DOMAIN","domain","supply two finite display limits")
  meta <- function(view,rows) {
    m <- z$metadata
    m$surface <- list(view=view,x=x,y=y,value=value,x_values=data.table::copy(xs),
      y_values=data.table::copy(ys),at_x=xs[fx],at_y=ys[fy],input_rows=rows,
      meaning="supplied grid values and cross-sections; no interpolation, normalization or marginalization",
      absence="NA input-row reference denotes an absent cell, not zero")
    m
  }
  bar_precision <- .vi_visual_precision(domain[1], domain[2])
  cells <- lapply(seq_len(nrow(d)),function(i)list(id=paste0("cell-",i),
    name=paste0(x_label,"=",d[[x]][i],", ",y_label,"=",d[[y]][i]),
    value=list(xi[i]-1L,yi[i]-1L,d[[value]][i]),
    itemStyle=list(borderWidth=if(xi[i]==fx||yi[i]==fy)2 else 0,borderColor="#334155")))
  surface <- vi_chart(list(animation=FALSE,title=list(text=value_label,subtext="Supplied grid; outlined row/column are selected cross-sections"),
    grid=list(left=80,right=35,top=85,bottom=105),tooltip=list(trigger="item",formatter=.vi_js("function(p){return p.name+': '+(p.value[2]===null?'missing':String(p.value[2]));}")),
    xAxis=list(type="category",data=as.list(as.character(xs)),name=x_label,nameLocation="middle",nameGap=30),
    yAxis=list(type="category",data=as.list(as.character(ys)),name=y_label,nameLocation="middle",nameGap=55),
    visualMap=list(min=domain[1],max=domain[2],dimension=2L,text=.vi_endpoint_text(domain[1],domain[2]),precision=bar_precision,calculable=bar_precision<=2L,orient="horizontal",left="center",bottom=0,inRange=list(color=as.list(palette))),
    media=.vi_responsive_media(contain_labels=TRUE),
    series=list(list(id="supplied-surface",type="heatmap",data=cells))),controls,metadata=meta("surface",seq_len(nrow(d))))
  section <- function(horizontal) {
    axis <- if(horizontal)xs else ys
    rows <- if(horizontal)keys[data.table::data.table(xi=seq_along(xs),yi=fy),on=c("xi","yi"),which=TRUE] else
      keys[data.table::data.table(xi=fx,yi=seq_along(ys)),on=c("xi","yi"),which=TRUE]
    vals <- d[[value]][rows]
    points <- lapply(seq_along(axis),function(i)list(axis[i],vals[i]))
    label <- if(horizontal)x_label else y_label
    fixed <- if(horizontal)paste0(y_label," = ",ys[fy]) else paste0(x_label," = ",xs[fx])
    m <- meta(if(horizontal)"x_section" else "y_section",rows)
    m$surface$supplied_missing <- !is.na(rows)&is.na(vals)
    vi_chart(list(animation=FALSE,title=list(text=paste0(label," cross-section"),subtext=paste0(fixed,"; supplied grid values")),
      grid=list(left=80,right=35,top=85,bottom=65,containLabel=TRUE),tooltip=list(trigger="axis"),
      xAxis=list(type="value",name=label,nameLocation="middle",nameGap=30,min=min(axis),max=max(axis),inverse=length(axis)>1L&&axis[1]>axis[length(axis)]),
      yAxis=list(type="value",name=value_label,nameLocation="middle",nameGap=55,min=domain[1],max=domain[2]),
      series=list(list(id="supplied-section",type="line",data=points,connectNulls=FALSE,smooth=FALSE,symbolSize=7))),controls,metadata=m)
  }
  list(surface=surface,x_section=section(TRUE),y_section=section(FALSE))
}
