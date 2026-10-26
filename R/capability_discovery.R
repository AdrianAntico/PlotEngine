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
#' @return Compact records with explicit inputs, shared specifications, examples and limitations.
#' @export
vi_discover <- function(intent=NULL, limit=5L, include_unavailable=FALSE,
                        compact=FALSE, roles=NULL, interactions=NULL,
                        executable=FALSE, input_kind=NULL) {
  if(!is.numeric(limit)||length(limit)!=1L||is.na(limit)||!is.finite(limit)||
     limit<1||limit!=floor(limit)) stop("limit must be a positive integer",call.=FALSE)
  if(!is.logical(include_unavailable)||length(include_unavailable)!=1L||is.na(include_unavailable))
    stop("include_unavailable must be TRUE or FALSE",call.=FALSE)
  for(n in c("compact","executable")) {
    value <- get(n)
    if(!is.logical(value)||length(value)!=1L||is.na(value))
      stop(n," must be TRUE or FALSE",call.=FALSE)
  }
  for(n in c("roles","interactions","input_kind")) {
    value <- get(n)
    if(!is.null(value)&&(!is.character(value)||anyNA(value)||any(!nzchar(value))))
      stop(n," must be explicit character names or NULL",call.=FALSE)
  }
  catalog <- vi_capability_catalog()
  if(is.null(intent)) {
    if(!is.null(roles)||!is.null(interactions)||!is.null(input_kind))
      stop("Supply an explicit intent when filtering roles, interactions or input_kind",call.=FALSE)
    return(catalog$discovery_contract$agent_start)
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
      (is.null(input_kind)||route$input_kind%in%input_kind)
    },d$constructors)
    filtered <- !is.null(roles)||!is.null(interactions)||!is.null(input_kind)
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
    record <- list(id=r$id,label=r$label,family=r$family,
      status=r$implementation$status,groups=d$groups,
      matched_phrases=as.list(phrases[hits>0]),required_inputs=d$required_inputs,
      constructors=routes,construction_status=d$construction_status,
      dimensions_geometry=d$dimensions_geometry,
      workflows=d$workflows,composition=d$composition,time_scenario=d$time_scenario,
      customization=d$customization,ecosystem=d$ecosystem,
      limits=r$implementation$remaining_gaps)
    if(isTRUE(compact)) {
      record <- list(id=r$id,label=r$label,status=r$implementation$status,
        construction_status=d$construction_status,
        constructors=lapply(routes,function(route)list(name=route$name,
          input_kind=route$input_kind,required_roles=route$required_roles,
          role_aliases=route$role_aliases,
          required_args=route$required_args,inputs=route$external_inputs,
          interactions=route$supported_interactions,
          interaction_requirements=route$interaction_requirements,
          minimal_spec=route$minimal_spec,
          argument_names=.vi_discovery_arguments(route$name))),
        workflow=.vi_discovery_workflow(catalog,routes),
        preparation=d$preparation,
        related=d$related,
        example=if(length(d$workflows))d$workflows[[1L]]$entry else NULL,
        limits=r$implementation$remaining_gaps)
    }
    results[[length(results)+1L]] <- record
    scores <- c(scores,score)
  }
  if(length(results))results <- results[utils::head(order(-scores,seq_along(scores)),limit)]
  structure(results,class=c("vi_discovery","list"),catalog_version=catalog$catalog_version,
    discovery_version="1.0.0",intent=intent)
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
  as.list(setdiff(names(formals(fun)),c("data","dt","...")))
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
