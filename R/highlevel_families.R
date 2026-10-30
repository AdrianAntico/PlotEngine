# Codex-owned family specification adapters. Dots owns preparation and semantics.
.vi_family_chart <- function(data,family,mapping,settings,title,theme,options,controls) {
  .vi_hl_named(options,"options");.vi_hl_text(title,"title")
  out <- .vi_extended_chart(data,list(kind="family",family=family,mapping=mapping,settings=settings,title=title,options=options,controls=controls),compile=FALSE)
  .vi_chart_initial_theme(out,theme)
}
.vi_family_numeric <- function(d,columns,nonnegative=FALSE,missing=FALSE) {
  for(n in columns) {
    .vi_one_column(d,n);v<-d$data[[n]]
    if(!is.numeric(v)||!is.null(attr(v,"class"))||!is.null(dim(v))) .vi_chart_stop("FAMILY_VALUE",n,"requires supplied plain numeric storage")
  }
}
.vi_category_levels <- function(v,field) {
  if(!(is.character(v)||is.factor(v))||anyNA(v)||any(!nzchar(as.character(v)))) .vi_chart_stop("CATEGORY_IDENTITY",field,"requires nonmissing character/factor labels; numeric coordinates need an explicit different adapter")
  if(is.factor(v))levels(v) else unique(v)
}
.vi_family_series <- function(type,options,base) {
  .vi_hl_named(options,"series_options")
  forbidden<-c(.vi_structural_series_fields(),"layout","min","max","sort")
  if(length(intersect(names(options),forbidden))) .vi_chart_stop("FAMILY_MAPPING","series_options","use explicit data/domain/layout arguments or native vi_chart()")
  .vi_object_merge(c(list(type=type),base),options)
}
.vi_family_root <- function(d,s,series,extra=list(),detail=NULL) {
  reserved<-c("series","dataset","xAxis","yAxis","visualMap","title")
  option<-.vi_hl_extend(c(list(series=unname(series),tooltip=list(trigger="item"),legend=list()),extra),s$options,reserved)
  if(!is.null(s$title))option$title<-list(text=s$title)
  .vi_finish_option(option,d,detail)
}
.vi_family_intervals <- function(d,refs) {
  for(u in d$metadata$uncertainty)for(r in refs)if(identical(u$target$table,r$table)&&identical(u$target$column,r$column)) .vi_chart_stop("UNSUPPORTED_UNCERTAINTY","mapping","this family cannot omit mapped supplied intervals; use an explicit qualified interval view")
}
# Edges that share a target fan apart. A single edge keeps the series curve.
.vi_shared_target_curve <- function(links) {
  if (!length(links)) return(links)
  targets <- vapply(links, function(z) as.character(z$target), "")
  groups <- split(seq_along(targets), targets)
  for (ix in groups) {
    n <- length(ix)
    if (n < 2L) next
    for (k in seq_along(ix)) {
      i <- ix[[k]]
      if (is.null(links[[i]]$lineStyle)) {
        links[[i]]$lineStyle <- list(curveness = round((k - (n + 1) / 2) * 0.18, 2))
      }
    }
  }
  links
}
.vi_sankey_acyclic <- function(ids,links) {
  remaining<-ids
  while(length(remaining)) {
    active<-links$source%in%remaining & links$target%in%remaining
    roots<-setdiff(remaining,links$target[active])
    if(!length(roots)) .vi_chart_stop("SANKEY_CYCLE","links","Sankey requires directed acyclic supplied flows; use vi_network() for cycles")
    remaining<-setdiff(remaining,roots)
  }
  invisible(TRUE)
}
#' High-level structural, financial and categorical chart families
#'
#' These adapters consume prepared envelopes and preserve all original tables and
#' metadata. They map supplied values without aggregation, fitting or invented
#' hierarchy/flow mass. Inspections, redraws and saved exports revalidate.
#' @param data A prepared envelope. Network/hierarchy views require their Dots shapes.
#' @param label Optional supplied label column; NULL uses stable node IDs.
#' @param weight Optional links-table numeric weight column; Sankey requires it.
#' @param layout force,circular or none for a network; placement is display-only.
#' @param x,y Fixed network coordinates for layout none, or categorical chart columns.
#' @param node_size Explicit positive network display size, not a calculated statistic.
#' @param series_options Distinct native family series fields excluding mappings.
#' @param title Optional title.
#' @param theme Reusable vi_theme(); NULL leaves native presentation.
#' @param options Distinct native root fields; mappings/domains/title are reserved.
#' @param controls Owned renderer controls.
#' @return A retained vi_visualization. No scientific authority or full family parity.
#' @export
vi_network <- function(data,label=NULL,weight=NULL,layout=c("force","circular","none"),x=NULL,y=NULL,node_size=32,
                       title=NULL,theme=vi_theme(),series_options=list(),options=list(),controls=NULL) .vi_chart_try({
  .vi_family_chart(data,"graph",list(label=label,weight=weight,x=x,y=y),list(layout=match.arg(layout),node_size=node_size,series_options=series_options),title,theme,options,controls)
})
#' @rdname vi_network
#' @export
vi_sankey <- function(data,weight="value",label=NULL,title=NULL,theme=vi_theme(),series_options=list(),options=list(),controls=NULL) .vi_chart_try({
  .vi_family_chart(data,"sankey",list(label=label,weight=weight),list(series_options=series_options),title,theme,options,controls)
})
#' @rdname vi_network
#' @export
vi_treemap <- function(data,label=NULL,title=NULL,theme=vi_theme(),series_options=list(),options=list(),controls=NULL) .vi_chart_try({
  .vi_family_chart(data,"treemap",list(label=label),list(series_options=series_options),title,theme,options,controls)
})
#' @rdname vi_network
#' @export
vi_sunburst <- function(data,label=NULL,title=NULL,theme=vi_theme(),series_options=list(),options=list(),controls=NULL) .vi_chart_try({
  .vi_family_chart(data,"sunburst",list(label=label),list(series_options=series_options),title,theme,options,controls)
})
#' @rdname vi_network
#' @param open,close,low,high Supplied OHLC columns, with low<=open/close<=high.
#' @export
vi_candlestick <- function(data,x,open="open",close="close",low="low",high="high",title=NULL,theme=vi_theme(),series_options=list(),options=list(),controls=NULL) .vi_chart_try({
  .vi_family_chart(data,"candlestick",list(x=x,open=open,close=close,low=low,high=high),list(series_options=series_options),title,theme,options,controls)
})
#' @rdname vi_network
#' @param value Supplied numeric value column.
#' @param sort none preserves supplied funnel stage order; or explicit ascending/descending.
#' @export
vi_funnel <- function(data,label,value,sort=c("none","descending","ascending"),title=NULL,theme=vi_theme(),series_options=list(),options=list(),controls=NULL) .vi_chart_try({
  .vi_family_chart(data,"funnel",list(label=label,value=value),list(sort=match.arg(sort),series_options=series_options),title,theme,options,controls)
})
#' @rdname vi_network
#' @param min,max Explicit finite gauge bounds; no default percentage interpretation.
#' @export
vi_gauge <- function(data,value,min,max,label=NULL,title=NULL,theme=vi_theme(),series_options=list(),options=list(),controls=NULL) .vi_chart_try({
  .vi_family_chart(data,"gauge",list(value=value,label=label),list(min=min,max=max,series_options=series_options),title,theme,options,controls)
})
#' @rdname vi_network
#' @param domain Optional finite two-value color domain covering observed values.
#' @param colors Explicit sequential/diverging color vector.
#' @param labels Display supplied cell values.
#' @export
vi_heatmap <- function(data,x,y,value,domain=NULL,colors=c("#e7eef8","#1d4e89"),labels=TRUE,title=NULL,theme=vi_theme(),series_options=list(),options=list(),controls=NULL) .vi_chart_try({
  .vi_family_chart(data,"heatmap",list(x=x,y=y,value=value),list(domain=domain,colors=colors,labels=labels,series_options=series_options),title,theme,options,controls)
})
# The shared finish step already installs a caption grid and its title wrap.
# That wrap sizes the heading and leaves the scientific subtitle full width,
# so a narrow frame runs the subtitle into the toolbox. A later query merges
# over it. Outside stage labels stay outside: the slices are pale and the
# theme ink is meant for the paper beside them.
.vi_part_narrow_title <- function() list(textStyle=list(width=240,overflow="break"),subtextStyle=list(width=240,overflow="break"))
.vi_funnel_media <- function() list(list(query=list(maxWidth=420),option=list(title=.vi_part_narrow_title(),legend=list(show=FALSE),series=list(list(top=120)))))
.vi_gauge_media <- function() list(list(query=list(maxWidth=420),option=list(title=.vi_part_narrow_title())))
.vi_part_finish <- function(option, media, authored=FALSE) {
  if(is.null(option$legend$show)) option$legend$show <- FALSE
  if(is.null(option$tooltip$confine)) option$tooltip$confine <- TRUE
  if(is.null(option$aria)) option$aria <- list(enabled=TRUE, decal=list(show=FALSE))
  if(!isTRUE(authored)) option$media <- c(option$media, media)
  option
}
.vi_family_option <- function(d,s) {
  f<-s$family;m<-s$mapping;p<-s$settings
  if(!is.character(f)||length(f)!=1L||!f%in%c("graph","sankey","treemap","sunburst","candlestick","funnel","gauge","heatmap")||!is.list(m)||!is.list(p)) .vi_chart_stop("INVALID_FAMILY","specification","unsupported/mutated family specification")
  if(!nrow(d$data)) .vi_chart_stop("EMPTY_CHART","data","supply at least one admitted row")
  if(f%in%c("graph","sankey")) {
    .vi_known_shape(d,"network");n<-d$data;l<-d$tables$links
    labels<-n$id
    if(!is.null(m$label)){.vi_one_column(d,m$label);.vi_category_levels(n[[m$label]],"label");labels<-as.character(n[[m$label]])}
    .vi_hl_text(m$weight,"weight")
    if(!is.null(m$weight)) {
      v<-l[[m$weight]]
      if(is.null(v)||!is.numeric(v)||!is.null(attr(v,"class"))||any(!is.finite(v))||any(v<0)) .vi_chart_stop("LINK_WEIGHT","weight","requires a links-table finite nonnegative numeric column")
      .vi_family_intervals(d,list(vi_ref(m$weight,"links")))
    }
    if(f=="sankey") {
      if(is.null(m$weight)||!nrow(l)||!any(l[[m$weight]]>0)) .vi_chart_stop("SANKEY_WEIGHT","weight","requires at least one positive supplied flow")
      .vi_sankey_acyclic(n$id,l)
    } else {
      if(length(p$layout)!=1L||!p$layout%in%c("force","circular","none")) .vi_chart_stop("GRAPH_LAYOUT","layout","use force,circular or none")
      if(!is.numeric(p$node_size)||length(p$node_size)!=1L||!is.finite(p$node_size)||p$node_size<=0) .vi_chart_stop("NODE_SIZE","node_size","requires positive finite display size")
      if(p$layout=="none") {
        .vi_family_numeric(d,c(m$x,m$y));if(is.null(m$x)||is.null(m$y)) .vi_chart_stop("GRAPH_COORDINATE","x/y","layout none needs supplied numeric coordinate columns")
        .vi_family_intervals(d,list(vi_ref(m$x),vi_ref(m$y)))
      }
    }
    nodes<-lapply(seq_len(nrow(n)),function(i){z<-list(id=n$id[[i]],name=labels[[i]]);if(f=="graph"){z$symbolSize<-p$node_size;if(p$layout=="none"){z$x<-n[[m$x]][[i]];z$y<-n[[m$y]][[i]]}};z})
    links<-lapply(seq_len(nrow(l)),function(i){z<-list(source=l$source[[i]],target=l$target[[i]]);if(!is.null(m$weight))z$value<-l[[m$weight]][[i]];z})
    if(f=="graph") links <- .vi_shared_target_curve(links)
    base<-list(data=nodes,links=links,label=list(show=TRUE,fontWeight="600",fontSize=12,formatter=.vi_js("function(p) { return p.data.name; }")),top=78,bottom=28,left="4%",right="8%")
    if(f=="graph"){base$layout<-p$layout;base$roam<-TRUE;base$label$position<-"right";base$edgeSymbol<-vi_array(c("none","arrow"));base$force<-list(repulsion=280,edgeLength=110);base$lineStyle<-list(curveness=.1,width=1.5,opacity=.75)}
    else base$emphasis<-list(focus="adjacency")
    series<-.vi_family_series(f,p$series_options,base)
    return(.vi_family_root(d,s,list(series),detail=if(f=="sankey")"Supplied directed flows; no aggregation, balancing or conservation inferred" else "Stable supplied node/edge identities; layout distance is display-only"))
  }
  if(f%in%c("treemap","sunburst")) {
    .vi_known_shape(d,"hierarchy");n<-d$data
    if(!isTRUE(d$metadata$hierarchy$additive)||any(n$value<0)) .vi_chart_stop("PARTITION_SEMANTICS","hierarchy","partition area requires declared additive nonnegative supplied values")
    if(!any(n$value[is.na(n$parent)]>0)) .vi_chart_stop("PARTITION_MASS","value","requires positive root mass")
    .vi_family_intervals(d,list(vi_ref("value")))
    labels<-n$id;if(!is.null(m$label)){.vi_one_column(d,m$label);.vi_category_levels(n[[m$label]],"label");labels<-as.character(n[[m$label]])}
    for(id in n$id){children<-n$value[!is.na(n$parent)&n$parent==id];if(length(children)&&sum(children)>n$value[match(id,n$id)]) .vi_chart_stop("PARENT_MASS","value","child sum exceeds supplied parent; refusing native parent expansion, never rebalancing")}
    node<-function(i){z<-list(id=n$id[[i]],name=labels[[i]],value=n$value[[i]]);ix<-which(!is.na(n$parent)&n$parent==n$id[[i]]);if(length(ix))z$children<-lapply(ix,node);z}
    roots<-match(d$metadata$hierarchy$roots,n$id);base<-list(data=lapply(roots,node),label=list(show=TRUE,fontWeight="600"),top=78,bottom=24)
    if(f=="treemap"){base["sort"]<-list(NULL);base$visibleMin<-0;base$childrenVisibleMin<-0;base$breadcrumb<-list(show=TRUE,bottom=5);base$upperLabel<-list(show=TRUE,height=24);base$roam<-FALSE}
    else{base$radius<-vi_array(c("14%","76%"));base$center<-vi_array(c("50%","54%"));base["sort"]<-list(NULL); base$nodeClick<-"rootToNode"}
    return(.vi_family_root(d,s,list(.vi_family_series(f,p$series_options,base)),detail="Declared additive supplied hierarchy; explicit parent values, roots and sibling order retained; zero values have zero area"))
  }
  if(f=="candlestick") {
    cols<-unlist(m[c("open","close","low","high")],use.names=FALSE);if(length(cols)!=4L||anyDuplicated(cols)) .vi_chart_stop("OHLC_MAPPING","columns","select four distinct supplied OHLC columns")
    .vi_family_numeric(d,cols);.vi_one_column(d,m$x);.vi_same_units(d,cols)
    cats<-if(inherits(d$data[[m$x]],"Date")){if(anyNA(d$data[[m$x]])||any(!is.finite(as.numeric(d$data[[m$x]])))).vi_chart_stop("CATEGORY_IDENTITY","x","finite nonmissing calendar dates required");as.character(d$data[[m$x]])}else .vi_category_levels(d$data[[m$x]],"x");if(anyDuplicated(d$data[[m$x]])) .vi_chart_stop("CATEGORY_IDENTITY","x","one supplied OHLC row per category")
    a<-d$data[[m$open]];b<-d$data[[m$close]];lo<-d$data[[m$low]];hi<-d$data[[m$high]]
    if(any(lo>pmin(a,b)|hi<pmax(a,b)|lo>hi)) .vi_chart_stop("OHLC_ORDER","data","low<=open/close<=high required; no correction or estimation")
    .vi_family_intervals(d,lapply(cols,vi_ref))
    rows<-lapply(seq_along(a),function(i)list(match(as.character(d$data[[m$x]][i]),cats)-1L,a[[i]],b[[i]],lo[[i]],hi[[i]]))
    q<-.vi_family_series("candlestick",p$series_options,list(name="Supplied OHLC",data=rows,encode=list(x=0L,y=vi_array(1:4))))
    extra<-list(xAxis=list(vi_axis_spec("category",m$x,data=unname(cats))),yAxis=list(vi_axis_spec("value",.vi_label_unit(d,m$close),options=list(scale=TRUE))))
    return(.vi_family_root(d,s,list(q),extra,"Supplied open/close/low/high; missing or inconsistent candles refuse"))
  }
  .vi_one_column(d,m$value);.vi_family_numeric(d,m$value,nonnegative=f=="funnel",missing=f=="heatmap");.vi_family_intervals(d,list(vi_ref(m$value)))
  v<-d$data[[m$value]]
  if(f=="funnel") {
    .vi_one_column(d,m$label);.vi_category_levels(d$data[[m$label]],"label")
    if(anyDuplicated(d$data[[m$label]])) .vi_chart_stop("STAGE_IDENTITY","label","funnel stages require unique supplied labels")
    if(length(p$sort)!=1L||!p$sort%in%c("none","descending","ascending")) .vi_chart_stop("FUNNEL_ORDER","sort","unknown stage-order policy")
    rows<-lapply(seq_along(v),function(i)list(name=as.character(d$data[[m$label]][i]),value=v[[i]]))
    q<-.vi_family_series("funnel",p$series_options,list(data=rows,sort=p$sort,gap=8,minSize="8%",maxSize="78%",top=84,bottom=28,left="8%",width="62%",
      itemStyle=list(borderWidth=2,borderRadius=6),emphasis=list(focus="self"),
      label=list(show=TRUE,position="right",fontWeight="600",formatter="{b}\n{c}"),labelLayout=list(hideOverlap=TRUE)))
    option<-.vi_family_root(d,s,list(q),detail=paste("Supplied stage values; ordering:",p$sort,"; no conversion rates inferred"))
    return(.vi_part_finish(option,.vi_funnel_media(),!is.null(s$options$media)))
  }
  if(f=="gauge") {
    if(length(v)!=1L) .vi_chart_stop("GAUGE_ROWS","data","one supplied indicator per gauge; compose independent panels for more")
    if(!is.numeric(p$min)||!is.numeric(p$max)||length(p$min)!=1L||length(p$max)!=1L||!is.finite(p$min)||!is.finite(p$max)||p$min>=p$max||v<p$min||v>p$max) .vi_chart_stop("GAUGE_DOMAIN","min/max","explicit increasing bounds must contain supplied value; no clipping")
    label<-.vi_label_unit(d,m$value);if(!is.null(m$label)){.vi_one_column(d,m$label);.vi_category_levels(d$data[[m$label]],"label");label<-as.character(d$data[[m$label]][1])}
    q<-.vi_family_series("gauge",p$series_options,list(min=p$min,max=p$max,data=list(list(name=label,value=v[[1]])),startAngle=210,endAngle=-30,
      center=vi_array(c("50%","58%")),radius="76%",splitNumber=4,
      progress=list(show=TRUE,roundCap=TRUE,width=18),pointer=list(show=TRUE,length="68%",width=5),
      axisLine=list(roundCap=TRUE,lineStyle=list(width=18)),axisTick=list(show=FALSE),splitLine=list(show=FALSE),
      axisLabel=list(distance=16,fontSize=12),anchor=list(show=TRUE,showAbove=TRUE,size=14),
      title=list(fontSize=13,offsetCenter=vi_array(list(0,"78%"))),
      detail=list(formatter="{value}",fontWeight="700",fontSize=32,offsetCenter=vi_array(list(0,"40%")),valueAnimation=FALSE)))
    option<-.vi_family_root(d,s,list(q),detail="Supplied indicator and explicit domain; no percentage or target inferred")
    return(.vi_part_finish(option,.vi_gauge_media(),!is.null(s$options$media)))
  }
  .vi_one_column(d,m$x);.vi_one_column(d,m$y)
  xs<-.vi_category_levels(d$data[[m$x]],"x");ys<-.vi_category_levels(d$data[[m$y]],"y")
  if(anyDuplicated(d$data[,c(m$x,m$y),with=FALSE])) .vi_chart_stop("DUPLICATE_CELL","x/y","one supplied value per categorical cell; prepare aggregation explicitly")
  dom<-p$domain
  if(is.null(dom)){if(all(is.na(v))).vi_chart_stop("COLOR_DOMAIN","value","no observed finite values; supply an explicit color domain");dom<-range(v,na.rm=TRUE)}
  if(!is.numeric(dom)||length(dom)!=2L||any(!is.finite(dom))||dom[1]>dom[2]) .vi_chart_stop("COLOR_DOMAIN","domain","requires explicit finite ordered display bounds")
  .vi_hl_array_boundary(p$colors,"colors");if(!is.character(p$colors)||length(p$colors)<2L||anyNA(p$colors)||any(!nzchar(p$colors))) .vi_chart_stop("HEATMAP_COLORS","colors","two or more explicit colors required")
  if(!is.logical(p$labels)||length(p$labels)!=1L||is.na(p$labels)) .vi_chart_stop("CELL_LABELS","labels","use TRUE or FALSE")
  rows<-lapply(seq_along(v),function(i)list(match(as.character(d$data[[m$x]][i]),xs)-1L,match(as.character(d$data[[m$y]][i]),ys)-1L,v[[i]]))
  heat_policy<-.vi_reading_policy(v,.vi_shared_unit(d,m$value))
  heat_label<-list(show=p$labels)
  if(isTRUE(p$labels)&&is.null(p$series_options$label$formatter))heat_label$formatter<-.vi_reading_formatter(heat_policy)
  heat_layout<-if(isTRUE(p$labels)).vi_label_layout() else list(hideOverlap=TRUE)
  q<-.vi_family_series("heatmap",p$series_options,list(name=m$value,data=rows,label=heat_label,labelLayout=heat_layout))
  ends<-.vi_endpoint_text(dom[1],dom[2])
  axis_wrap<-function(labels) if(!.vi_needs_category_wrap(labels)) list() else list(axisLabel=list(formatter=.vi_category_wrap_formatter(),overflow="break",lineHeight=14))
  extra<-list(aria=list(decal=list(show=FALSE)),xAxis=list(vi_axis_spec("category",m$x,data=unname(xs),options=axis_wrap(xs))),yAxis=list(vi_axis_spec("category",m$y,data=unname(ys),options=.vi_object_merge(list(nameGap=64),axis_wrap(ys)))),visualMap=list(min=dom[1],max=dom[2],dimension=2L,orient="horizontal",left="center",bottom=8,itemWidth=12,itemHeight=180,text=ends,textGap=10,textStyle=list(color="#5c6b80",fontSize=11),inRange=list(color=unname(p$colors))))
  option<-.vi_family_root(d,s,list(q),extra,"Supplied categorical cells; absent/missing cells remain gaps; the renderer adds no aggregation, binning or zero fill")
  # The color bar is a short strip under the category name. An explicit grid keeps its bottom.
  if(is.null(s$options$grid)&&(is.null(option$grid$bottom)||identical(option$grid$bottom,40))) option$grid$bottom<-68
  option
}