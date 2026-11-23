# Word and PDF. R validates arguments, saves the chart, and runs
# python -m plotengine.documents. The writer is Python; the manifest says so.
# Chart XML is the PowerPoint writer's chart part. There is no second builder.

.pe_publish_flag <- function(value, name, code="DOCUMENT_UNSUPPORTED") {
  if(!is.logical(value) || length(value)!=1L || is.na(value))
    .pe_slides_stop(code, paste0(name, " requires a boolean"))
  value
}

DocumentParams <- function(path, index, width, height) {
  if(!is.character(path) || length(path)!=1L || !nzchar(path) || is.na(path))
    .pe_slides_stop("DOCUMENT_TARGET", "DocumentParams.path requires a file path")
  if(!is.numeric(index) || length(index)!=1L || is.na(index) || !is.finite(index) || index<0 || index!=as.integer(index))
    .pe_slides_stop("DOCUMENT_TARGET", "DocumentParams.index requires a nonnegative integer")
  for(name in c("width","height")) {
    value <- if(name=="width") width else height
    if(!is.numeric(value) || length(value)!=1L || is.na(value) || !is.finite(value) || value!=as.integer(value) || value<=0)
      .pe_slides_stop("DOCUMENT_FRAME", paste0("DocumentParams.", name, " requires a positive integer EMU"))
  }
  structure(list(path=path, index=as.integer(index), width=as.integer(width), height=as.integer(height)), class=c("pe_document","list"))
}

DocumentExportParams <- function(fallback="vector", title=FALSE, caption=FALSE, alt_text=NULL, values="display", sidecar=TRUE) {
  if(!is.character(fallback) || length(fallback)!=1L || !fallback %in% c("vector","refuse"))
    .pe_slides_stop("DOCUMENT_UNSUPPORTED", "DocumentExportParams.fallback is vector or refuse")
  title <- .pe_publish_flag(title, "DocumentExportParams.title")
  caption <- .pe_publish_flag(caption, "DocumentExportParams.caption")
  sidecar <- .pe_publish_flag(sidecar, "DocumentExportParams.sidecar")
  if(!is.null(alt_text) && (!is.character(alt_text) || length(alt_text)!=1L || is.na(alt_text)))
    .pe_slides_stop("DOCUMENT_TEXT_XML", "DocumentExportParams.alt_text requires text")
  if(!is.character(values) || length(values)!=1L || !values %in% c("display","exact"))
    .pe_slides_stop("DOCUMENT_UNSUPPORTED", "DocumentExportParams.values is display or exact")
  structure(list(fallback=fallback, title=title, caption=caption, alt_text=alt_text, values=values, sidecar=sidecar), class=c("pe_document_export","list"))
}

PDFParams <- function(path, width, height, title=FALSE) {
  if(!is.character(path) || length(path)!=1L || !nzchar(path) || is.na(path))
    .pe_slides_stop("PDF_TARGET", "PDFParams.path requires a file path")
  for(name in c("width","height")) {
    value <- if(name=="width") width else height
    if(!is.numeric(value) || length(value)!=1L || is.na(value) || !is.finite(value) || value!=as.integer(value) || value<=0)
      .pe_slides_stop("PDF_FRAME", paste0("PDFParams.", name, " requires a positive integer point size"))
  }
  title <- .pe_publish_flag(title, "PDFParams.title", code="PDF_UNSUPPORTED")
  structure(list(path=path, width=as.integer(width), height=as.integer(height), title=title), class=c("pe_pdf","list"))
}

.pe_publish_run <- function(command, component, target, index=NULL, width, height, options=NULL, title=FALSE) {
  python <- .pe_slides_python()
  old_warnings <- Sys.getenv("PYTHONWARNINGS", unset="")
  Sys.setenv(PYTHONWARNINGS="ignore")
  on.exit(Sys.setenv(PYTHONWARNINGS=old_warnings), add=TRUE)
  args <- c("-m", "plotengine.documents", command, "--component", component, "--target", target,
            "--width", as.character(width), "--height", as.character(height))
  if(!is.null(index)) args <- c(args, "--index", as.character(index))
  if(isTRUE(title)) args <- c(args, "--title")
  if(!is.null(options)) {
    if(!inherits(options, "pe_document_export"))
      .pe_slides_stop("DOCUMENT_UNSUPPORTED", "DocumentExportParams requires DocumentExportParams(...)")
    options_file <- tempfile(fileext=".json")
    writeLines(jsonlite::toJSON(unclass(options), auto_unbox=TRUE, null="null"), options_file, useBytes=TRUE)
    args <- c(args, "--options", paste0("@", options_file))
  }
  err <- tempfile()
  out <- suppressWarnings(system2(python, args, stdout=TRUE, stderr=err))
  status <- attr(out, "status")
  if(is.null(status)) status <- 0L
  if(status!=0L) {
    message_text <- paste(c(out, readLines(err, warn=FALSE)), collapse="\n")
    if(!nzchar(message_text)) message_text <- "DOCUMENT_UNAVAILABLE: python -m plotengine.documents failed"
    stop(message_text, call.=FALSE)
  }
  jsonlite::fromJSON(paste(out, collapse="\n"), simplifyVector=FALSE)
}

DocumentCapabilities <- function(family=NULL, kind=NULL) {
  if(!is.null(family) && (!is.character(family) || length(family)!=1L || is.na(family) || !nzchar(family)))
    .pe_slides_stop("DOCUMENT_UNSUPPORTED", "DocumentCapabilities family requires a family name")
  if(!is.null(kind) && (!is.character(kind) || length(kind)!=1L || is.na(kind) || !nzchar(kind)))
    .pe_slides_stop("DOCUMENT_UNSUPPORTED", "DocumentCapabilities kind requires a kind name")
  python <- .pe_slides_python()
  old_warnings <- Sys.getenv("PYTHONWARNINGS", unset="")
  Sys.setenv(PYTHONWARNINGS="ignore")
  on.exit(Sys.setenv(PYTHONWARNINGS=old_warnings), add=TRUE)
  args <- c("-m", "plotengine.documents", "capabilities")
  if(!is.null(family)) args <- c(args, "--family", family)
  if(!is.null(kind)) args <- c(args, "--kind", kind)
  err <- tempfile()
  out <- suppressWarnings(system2(python, args, stdout=TRUE, stderr=err))
  status <- attr(out, "status")
  if(is.null(status)) status <- 0L
  if(status!=0L) {
    message_text <- paste(c(out, readLines(err, warn=FALSE)), collapse="\n")
    if(!nzchar(message_text)) message_text <- "DOCUMENT_UNAVAILABLE: python -m plotengine.documents capabilities failed"
    stop(message_text, call.=FALSE)
  }
  jsonlite::fromJSON(paste(out, collapse="\n"), simplifyVector=FALSE)
}

AddToDocument <- function(component, DocumentParams, DocumentExportParams=NULL) {
  if(missing(DocumentParams) || !inherits(DocumentParams, "pe_document"))
    .pe_slides_stop("DOCUMENT_TARGET", "DocumentParams requires DocumentParams(...)")
  file <- .pe_slides_component(component)
  .pe_publish_run("add", file, DocumentParams$path, index=DocumentParams$index, width=DocumentParams$width, height=DocumentParams$height, options=DocumentExportParams)
}

SavePDF <- function(component, PDFParams) {
  if(missing(PDFParams) || !inherits(PDFParams, "pe_pdf"))
    .pe_slides_stop("PDF_FRAME", "PDFParams requires PDFParams(...)")
  file <- .pe_slides_component(component)
  .pe_publish_run("pdf", file, PDFParams$path, width=PDFParams$width, height=PDFParams$height, title=PDFParams$title)
}
