#' Discover exported families or one constructor
#'
#' \code{Discover()} lists families, operations and themes.
#' \code{Discover("Lines")} returns parameter names, required names, data roles
#' and one example. It does not return documentation pages.
#' @param name Optional exported constructor or operation. Omit it for the index.
#' @return A list with families, or one constructor card.
#' @export
Discover <- function(name=NULL) {
 api <- .pe_authority()$public_api
 families <- sort(setdiff(names(api$charts), names(api$charts)[endsWith(names(api$charts),"Layer")]))
 families <- sort(union(families, intersect(c("Choropleth","GeoPoints","GeoRoutes","ThemeRiver","GeoBubbles","FlowGL","MatrixHeatmap","PictorialBar","EffectScatter","PolarLines","PolarBars","PolarScatter"), getNamespaceExports("PlotEngine"))))
 operations <- c("Update","Save","Open","Export","AddToSlide","SlideCapabilities","AddToDocument","DocumentCapabilities","SavePDF","Assets","Mount","Display","PlotOption","CaptureSize","Live","State","Play","Pause","Seek","Snapshot","Theme","Output","Render")
 if(is.null(name)) {
  themes <- sort(names(vi_designs()$entries))
  return(list(families=families, operations=operations, themes=themes, example="Discover('Lines')"))
 }
 exports <- getNamespaceExports("PlotEngine")
 if(!is.character(name)||length(name)!=1L||is.na(name)||!nzchar(name)||!(name %in% exports))
  stop("Discover: '",name,"' is not an exported PlotEngine name. Call Discover() for families, operations and themes.",call.=FALSE)
 fn <- get(name,envir=asNamespace("PlotEngine"),mode="function")
 if(!is.function(fn)) stop("Discover: ",name," is not callable.",call.=FALSE)
 fmls <- formals(fn)
 parameters <- names(fmls)
 required <- parameters[vapply(fmls,function(arg) is.symbol(arg)&&!nzchar(as.character(arg)),logical(1))]
 skip <- c("date_range","domain","relationships","relationship_id","reference","group","display","theme","width","height")
 declared <- if(name%in%names(api$family_roles)) names(api$family_roles[[name]]) else character()
 roles <- intersect(parameters, setdiff(declared, skip))
 if(!length(roles) && all(c("x","y") %in% parameters)) roles <- c("x","y")
 shown <- if(length(roles)) paste(utils::head(roles,3),paste0("'",utils::head(roles,3),"'"),sep="=",collapse=", ") else ""
 list(name=name, parameters=parameters, required=required, roles=roles,
      example=if(nzchar(shown)) paste0(name,"(data, ",shown,")") else paste0(name,"(...)"))
}
