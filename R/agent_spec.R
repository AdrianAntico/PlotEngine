# A declarative compiler over VI's public API, never a second rendering model.
vi_spec <- function(family,data=NULL,mapping=list(),args=list(),layers=list(),
 style=list(),native=list(),children=list(),interactions=list(),frames=NULL,design=NULL) {
 x<-list(contract="plotengine.spec",version="1.0",family=family,data=data,
 mapping=mapping,args=args,layers=layers,style=style,native=native,children=children,
 interactions=interactions,frames=frames,design=design)
 vi_spec_validate(x);x
}
.vi_spec_constructor <- function(family) {
 # Only exported chart constructors are callable. Arbitrary R calls/eval are absent.
 ordinary<-c("Chord","TransitionGraph","TransitionBoard","Distribution","Radar","Tree","Calendar","Bar3D","Bars","Lines","Areas","Points","Forest","Ternary","Surface3D","Heatmap","Candles","Funnel","Gauge","Diagnostics","Boxes","Scene","Transitions","Parallel","Evolution","Pie","Histogram","SurfaceViews","Vectors")
 allowed<-c(ordinary,"vi_bar","vi_line","vi_area","vi_scatter","vi_create","vi_chart_layers",
 "vi_forest","vi_ternary","vi_surface_3d","vi_points_3d","vi_path_3d","vi_vectors_3d",
 "vi_vector_field","vi_contour_geometry","vi_surface_views","vi_interval_fan","vi_event_time_views",
 "vi_rectangle_regions","vi_distribution","vi_diagnostic","vi_parallel","vi_transition_views","vi_process_scene","vi_scene","vi_sankey",
 "vi_network","vi_treemap","vi_sunburst","vi_candlestick","vi_funnel","vi_gauge","vi_heatmap")
 # Shared-spec 1.0 retains its scientific role vocabulary. Compile through
 # the existing captured engine, not the replacement public constructor's
 # configuration formals. The whitelist remains the execution boundary.
 engine<-function(name) {
  captured<-get0('.pe_family_engines',envir=asNamespace('PlotEngine'))
  if(is.list(captured)&&is.function(captured[[name]]))captured[[name]] else get(name,envir=asNamespace('PlotEngine'))
 }
 if(family%in%allowed)return(engine(family))
 records<-vi_capabilities();r<-Filter(function(x)identical(x$id,family),records)
 if(length(r)==1L) {
  names<-unique(vapply(r[[1L]]$discovery$constructors,function(x)x$name,""))
  names<-intersect(names,allowed)
  if(length(names)==1L)return(engine(names))
 }
 stop("SPEC_FAMILY: unknown or ambiguous family; supply one supported public constructor",call.=FALSE)
}
.vi_spec_refs <- function(x,data) {
 # Imported JSON cannot authorize itself. A trust field in the object is ignored.
 if(is.list(x)&&!inherits(x,"JS_EVAL")&&!is.null(names(x))&&"javascript"%in%names(x)&&is.character(x$javascript)&&length(x$javascript)==1L&&!anyNA(x$javascript)&&all(names(x)%in%c("javascript","trust"))) {
  if(!isTRUE(.vi_trust_enabled()))stop("SPEC_CALLBACK: imported specifications cannot carry executable JavaScript",call.=FALSE)
  js<-htmlwidgets::JS(x$javascript);attr(js,"vi_authorized")<-TRUE;return(js)
 }
 if(is.list(x)&&identical(names(x),"data_ref")) {
  .vi_hl_text(x$data_ref,"data_ref",FALSE)
  if(!x$data_ref%in%names(data))stop("SPEC_DATA: missing external reference ",x$data_ref,call.=FALSE)
  return(data[[x$data_ref]])
 }
 if(is.list(x))return(lapply(x,.vi_spec_refs,data=data))
 x
}
.vi_spec_callback_args <- function(arguments) {
 for(n in intersect(c("on_click","on_hover","tooltip_formatter"),names(arguments))) {
  v<-arguments[[n]]
  if(is.null(v)||inherits(v,"JS_EVAL"))next
  if(is.character(v)) {
   if(!isTRUE(.vi_trust_enabled()))stop("SPEC_CALLBACK: imported specifications cannot carry executable JavaScript",call.=FALSE)
   arguments[[n]]<-vi_as_handler(v)
  }
 }
 arguments
}
.vi_spec_controls <- function(interactions,data) {
 interactions$selection<-NULL
 if(!length(interactions))return(NULL)
 do.call(vi_controls,.vi_spec_refs(interactions,data))
}
vi_spec_validate <- function(spec,data=NULL,designs=NULL) {
 .vi_portable(spec,"spec")
 .vi_hl_named(spec,"spec")
 allowed<-c("contract","version","family","data","mapping","args","layers","style","native","children","interactions","frames","design")
 if(length(setdiff(names(spec),allowed)))stop("SPEC_FIELD: unknown specification field",call.=FALSE)
 if(!identical(spec$contract,"plotengine.spec")||!identical(spec$version,"1.0"))stop("SPEC_VERSION: unsupported contract/version",call.=FALSE)
 .vi_hl_text(spec$family,"family",FALSE)
 for(n in c("mapping","args","style","native","interactions"))if(!is.null(spec[[n]])) .vi_hl_named(spec[[n]],n)
 for(n in c("layers","children"))if(!is.null(spec[[n]])&&(!is.list(spec[[n]])||is.data.frame(spec[[n]])))stop("SPEC_STRUCTURE: ",n," requires an array",call.=FALSE)
 if(!is.null(spec$data)).vi_hl_text(spec$data,"data reference",FALSE)
 reserved<-c("data","dt","native","options","layers","controls")
 if(length(intersect(names(spec$args),c(reserved,names(spec$mapping)))))stop("SPEC_ARGUMENT: reserved or duplicated constructor argument",call.=FALSE)
 if(length(spec$children)) {
  if(!spec$family%in%c("board","tabs","sections"))stop("SPEC_COMPOSITION: children need board, tabs or sections",call.=FALSE)
  for(child in spec$children)vi_spec_validate(child,data,designs)
 } else if(spec$family=="native") {
  if(length(spec$mapping)||length(spec$layers)||!is.null(spec$data))stop("SPEC_NATIVE: use args data_ref in native options; mappings belong to constructors",call.=FALSE)
 } else {
  fun<-.vi_spec_constructor(spec$family);fields<-names(formals(fun))
  if(length(spec$layers)&&!"layers"%in%fields)stop("SPEC_LAYER: constructor does not accept layers",call.=FALSE)
  bad<-setdiff(c(names(spec$mapping),names(spec$args)),fields)
  if(length(bad))stop("SPEC_ARGUMENT: unknown constructor arguments: ",paste(bad,collapse=", "),call.=FALSE)
  required<-fields[vapply(formals(fun),function(x)identical(x,quote(expr=)),logical(1))]
  required<-setdiff(required,c("data","dt"))
  supplied <- c(spec$mapping,spec$args)
  present <- names(supplied)[!vapply(supplied,is.null,logical(1))]
  absent <- setdiff(required,present)
  # Public aliases made formals nullable, not the scientific roles optional.
  # Read the constructor's existing .vi_role calls rather than duplicating a
  # family/schema table. No constructor execution or observation access here.
  roles <- function(expr) {
   if(!is.call(expr))return(invisible(NULL))
   if(identical(expr[[1L]],as.name(".vi_mapping_aliases"))) {
    tryCatch(.vi_mapping_aliases(spec$data,supplied[["XVar"]],supplied[["YVar"]],NULL,supplied[["x"]],supplied[["y"]]),
     error=function(e)stop("SPEC_MAPPING: missing required or conflicting data/x/y inputs: ",conditionMessage(e),call.=FALSE))
   }
   if(identical(expr[[1L]],as.name(".vi_role")) && length(expr)>=4L) {
    call <- match.call(.vi_role,expr)
    canonical <- call$canonical; alias <- call$alias
    if(is.symbol(canonical)&&is.symbol(alias)&&!identical(call$required,FALSE)) {
     pair <- c(as.character(canonical),as.character(alias))
     if(all(pair%in%fields)&&!any(pair%in%c("data","dt"))&&!any(pair%in%present))absent <<- union(absent,as.character(call$role))
    }
   }
   children <- as.list(expr)[-1L]
   for(i in seq_along(children)) {
    # A blank subscript is a missing argument, not an expression to evaluate.
    if(!identical(unname(children[i]),unname(alist(.=))))roles(children[[i]])
   }
   invisible(NULL)
  }
  roles(base::body(fun))
  if(length(absent))stop("SPEC_MAPPING: missing required inputs: ",paste(absent,collapse=", "),call.=FALSE)
  if(is.null(spec$data)&&any(c("data","dt")%in%fields))stop("SPEC_DATA: constructor requires an external data reference",call.=FALSE)
  if(!is.null(data)&&!is.null(spec$data)) {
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
 if(!is.null(spec$design)){.vi_hl_text(spec$design,"design",FALSE);if(!is.null(designs))vi_design_inspect(designs,spec$design)}
 if(length(spec$style))do.call(vi_design,spec$style)
 if(length(setdiff(names(spec$interactions),c(names(formals(vi_controls)),"selection"))))stop("SPEC_INTERACTION: use named vi_controls settings",call.=FALSE)
 if(!is.null(spec$interactions$selection)) {
  .vi_hl_named(spec$interactions$selection,"selection")
  if(length(setdiff(names(spec$interactions$selection),setdiff(names(formals(vi_selection)),"chart"))))stop("SPEC_SELECTION: unknown selection argument",call.=FALSE)
 }
 invisible(TRUE)
}
.vi_spec_frame_source <- function(spec,data) {
 fr<-.vi_spec_refs(spec$frames,data);.vi_hl_named(fr,"frames")
 .vi_hl_text(fr$data_ref,"frame data reference",FALSE)
 if(!fr$data_ref%in%names(data))stop("SPEC_FRAMES: missing external frame reference",call.=FALSE)
 if(length(spec$children))stop("SPEC_FRAMES: put frames on display children",call.=FALSE)
 ref<-fr$data_ref;fr$data_ref<-NULL
 for(n in c("keys","scenario","labels"))if(is.list(fr[[n]]))fr[[n]]<-unlist(fr[[n]],use.names=FALSE)
 roles<-intersect(names(fr),c("time","keys","scenario","frame_registry","metadata"))
 frames<-do.call(.vi_evolution_frames,c(list(frames=data[[ref]],provided=roles),fr[roles]));fr[roles]<-NULL
 list(frames=frames,args=fr)
}
.vi_spec_compile <- function(spec,data,designs,inherited=list()) {
 if(!is.null(spec$frames)) {
  supplied<-.vi_spec_frame_source(spec,data)
  frames<-supplied$frames;fr<-supplied$args
  index<-if(is.null(fr$index))1L else fr$index
  first<-if(inherits(frames,"vi_relationship_frames"))vi_relationship_frame(frames,index) else vi_frame_data(frames,index)
  recipe<-spec;recipe$frames<-NULL;inputs<-data
  if(!is.null(spec$data))inputs[spec$data]<-list(first)
  chart<-.vi_spec_compile(recipe,inputs,designs,inherited)
  if(inherits(chart,"vi_chart")&&!inherits(chart,"vi_process_scene")) {
   if(is.null(spec$data))stop("SPEC_FRAMES: native options need a constructor with a supplied data reference",call.=FALSE)
   chart<-local({template<-recipe;sources<-data;reference<-spec$data;registry<-designs;parent_style<-inherited
    function(frame){sources[reference]<-list(frame);.vi_spec_compile(template,sources,registry,parent_style)}})
  }
  return(do.call(vi_evolution,c(list(chart=chart,frames=frames),fr)))
 }
 style<-.vi_object_merge(inherited,if(is.null(spec$style))list() else spec$style)
 if(!is.null(spec$design)) {
  entry<-vi_design_inspect(designs,spec$design)
  style<-.vi_object_merge(entry$settings,style)
  if(entry$kind!="theme")style$native<-.vi_object_merge(entry$native,if(is.null(style$native))list() else style$native)
 }
 if(length(spec$children)) {
  charts<-lapply(spec$children,function(child){if(is.null(child$design))child$design<-spec$design;.vi_spec_compile(child,data,designs,style)})
  args<-spec$args
  if(is.list(args$titles))args$titles<-unlist(args$titles,use.names=FALSE)
  if(spec$family=="board")return(do.call(vi_board,c(list(panels=charts),args)))
  if(spec$family=="tabs")return(do.call(vi_tabs,c(list(charts=charts),args)))
  return(do.call(vi_sections,c(list(sections=charts),args)))
 }
 if(spec$family=="native")chart<-vi_chart(.vi_spec_refs(spec$native,data),.vi_spec_controls(spec$interactions,data))
 else {
  fun<-.vi_spec_constructor(spec$family);fields<-names(formals(fun))
  mapping<-lapply(spec$mapping,function(x)if(is.list(x))unlist(x,use.names=FALSE) else x)
  arguments<-.vi_spec_callback_args(.vi_spec_refs(spec$args,data))
  vector_arguments<-c("intervals","palette","colors","variables","at_x","at_y","xlim","ylim","zlim","labels","domain","dimensions","size_range","color_limits","size_limits","color_scale","y_axis","keys","scenario")
  for(n in intersect(names(arguments),vector_arguments)) {
   v<-arguments[[n]]
   if(is.list(v)&&is.null(names(v))&&length(v)&&all(vapply(v,function(z)is.atomic(z)&&length(z)==1L,logical(1))))
    arguments[[n]]<-unlist(v,use.names=FALSE)
  }
  args<-c(mapping,arguments)
  dname<-intersect(c("data","dt"),fields)
  if(length(dname))args[dname[[1L]]]<-list(data[[spec$data]])
  if(length(spec$layers))args$layers<-lapply(spec$layers,function(x)do.call(vi_layer,.vi_spec_refs(x,data)))
  if(length(spec$interactions))args$controls<-.vi_spec_controls(spec$interactions,data)
  # Apply native extensions at the existing constructor boundary when supported.
  if(length(spec$native)) {
   key<-intersect(c("native","options"),fields)
   if(length(key))args[[key[[1L]]]]<-.vi_spec_refs(spec$native,data)
  }
  chart<-do.call(fun,args)
 }
 if(!is.null(spec$interactions$selection)) {
  selection<-spec$interactions$selection
  if(is.list(selection$keys))selection$keys<-unlist(selection$keys,use.names=FALSE)
  chart<-do.call(vi_selection,c(list(chart=chart),selection))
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

 chart
}
vi_spec_render <- function(spec,data=list(),designs=NULL,render=TRUE) {
 vi_spec_validate(spec,data,designs)
 chart<-.vi_spec_compile(spec,data,designs)
 if(isTRUE(render)&&inherits(chart,c("vi_visualization","vi_chart")))return(vi_render(chart))
 chart
}
vi_spec_inspect <- function(spec,data=NULL,designs=NULL) {
 vi_spec_validate(spec,data,designs)
 list(contract=spec$contract,version=spec$version,family=spec$family,data=spec$data,
 mapping=spec$mapping,arguments=names(spec$args),children=length(spec$children),
 external_data=TRUE,live_update=FALSE,binding="unbound specification",
 update_api=if(length(spec$children))"vi_update_many" else "vi_spec_update",
 arguments_values=spec$args,style=spec$style,design=spec$design,frames=spec$frames,interactions=spec$interactions)
}
vi_spec_modify <- function(spec,...) {
 patch<-list(...)
 .vi_hl_named(patch,"patch")
 # Top-level replacement is explicit and predictable, including NULL removal.
 for(n in names(patch))spec[n]<-list(patch[[n]])
 vi_spec_validate(spec);spec
}
vi_spec_update <- function(proxy,spec,data=list(),designs=NULL,...) {
 vi_spec_validate(spec,data,designs)
 if(!is.null(spec$frames)) {
  .vi_proxy_check(proxy);.vi_frame_proxy_sync(proxy)
  supplied<-.vi_spec_frame_source(spec,data);recipe<-spec;recipe$frames<-NULL
  old<-if(inherits(proxy$chart,"vi_visualization"))proxy$chart$specification$controls else proxy$chart$controls
  builder<-local({template<-recipe;inputs<-data;registry<-designs;reference<-spec$data;initial<-vi_as_controls(old)
   preserve_init<-(length(spec$style)||!is.null(spec$design))&&is.null(spec$interactions$theme)
   keep_events<-is.null(spec$interactions$on)&&!any(c("on_click","on_hover")%in%names(spec$args))
   function(frame){
    values<-inputs;if(!is.null(reference))values[reference]<-list(frame)
    x<-.vi_spec_compile(template,values,registry)
    if(preserve_init){controls<-if(inherits(x,"vi_visualization"))x$specification$controls else x$controls;controls<-vi_as_controls(controls)
     controls$theme<-initial$theme;controls$register_theme<-initial$register_theme
     if(inherits(x,"vi_visualization"))x$specification$controls<-controls else {x$controls<-controls;if(!is.null(x$scene))x$scene$initialization_controls<-controls}}
    if(keep_events){controls<-if(inherits(x,"vi_visualization"))x$specification$controls else x$controls;controls<-vi_as_controls(controls);controls$on<-initial$on
     if(inherits(x,"vi_visualization"))x$specification$controls<-controls else x$controls<-controls}
    x
   }
  })
  settings<-proxy$frame_settings;if(is.null(settings))settings<-list()
  settings$labels<-NULL
  settings<-.vi_object_merge(settings,supplied$args)
  if(is.null(settings$index))settings$index<-if(is.null(proxy$frame_position))1L else proxy$frame_position
  if(!is.null(spec$interactions$on)||any(c("on_click","on_hover")%in%names(spec$args))) {
   sample<-.vi_frame_chart(builder,supplied$frames,settings$index)
   controls<-if(inherits(sample,"vi_visualization"))sample$specification$controls else sample$controls
   vi_events(proxy,on=controls$on)
  }
  return(do.call(vi_bind_frames,c(list(proxy=proxy,frames=supplied$frames,chart=builder),settings,list(...))))
 }
 chart<-vi_spec_render(spec,data,designs,render=FALSE)
 if(!inherits(chart,c("vi_visualization","vi_chart")))stop("SPEC_UPDATE: update one chart per proxy; use vi_update_many for displays",call.=FALSE)
 # Semantic designs are option updates, not engine initialization changes.
 # Explicit native interaction/theme initialization retains the existing refusal.
 if((length(spec$style)||!is.null(spec$design))&&is.null(spec$interactions$theme)) {
  old<-if(inherits(proxy$chart,"vi_visualization"))proxy$chart$specification$controls else proxy$chart$controls
  new<-if(inherits(chart,"vi_visualization"))chart$specification$controls else chart$controls
  old<-vi_as_controls(old);new<-vi_as_controls(new)
  new$theme<-old$theme;new$register_theme<-old$register_theme
  if(inherits(chart,"vi_visualization"))chart$specification$controls<-new else chart$controls<-new
 }
 vi_update(proxy,chart=chart,...)
}

# Small object patches preserve unrelated constructor choices; no second compiler.
vi_spec_patch <- function(spec,mapping=list(),args=list(),style=list(),native=list(),interactions=list()) {
 for(field in c("mapping","args","style","native","interactions")) {
  patch<-get(field);.vi_hl_named(patch,field)
  spec[[field]]<-.vi_object_merge(if(is.null(spec[[field]]))list() else spec[[field]],patch)
 }
 vi_spec_validate(spec);spec
}

# Shared JSON carries external data references, never embedded observation tables.
vi_spec_export <- function(spec,file=NULL) {
 vi_spec_validate(spec)
 text<-as.character(jsonlite::toJSON(spec,auto_unbox=TRUE,null="null",digits=17,pretty=TRUE))
 if(!is.null(file)){.vi_hl_text(file,"file",FALSE);if(file.exists(file))stop("SPEC_EXPORT: file exists",call.=FALSE);writeLines(text,file,useBytes=TRUE)}
 text
}
vi_spec_import <- function(text=NULL,file=NULL) {
 if(!is.null(file)){if(!is.null(text))stop("SPEC_IMPORT: choose text or file",call.=FALSE);text<-paste(readLines(file,warn=FALSE,encoding="UTF-8"),collapse="\n")}
 .vi_hl_text(text,"text",FALSE)
 spec<-jsonlite::fromJSON(text,simplifyVector=FALSE)
 vi_spec_validate(spec);spec
}
