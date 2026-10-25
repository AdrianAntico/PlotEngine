# Catalog is generated package documentation/discovery, not an admission registry.
# JSON is the source artifact; RDS is a generated reader cache with source checksum.

#' Read the versioned visualization capability catalog
#' @param version Catalog version; default 0.3.0 retains explicit 0.2.0/0.1.1/0.1.0 access.
#' @return Catalog metadata, capability records and source crosswalks.
#' @export
vi_capability_catalog <- function(version=c("0.3.0","0.2.0","0.1.1","0.1.0")) {
  version <- match.arg(version)
  path <- system.file("catalog", paste0("visualization-capabilities-",version,".rds"),
                      package = "VisualizationIntelligence")
  if (!nzchar(path)) stop("Installed capability catalog is missing.", call. = FALSE)
  result <- readRDS(path)
  if (!identical(result$catalog_version, version) ||
      !identical(result$schema_version, "1.0.0") || !is.list(result$capabilities))
    stop("Unsupported or malformed installed capability catalog.", call. = FALSE)
  json <- system.file("catalog", paste0("visualization-capabilities-",version,".json"),
                      package = "VisualizationIntelligence")
  if (!nzchar(json) || !identical(result$generated_cache$source_md5,
                                 unname(tools::md5sum(json))))
    stop("Capability catalog cache differs from packaged JSON; rebuild the cache.", call. = FALSE)
  result
}

#' Discover visualization capabilities without implying implementation
#' @param kind,family,status,priority Optional character filters; vectors select a union.
#' @param search Optional literal case-insensitive search of id, label, public API names, supplied roles, implementation scope and AutoPlots names.
#' @return A list of full capability records with catalog version, suitable for discovery.
#' @export
vi_capabilities <- function(kind = NULL, family = NULL, status = NULL,
                            priority = NULL, search = NULL) {
  catalog <- vi_capability_catalog(); records <- catalog$capabilities
  filters <- list(kind = kind, family = family, status = status, priority = priority)
  for (key in names(filters)) {
    f <- filters[[key]]
    if (is.null(f)) next
    if (!is.character(f) || !length(f) || anyNA(f) || any(!nzchar(f)))
      stop(key, " must be a nonempty character filter or NULL.", call. = FALSE)
    get_value <- switch(key,
      kind = function(x) x$kind, family = function(x) x$family,
      status = function(x) x$implementation$status,
      priority = function(x) x$priority$band)
    allowed <- unique(vapply(catalog$capabilities, get_value, character(1)))
    if (any(!f %in% allowed)) stop("Unknown ", key, " filter: ",
      paste(setdiff(f, allowed), collapse = ", "), call. = FALSE)
    records <- Filter(function(x) get_value(x) %in% f, records)
  }
  if (!is.null(search)) {
    .vi_hl_text(search, "search", FALSE)
    records <- Filter(function(x) {
      source_names <- vapply(x$autoplots_sources, function(a) a[["function"]], character(1))
      grepl(tolower(search), tolower(paste(c(x$id, x$label, source_names, unlist(x$api$candidate_exports), x$implementation$scope, unlist(x$data$roles)), collapse = " ")),
            fixed = TRUE)
    }, records)
  }
  structure(records, class = c("vi_capability_records", "list"),
            catalog_version = catalog$catalog_version)
}

#' Print a bounded readable capability overview
#' @param x Capability records returned by vi_capabilities().
#' @param n Maximum records to print; the complete list is unchanged.
#' @param ... Reserved for generic compatibility.
#' @return x invisibly.
#' @export
print.vi_capability_records <- function(x, n = 20L, ...) {
  if (!is.numeric(n) || length(n) != 1L || is.na(n) || !is.finite(n) || n < 0 || n != floor(n))
    stop("n must be a nonnegative integer.", call. = FALSE)
  cat("VisualizationIntelligence catalog ", attr(x, "catalog_version"), ": ",
      length(x), " matching capabilities\n", sep = "")
  for (r in unclass(x)[seq_len(min(length(x), n))])
    cat(r$id, " | ", r$priority$band, " | ", r$implementation$status,
        " | ", r$label, "\n", sep = "")
  if (length(x) > n) cat("Additional records retained: ", length(x) - n, "\n", sep = "")
  invisible(x)
}