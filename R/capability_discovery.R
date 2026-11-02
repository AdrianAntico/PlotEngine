# Discovery reads the authoritative catalog; it does not infer analytical meaning.
.vi_intent_tokens <- function(x) {
  words <- strsplit(tolower(gsub("[^[:alnum:]]+", " ", x)), " +")[[1L]]
  unique(setdiff(words, c("", "a", "an", "the", "i", "how", "do", "can", "to", "of",
    "and", "or", "with", "what", "which", "is", "are", "my", "show", "visualize", "represent")))
}

#' Discover maintained capabilities by declared analytical intent
#' @param intent A nonempty analytical intent, or NULL for a compact start guide.
#' @param limit Maximum number of results (positive integer).
#' @param include_unavailable Include roadmap and deferred capabilities.
#' @param compact Return small executable cards instead of full discovery descriptions.
#' @param roles Explicit available constructor mapping-role names or declared per-route aliases; no column-name inference.
#' @param interactions Required declared interaction IDs.
#' @param executable Require an implemented shared-spec constructor.
#' @param input_kind Explicit primary input representation, such as table or prepared_network.
#' @param data_refs Optional names of external supplied datasets available to the caller. Filters templates by exact reference names, without inspecting data.
#' @return Compact records with explicit inputs, shared specifications, examples and limitations.
#' @export
vi_discover <- function(intent=NULL, limit=5L, include_unavailable=FALSE,
                        compact=FALSE, roles=NULL, interactions=NULL,
                        executable=FALSE, input_kind=NULL, data_refs=NULL) {
  if(!is.numeric(limit)||length(limit)!=1L||is.na(limit)||!is.finite(limit)||
     limit<1||limit!=floor(limit)) stop("limit must be a positive integer",call.=FALSE)
  if(!is.logical(include_unavailable)||length(include_unavailable)!=1L||is.na(include_unavailable))
    stop("include_unavailable must be TRUE or FALSE",call.=FALSE)
  for(n in c("compact","executable")) {
    value <- get(n)
    if(!is.logical(value)||length(value)!=1L||is.na(value))
      stop(n," must be TRUE or FALSE",call.=FALSE)
  }
  for(n in c("roles","interactions","input_kind","data_refs")) {
    value <- get(n)
    if(!is.null(value)&&(!is.character(value)||anyNA(value)||any(!nzchar(value))))
      stop(n," must be explicit character names or NULL",call.=FALSE)
  }
  catalog <- vi_capability_catalog()
  if(is.null(intent)) {
    if(!is.null(roles)||!is.null(interactions)||!is.null(input_kind)||!is.null(data_refs))
      stop("Supply an explicit intent when filtering roles, interactions, input_kind or data_refs",call.=FALSE)
    out<-catalog$discovery_contract$agent_start
    out$layout<-"Display(main=a,side=b,layout=c(\'main main side\'),breakpoints=list(\'900\'=c(\'main side\'))); vi_relayout/vi_edit_view/vi_layout_inspect; Lines(data,x,y,group=,display=\'grid\'|\'tabs\'|\'sections\'|layout list); Display() composes charts the caller already built"
    out$world<-"vi_world(data, ..., time=, keys=, scenario=) returns an ordinary editable board"
    out$guide<-"vi_world(..., guide=list(heading=column,text=column,xlim=c(min_column,max_column),ylim=c(min_column,max_column),point=c(x_column,y_column,text_column))); first supplied observation per state provides reversible presentation only"
    out$experience_choices<-catalog$discovery_contract$experience_choices
    out$experience_limits<-catalog$discovery_contract$experience_limits
    return(out)
  }
  .vi_hl_text(intent,"intent",FALSE)
  query <- .vi_intent_tokens(intent)
  all_routes <- unlist(lapply(catalog$capabilities,function(r)r$discovery$constructors),recursive=FALSE)
  allowed_interactions <- unique(unlist(lapply(all_routes,`[[`,"supported_interactions"),use.names=FALSE))
  allowed_kinds <- unique(unlist(lapply(all_routes,`[[`,"input_kind"),use.names=FALSE))
  if(length(setdiff(interactions,allowed_interactions)))stop("Unknown declared interaction: ",paste(setdiff(interactions,allowed_interactions),collapse=", "),call.=FALSE)
  if(length(setdiff(input_kind,allowed_kinds)))stop("Unknown input_kind: ",paste(setdiff(input_kind,allowed_kinds),collapse=", "),call.=FALSE)
  results <- list(); scores <- numeric()
  if(length(query)) for(r in catalog$capabilities) {
    available <- startsWith(r$implementation$status,"IMPLEMENTED")
    if(!available&&!include_unavailable) next
    d <- r$discovery
    routes <- Filter(function(route) {
      (is.null(roles)||.vi_discovery_roles_match(route,roles))&&
      (is.null(interactions)||all(interactions%in%unlist(route$supported_interactions,use.names=FALSE)))&&
      (is.null(input_kind)||route$input_kind%in%input_kind)&&
      (is.null(data_refs)||all(.vi_discovery_references(route$minimal_spec)%in%data_refs))
    },d$constructors)
    filtered <- !is.null(roles)||!is.null(interactions)||!is.null(input_kind)||!is.null(data_refs)
    direct_call <- FALSE
    if(!length(routes)&&!filtered&&startsWith(r$implementation$status,"IMPLEMENTED")) {
      direct <- .vi_direct_constructor(r$id)
      if(!is.null(direct)) { routes <- list(direct); direct_call <- TRUE }
    }
    if((executable&&(!available||!length(routes)))||(filtered&&!length(routes)))next
    phrases <- unique(c(unlist(lapply(d$intents,`[[`,"phrases"),use.names=FALSE),
      r$id,r$label,unlist(lapply(routes,`[[`,"name"),use.names=FALSE)))
    matches <- lapply(phrases,function(p) intersect(query,.vi_intent_tokens(p)))
    hits <- lengths(matches)
    if(!length(hits)||!any(hits)) next
    # Prefer a declared phrase covering the query; ties retain catalog order.
    phrase_scores <- vapply(seq_along(phrases),function(i) {
      tokens <- .vi_intent_tokens(phrases[i]); n <- hits[i]
      if(!n) return(0)
      n/length(query) + n/max(1,length(tokens)) + if(setequal(tokens,query)) 2 else 0
    },numeric(1))
    score <- max(phrase_scores)
    routes <- lapply(routes,function(route) {
      route$bindings <- .vi_discovery_bindings(route$minimal_spec,all_routes)
      route
    })
    record <- list(id=r$id,label=r$label,family=r$family,
      status=r$implementation$status,groups=d$groups,
      matched_phrases=as.list(phrases[hits>0]),required_inputs=d$required_inputs,
      constructors=routes,construction_status=d$construction_status,
      dimensions_geometry=d$dimensions_geometry,
      workflows=d$workflows,composition=d$composition,time_scenario=d$time_scenario,
      customization=d$customization,ecosystem=d$ecosystem,
      field_contract=catalog$discovery_contract$spec_field_contract,
      limits=r$implementation$remaining_gaps)
    if(isTRUE(compact)) {
      record <- list(id=r$id,label=r$label,status=r$implementation$status,
        construction_status=d$construction_status,
        constructors=lapply(routes,function(route){
          card<-list(name=route$name,
            input_kind=route$input_kind,required_roles=route$required_roles,
            role_aliases=route$role_aliases,
            required_args=route$required_args,inputs=route$external_inputs,
            interactions=route$supported_interactions,
            interaction_requirements=route$interaction_requirements,
            minimal_spec=route$minimal_spec,
            bindings=route$bindings,
            argument_names=.vi_discovery_arguments(route$name))
          if(!is.null(route$call)) card$call<-route$call
          card
        }),
        field_contract=catalog$discovery_contract$spec_field_contract,
        workflow=.vi_discovery_workflow(catalog,routes),
        preparation=d$preparation,
        related=d$related,
        example=if(length(d$workflows))d$workflows[[1L]]$entry else NULL,
        limits=r$implementation$remaining_gaps)
    }
    if(!is.null(d$public_api))record$public_api<-d$public_api
    if(!is.null(d$lifecycle))record$workflow<-d$lifecycle
    if(isTRUE(direct_call)) record$construction_status <- "PUBLIC_CALLABLE"
    results[[length(results)+1L]] <- record
    scores <- c(scores,score)
  }
  if(length(results))results <- results[utils::head(order(-scores,seq_along(scores)),limit)]
  structure(results,class=c("vi_discovery","list"),catalog_version=catalog$catalog_version,
    discovery_version="1.0.0",intent=intent)
}

# Describe reference locations in the existing shared specification. This is
# introspection only: no compilation, evaluation, or supplied-table traversal.
.vi_discovery_references <- function(spec) {
  refs <- character()
  visit <- function(x, key=NULL) {
    if(!is.list(x)) return(invisible(NULL))
    if(identical(names(x),"data_ref")&&is.character(x$data_ref)) refs <<- c(refs,x$data_ref)
    if(identical(x$contract,"visualizationintelligence.spec")&&is.character(x$data)) refs <<- c(refs,x$data)
    if(identical(key,"frames")&&is.character(x$data_ref)) refs <<- c(refs,x$data_ref)
    for(i in seq_along(x)) {
      child_key <- if(length(names(x)))names(x)[i] else NULL
      if(!is.null(child_key)&&child_key%in%c("native","style","interactions","metadata"))next
      visit(x[[i]],child_key)
    }
  }
  visit(spec)
  unique(refs)
}

.vi_discovery_bindings <- function(spec,routes) {
  out <- list()
  visit <- function(x,path="spec") {
    if(!is.list(x)) return(invisible(NULL))
    if(identical(x$contract,"visualizationintelligence.spec")) {
      route <- Filter(function(r)identical(r$name,x$family),routes)
      kinds <- if(length(route))route[[1L]]$mapping_contract else NULL
      if(is.character(x$data)) out[[length(out)+1L]] <<- list(path=path,
        data_ref=x$data,family=x$family,columns=x$mapping,
        column_kinds=kinds[names(x$mapping)])
      if(is.list(x$frames))out[[length(out)+1L]] <<- list(path=paste0(path,".frames"),
        data_ref=x$frames$data_ref,columns=x$frames[intersect(c("time","keys","scenario"),names(x$frames))],
        meaning="Column references; select exact supplied keys. State-kind constants belong in metadata.")
    }
    if(identical(names(x),"data_ref"))out[[length(out)+1L]] <<- list(path=path,data_ref=x$data_ref,
      meaning="External object reference; not a column name or literal value.")
    for(i in seq_along(x)) {
      key<-if(length(names(x)))names(x)[i] else ""
      if(key%in%c("native","style","interactions","metadata"))next
      if(is.list(x[[i]]))visit(x[[i]],paste0(path,".",if(nzchar(key))key else i))
    }
  }
  visit(spec)
  out
}

#' @export
print.vi_discovery <- function(x,...) {
  cat("VI intent discovery: ",length(x)," result(s) for ",attr(x,"intent"),"\n",sep="")
  for(r in x) cat(r$id," | ",r$construction_status," | ",r$label,"\n",sep="")
  invisible(x)
}

# Read callable signatures, rather than maintaining a second argument registry.
.vi_discovery_arguments <- function(name) {
  if(!is.character(name)||length(name)!=1L||!name%in%getNamespaceExports("VisualizationIntelligence"))return(list())
  fun<-getExportedValue("VisualizationIntelligence",name)
  if(!is.function(fun))return(list())
  as.list(setdiff(names(formals(fun)),"..."))
}

# Families whose catalog card predates the public constructor. The callable is live.
.vi_direct_constructor <- function(id) {
  # A list, not a named atomic vector: a missing name on an atomic vector errors.
  if(!is.character(id)||length(id)!=1L||is.na(id)) return(NULL)
  name <- list(
    "echarts.pie"="Pie","echarts.funnel"="Funnel","echarts.gauge"="Gauge",
    "echarts.candlestick"="Candles","echarts.boxplot"="Boxes",
    "echarts.treemap"="Treemap","echarts.sunburst"="Sunburst",
    "echarts.radar"="Radar","echarts.tree"="Tree","echarts.calendar"="Calendar",
    "echarts.bar3D"="Bar3D","echarts.chord"="Chord","compose.radial_tree"="Tree",
    "compose.mixed_axes"="Bars","interaction.linked"="Display"
  )[[id]]
  if(is.null(name)||!name%in%getNamespaceExports("VisualizationIntelligence")) return(NULL)
  call <- list(
    "echarts.pie"="Pie(data, label, value)","echarts.funnel"="Funnel(data, label, value)",
    "echarts.gauge"="Gauge(data, value, min, max)","echarts.candlestick"="Candles(data, x)",
    "echarts.boxplot"="Boxes(data, label, lower, q1, median, q3, upper, group=group)",
    "echarts.treemap"="Treemap(data, roots)","echarts.sunburst"="Sunburst(data, roots)",
    "echarts.radar"="Radar(data, variables, bounds)","echarts.tree"="Tree(data, id, parent)",
    "echarts.calendar"="Calendar(data, date, value)","echarts.bar3D"="Bar3D(data, x, y, z)",
    "echarts.chord"="Chord(nodes, relationships, value=\"value\")",
    "compose.radial_tree"="Tree(data, id, parent, layout=\"radial\")",
    "compose.mixed_axes"="Bars(data, x, y, layers=list(vi_layer(other, type=\"line\", axis=1L)))",
    "interaction.linked"="Display(chart_a, chart_b, link=\"shared-group\", link_mode=\"selection\")"
  )[[id]]
  list(name=name,input_kind="table",required_roles=list(),role_aliases=list(),
    required_args=list(),external_inputs=list(),supported_interactions=list(),
    interaction_requirements=list(),minimal_spec=list(),direct_call=TRUE,call=unname(call))
}

.vi_discovery_workflow <- function(catalog,routes) {
  if(!length(routes))return(list(status="not_executable",next_step="No constructor is advertised. Use an implemented supplied-data capability; do not infer missing analytical results."))
  guide<-catalog$discovery_contract$agent_workflow
  supported<-unique(unlist(lapply(routes,`[[`,"supported_interactions"),use.names=FALSE))
  fields<-c("construction","modification","portable")
  if("multi_view"%in%supported)fields<-c(fields,"composition")
  if("identity_selection"%in%supported)fields<-c(fields,"selection")
  if("supplied_frames"%in%supported)fields<-c(fields,"frames","frame_selection","frame_limits")
  guide[fields]
}

# Aliases are explicitly declared per route, never inferred from data columns.
.vi_discovery_roles_match <- function(route,roles) {
  required<-unlist(route$required_roles,use.names=FALSE)
  all(vapply(required,function(role)any(c(role,unlist(route$role_aliases[[role]],use.names=FALSE))%in%roles),logical(1)))
}
