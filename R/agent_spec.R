# A declarative compiler over VI's public API, never a second rendering model.
vi_spec <- function(family,data=NULL,mapping=list(),args=list(),layers=list(),
 style=list(),native=list(),children=list(),interactions=list(),frames=NULL,design=NULL) {
 x<-list(contract="visualizationintelligence.spec",version="1.0",family=family,data=data,
 mapping=mapping,args=args,layers=layers,style=style,native=native,children=children,
 interactions=interactions,frames=frames,design=design)
 vi_spec_validate(x);x
}
.vi_spec_constructor <- function(family) {
 # Only exported chart constructors are callable. Arbitrary R calls/eval are absent.
 ordinary<-c("Bars","Lines","Areas","Points","Forest","Ternary","Surface3D")
 allowed<-c(ordinary,"vi_bar","vi_line","vi_area","vi_scatter","vi_create","vi_chart_layers",
 "vi_forest","vi_ternary","vi_surface_3d","vi_points_3d","vi_path_3d","vi_vectors_3d",
 "vi_vector_field","vi_contour_geometry","vi_surface_views","vi_interval_fan","vi_event_time_views",
 "vi_rectangle_regions","vi_distribution","vi_diagnostic","vi_parallel","vi_transition_views","vi_process_scene","vi_scene","vi_sankey",
 "vi_network","vi_treemap","vi_sunburst","vi_candlestick","vi_funnel","vi_gauge","vi_heatmap")
 if(family%in%allowed)return(get(family,envir=asNamespace("VisualizationIntelligence")))
 records<-vi_capabilities();r<-Filter(function(x)identical(x$id,family),records)
 if(length(r)==1L) {
  names<-unique(vapply(r[[1L]]$discovery$constructors,function(x)x$name,""))
  names<-intersect(names,allowed)
  if(length(names)==1L)return(get(names,envir=asNamespace("VisualizationIntelligence")))
 }
 stop("SPEC_FAMILY: unknown or ambiguous family; supply one supported public constructor",call.=FALSE)
}
.vi_spec_refs <- function(x,data) {
 if(is.list(x)&&identical(names(x),"javascript")){.vi_hl_text(x$javascript,"javascript",FALSE);return(htmlwidgets::JS(x$javascript))}
 if(is.list(x)&&identical(names(x),"data_ref")) {
  .vi_hl_text(x$data_ref,"data_ref",FALSE)
  if(!x$data_ref%in%names(data))stop("SPEC_DATA: missing external reference ",x$data_ref,call.=FALSE)
  return(data[[x$data_ref]])
 }
 if(is.list(x))return(lapply(x,.vi_spec_refs,data=data))
 x
}
vi_spec_validate <- function(spec,data=NULL) {
 .vi_portable(spec,"spec")
 .vi_hl_named(spec,"spec")
 allowed<-c("contract","version","family","data","mapping","args","layers","style","native","children","interactions","frames","design")
 if(length(setdiff(names(spec),allowed)))stop("SPEC_FIELD: unknown specification field",call.=FALSE)
 if(!identical(spec$contract,"visualizationintelligence.spec")||!identical(spec$version,"1.0"))stop("SPEC_VERSION: unsupported contract/version",call.=FALSE)
 .vi_hl_text(spec$family,"family",FALSE)
 for(n in c("mapping","args","style","native","interactions"))if(!is.null(spec[[n]])) .vi_hl_named(spec[[n]],n)
 for(n in c("layers","children"))if(!is.null(spec[[n]])&&(!is.list(spec[[n]])||is.data.frame(spec[[n]])))stop("SPEC_STRUCTURE: ",n," requires an array",call.=FALSE)
 if(!is.null(spec$data)).vi_hl_text(spec$data,"data reference",FALSE)
 reserved<-c("data","dt","native","options","layers","controls")
 if(length(intersect(names(spec$args),c(reserved,names(spec$mapping)))))stop("SPEC_ARGUMENT: reserved or duplicated constructor argument",call.=FALSE)
 if(length(spec$children)) {
  if(!spec$family%in%c("board","tabs","sections"))stop("SPEC_COMPOSITION: children need board, tabs or sections",call.=FALSE)
  for(child in spec$children)vi_spec_validate(child,data)
 } else if(spec$family=="native") {
  if(length(spec$mapping)||length(spec$layers)||!is.null(spec$data))stop("SPEC_NATIVE: use args data_ref in native options; mappings belong to constructors",call.=FALSE)
 } else {
  fun<-.vi_spec_constructor(spec$family);fields<-names(formals(fun))
  bad<-setdiff(c(names(spec$mapping),names(spec$args)),fields)
  if(length(bad))stop("SPEC_ARGUMENT: unknown constructor arguments: ",paste(bad,collapse=", "),call.=FALSE)
  required<-fields[vapply(formals(fun),function(x)identical(x,quote(expr=)),logical(1))]
  required<-setdiff(required,c("data","dt"))
  absent<-setdiff(required,c(names(spec$mapping),names(spec$args)))
  if(length(absent))stop("SPEC_MAPPING: missing required inputs: ",paste(absent,collapse=", "),call.=FALSE)
  if(is.null(spec$data)&&any(c("data","dt")%in%fields))stop("SPEC_DATA: constructor requires an external data reference",call.=FALSE)
  if(!is.null(data)) {
   if(!is.list(data)||is.null(names(data)))stop("SPEC_DATA: supply a named external dataset list",call.=FALSE)
   if(!spec$data%in%names(data))stop("SPEC_DATA: missing dataset ",spec$data,call.=FALSE)
   d<-data[[spec$data]]
   # Column existence only. No observation scan, statistical or quality validation.
   for(n in names(spec$mapping)) {
    columns<-unlist(spec$mapping[[n]],use.names=FALSE)
    if(!is.character(columns)||!length(columns)||anyNA(columns))stop("SPEC_MAPPING: role values are column names",call.=FALSE)
    if(is.data.frame(d)&&any(!columns%in%names(d)))stop("SPEC_MAPPING: unknown columns for ",n,call.=FALSE)
   }
  }
 }
 for(layer in spec$layers) {
  .vi_hl_named(layer,"layer")
  if(length(setdiff(names(layer),names(formals(vi_layer)))))stop("SPEC_LAYER: unknown layer setting",call.=FALSE)
 }
 if(!is.null(spec$design)).vi_hl_text(spec$design,"design",FALSE)
 if(length(spec$style))do.call(vi_design,spec$style)
 if(length(setdiff(names(spec$interactions),names(formals(vi_controls)))))stop("SPEC_INTERACTION: use named vi_controls settings",call.=FALSE)
 invisible(TRUE)
}
.vi_spec_compile <- function(spec,data,designs,inherited=list()) {
 style<-.vi_object_merge(inherited,if(is.null(spec$style))list() else spec$style)
 if(!is.null(spec$design)) {
  entry<-vi_design_inspect(designs,spec$design)
  style<-.vi_object_merge(entry$settings,style)
  if(entry$kind!="theme")style$native<-.vi_object_merge(entry$native,if(is.null(style$native))list() else style$native)
 }
 if(length(spec$children)) {
  charts<-lapply(spec$children,function(child){if(is.null(child$design))child$design<-spec$design;.vi_spec_compile(child,data,designs,style)})
  args<-spec$args
  if(spec$family=="board")return(do.call(vi_board,c(list(panels=charts),args)))
  if(spec$family=="tabs")return(do.call(vi_tabs,c(list(charts=charts),args)))
  return(do.call(vi_sections,c(list(sections=charts),args)))
 }
 if(spec$family=="native")chart<-vi_chart(.vi_spec_refs(spec$native,data),if(length(spec$interactions))do.call(vi_controls,.vi_spec_refs(spec$interactions,data)) else NULL)
 else {
  fun<-.vi_spec_constructor(spec$family);fields<-names(formals(fun))
  mapping<-lapply(spec$mapping,function(x)if(is.list(x))unlist(x,use.names=FALSE) else x)
  args<-c(mapping,.vi_spec_refs(spec$args,data))
  dname<-intersect(c("data","dt"),fields)
  if(length(dname))args[dname[[1L]]]<-list(data[[spec$data]])
  if(length(spec$layers))args$layers<-lapply(spec$layers,function(x)do.call(vi_layer,x))
  if(length(spec$interactions))args$controls<-do.call(vi_controls,.vi_spec_refs(spec$interactions,data))
  # Apply native extensions at the existing constructor boundary when supported.
  if(length(spec$native)) {
   key<-intersect(c("native","options"),fields)
   if(length(key))args[[key[[1L]]]]<-.vi_spec_refs(spec$native,data)
  }
  chart<-do.call(fun,args)
 }
 if(is.list(chart)&&!inherits(chart,c("vi_visualization","vi_chart","htmlwidget","vi_board","vi_tabs","vi_sections"))&&length(chart)) {
  chart<-vi_board(lapply(chart,function(x)if(length(style))vi_design_apply(x,do.call(vi_design,style)) else x))
 } else {
  if(!is.null(spec$design)&&entry$kind=="theme")chart<-vi_design_apply(chart,spec$design,designs)
  if(length(style)) {
   registered<-if(inherits(chart,"vi_visualization"))chart$specification$controls else chart$controls
   chart<-vi_design_apply(chart,do.call(vi_design,style))
   if(!is.null(registered$register_theme)) {
    if(inherits(chart,"vi_visualization")){chart$specification$controls$register_theme<-registered$register_theme;chart$specification$controls$theme<-registered$theme}
    else {chart$controls$register_theme<-registered$register_theme;chart$controls$theme<-registered$theme}
   }
  }
 }
 if(!is.null(spec$frames)) {
  fr<-spec$frames;.vi_hl_named(fr,"frames")
  if(is.null(fr$data_ref))stop("SPEC_FRAMES: use external data_ref",call.=FALSE)
  ref<-fr$data_ref;fr$data_ref<-NULL
  if(!ref%in%names(data))stop("SPEC_FRAMES: missing external frame reference",call.=FALSE)
  recipe<-spec;recipe$frames<-NULL
  # Scientific native constructors must rebuild from each supplied owner frame;
  # retained ordinary charts keep their more efficient existing frame adapter.
  if(inherits(chart,"vi_chart")&&!inherits(chart,"vi_process_scene")) {
   if(is.null(spec$data))stop("SPEC_FRAMES: native options need a constructor with a supplied data reference",call.=FALSE)
   snapshot<-data
   chart<-local({template<-recipe;inputs<-snapshot;reference<-spec$data
    function(frame){inputs[reference]<-list(frame);.vi_spec_compile(template,inputs,designs,inherited)}})
  }
  chart<-do.call(vi_evolution,c(list(chart=chart,frames=data[[ref]]),fr))
 }
 chart
}
vi_spec_render <- function(spec,data=list(),designs=NULL,render=TRUE) {
 vi_spec_validate(spec,data)
 chart<-.vi_spec_compile(spec,data,designs)
 if(isTRUE(render)&&inherits(chart,c("vi_visualization","vi_chart")))return(vi_render(chart))
 chart
}
vi_spec_inspect <- function(spec) {
 vi_spec_validate(spec)
 list(contract=spec$contract,version=spec$version,family=spec$family,data=spec$data,
 mapping=spec$mapping,arguments=names(spec$args),children=length(spec$children),
 external_data=TRUE,live_update=FALSE)
}
vi_spec_modify <- function(spec,...) {
 patch<-list(...)
 .vi_hl_named(patch,"patch")
 # Top-level replacement is explicit and predictable, including NULL removal.
 for(n in names(patch))spec[n]<-list(patch[[n]])
 vi_spec_validate(spec);spec
}
vi_spec_update <- function(proxy,spec,data=list(),...) {
 chart<-vi_spec_render(spec,data,render=FALSE)
 if(!inherits(chart,c("vi_visualization","vi_chart")))stop("SPEC_UPDATE: update one chart per proxy; use vi_update_many for displays",call.=FALSE)
 vi_update(proxy,chart=chart,...)
}
