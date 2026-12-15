# PowerPoint slides/1. R validates arguments, encodes a component, and runs
# python -m plotengine.slides. The writer is Python; the manifest says so.

.pe_slides_stop <- function(code, message) stop(paste0(code, ": ", message), call.=FALSE)

.pe_slides_flag <- function(value, name) {
  if(!is.logical(value) || length(value)!=1L || is.na(value))
    .pe_slides_stop("SLIDES_UNSUPPORTED", paste0(name, " requires a boolean"))
  value
}

PptxFrameParams <- function(left, top, width, height) {
  values <- list(left=left, top=top, width=width, height=height)
  for(name in c("left","top","width","height")) {
    value <- values[[name]]
    if(!is.numeric(value) || length(value)!=1L || is.na(value) || !is.finite(value) || value!=as.integer(value))
      .pe_slides_stop("SLIDES_FRAME", paste0("PptxFrameParams.", name, " requires an integer EMU"))
    value <- as.integer(value)
    if(name %in% c("width","height") && value<=0L)
      .pe_slides_stop("SLIDES_FRAME", paste0("PptxFrameParams.", name, " must be greater than 0"))
    if(name %in% c("left","top") && value<0L)
      .pe_slides_stop("SLIDES_FRAME", paste0("PptxFrameParams.", name, " must be greater than or equal to 0"))
    values[[name]] <- value
  }
  structure(values, class=c("pe_pptx_frame","list"))
}

SlideExportParams <- function(fallback="picture", picture=NULL, title=FALSE, caption=FALSE, alt_text=NULL, values="display", sidecar=TRUE) {
  if(!is.character(fallback) || length(fallback)!=1L || !fallback %in% c("picture","refuse"))
    .pe_slides_stop("SLIDES_UNSUPPORTED", "SlideExportParams.fallback is picture or refuse")
  if(!is.null(picture) && (!is.character(picture) || length(picture)!=1L || !nzchar(picture) || is.na(picture)))
    .pe_slides_stop("SLIDES_PICTURE_REQUIRED", "SlideExportParams.picture requires a PNG path")
  title <- .pe_slides_flag(title, "SlideExportParams.title")
  caption <- .pe_slides_flag(caption, "SlideExportParams.caption")
  sidecar <- .pe_slides_flag(sidecar, "SlideExportParams.sidecar")
  if(!is.null(alt_text) && (!is.character(alt_text) || length(alt_text)!=1L || is.na(alt_text)))
    .pe_slides_stop("SLIDES_TEXT_XML", "SlideExportParams.alt_text requires text")
  if(!is.character(values) || length(values)!=1L || !values %in% c("display","exact"))
    .pe_slides_stop("SLIDES_UNSUPPORTED", "SlideExportParams.values is display or exact")
  structure(list(fallback=fallback, picture=picture, title=title, caption=caption, alt_text=alt_text, values=values, sidecar=sidecar), class=c("pe_slide_export","list"))
}

SlideTargetParams <- function(path, index) {
  if(!is.character(path) || length(path)!=1L || !nzchar(path) || is.na(path))
    .pe_slides_stop("SLIDES_TARGET", "SlideTargetParams.path requires a file path")
  if(!is.numeric(index) || length(index)!=1L || is.na(index) || !is.finite(index) || index<0 || index!=as.integer(index))
    .pe_slides_stop("SLIDES_TARGET", "SlideTargetParams.index requires a nonnegative integer")
  structure(list(path=path, index=as.integer(index)), class=c("pe_slide_target","list"))
}

.pe_slides_python <- function() {
  env <- Sys.getenv("PLOTENGINE_PYTHON", unset="")
  if(nzchar(env)) return(env)
  py <- Sys.which("python3")
  if(nzchar(py)) return(as.character(py))
  py <- Sys.which("python")
  if(nzchar(py)) return(as.character(py))
  .pe_slides_stop("SLIDES_UNAVAILABLE", "install plotengine[slides]; set PLOTENGINE_PYTHON or provide python3")
}

.pe_slides_frame_json <- function(frame) {
  if(is.null(frame)) return(NULL)
  if(!inherits(frame, "pe_pptx_frame"))
    .pe_slides_stop("SLIDES_FRAME", "PptxFrameParams requires PptxFrameParams(...)")
  jsonlite::toJSON(unclass(frame), auto_unbox=TRUE)
}

.pe_slides_options_json <- function(options) {
  if(is.null(options)) options <- SlideExportParams()
  if(!inherits(options, "pe_slide_export"))
    .pe_slides_stop("SLIDES_UNSUPPORTED", "SlideExportParams requires SlideExportParams(...)")
  jsonlite::toJSON(unclass(options), auto_unbox=TRUE, null="null")
}

.pe_slides_hex <- function(column) {
  lapply(column, function(value) if(is.na(value)) NULL else sprintf("%a", as.numeric(value)))
}

.pe_slides_component <- function(chart) {
  if(is.character(chart) && length(chart)==1L && !is.na(chart) && nzchar(chart) && file.exists(chart) && !dir.exists(chart))
    if (tolower(tools::file_ext(chart))=="rds") chart <- Open(chart)
    else return(normalizePath(chart, winslash="/", mustWork=TRUE))
  if(!inherits(chart, c("vi_visualization","vi_chart","vi_board","vi_tabs","vi_sections")))
    .pe_slides_stop("SLIDES_TARGET", "component requires a retained chart or a saved PlotEngine archive")
  table <- NULL
  if(inherits(chart, "vi_visualization") && is.list(chart$prepared) && is.data.frame(chart$prepared$data))
    table <- chart$prepared$data
  if(is.null(table)) {
    if(!inherits(chart, "vi_chart"))
      .pe_slides_stop("SLIDES_UNSUPPORTED", "Export one chart at a time. Use AddToSlide for multiple charts.")
    option <- PlotOption(chart)
    callbacks <- htmlwidgets::JSEvals(option)
    if(any(grepl("\\.(formatter|valueFormatter)$", callbacks)))
      .pe_slides_stop("SLIDES_UNSUPPORTED", "Remove JavaScript formatters or supply a static chart.")
    path <- tempfile(fileext=".json")
    writeLines(.pe_mount_encode(list(contract="plotengine.slides.component", version=1L,
      family="NativeChart", option=option)), path, useBytes=TRUE)
    return(path)
  }
  spec <- chart$specification
  option <- tryCatch(PlotOption(chart), error=function(e) NULL)
  family <- "Lines"
  if(is.list(option) && length(option$series)) {
    series <- option$series
    if(is.list(series) && is.character(series$type)) series <- list(series)
    types <- vapply(series, function(item) if(is.list(item)&&is.character(item$type)) item$type else "", "")
    area <- any(vapply(series, function(item) is.list(item)&&is.list(item$areaStyle), logical(1)))
    if(all(types=="bar")) family <- "Bars"
    else if(all(types=="pie")) family <- "Pie"
    else if(all(types=="radar")) family <- "Radar"
    else if(all(types=="scatter")) family <- "Points"
    else if(area) family <- "Areas"
    else if(all(types=="custom")) family <- "Histogram"
    else if(all(types=="heatmap")) family <- "Heatmap"
  }
  if(is.list(spec) && is.character(spec$family) && length(spec$family)==1L && nzchar(spec$family)) {
    exports <- getNamespaceExports("PlotEngine")
    hit <- exports[tolower(exports)==tolower(spec$family) & !endsWith(exports, "Params")]
    if(length(hit)==1L) family <- hit
  }
  roles <- list()
  if(is.list(spec)) {
    if(is.character(spec$x) && length(spec$x)==1L) roles$x <- spec$x
    if(!is.null(spec$y)) roles$y <- if(length(spec$y)==1L) spec$y[[1L]] else as.list(spec$y)
    if(is.character(spec$label) && length(spec$label)==1L) roles$label <- spec$label
    if(is.character(spec$value) && length(spec$value)==1L) roles$value <- spec$value
    if(!length(roles) && is.list(spec$mapping)) {
      for(name in names(spec$mapping)) {
        value <- spec$mapping[[name]]
        if(is.character(value) && length(value)==1L && nzchar(value) && !is.na(value)) roles[[name]] <- value
      }
    }
  }
  columns <- list()
  for(name in names(table)) {
    column <- table[[name]]
    if(is.numeric(column)) columns[[name]] <- list(type="float", values=.pe_slides_hex(column))
    else columns[[name]] <- list(type="string", values=lapply(as.character(column), function(value) if(is.na(value)) NULL else value))
  }
  flags <- list()
  if(exists("series") && is.list(series)) {
    steps <- unlist(lapply(series, function(item) if(is.list(item)) item$step else NULL))
    steps <- steps[!vapply(steps, is.null, logical(1))]
    if(length(steps) && !identical(steps[[1]], FALSE)) flags$step <- steps[[1]]
    if(any(vapply(series, function(item) is.list(item) && !is.null(item$stack) && !identical(item$stack, FALSE), logical(1)))) flags$stacked <- TRUE
    marks <- c("markLine","markArea","markPoint")
    present <- marks[vapply(marks, function(mark) any(vapply(series, function(item) is.list(item) && !is.null(item[[mark]]), logical(1))), logical(1))]
    if(length(present)) flags$marks <- as.list(present)
    axes <- unlist(lapply(series, function(item) if(is.list(item)) item$yAxisIndex else NULL))
    if(any(axes > 0, na.rm=TRUE)) flags$secondary_axis <- TRUE
    rose <- unlist(lapply(series, function(item) if(is.list(item)) item$roseType else NULL))
    if(length(rose)) flags$rose <- rose[[1]]
  }
  payload <- list(contract="plotengine.slides.component", version=1L, family=family, roles=roles, columns=columns, option_flags=flags)
  if(is.list(spec) && is.character(spec$id) && length(spec$id)==1L) payload$id <- spec$id
  path <- tempfile(fileext=".json")
  jsonlite::write_json(payload, path, auto_unbox=TRUE, null="null", digits=NA)
  path
}

.pe_slides_run <- function(command, component, target, index=NULL, frame=NULL, options=NULL, overwrite=FALSE) {
  python <- .pe_slides_python()
  old_warnings <- Sys.getenv("PYTHONWARNINGS", unset="")
  Sys.setenv(PYTHONWARNINGS="ignore")
  on.exit(Sys.setenv(PYTHONWARNINGS=old_warnings), add=TRUE)
  args <- c("-m", "plotengine.slides", command, "--component", component, "--target", target)
  if(!is.null(index)) args <- c(args, "--index", as.character(index))
  frame_json <- .pe_slides_frame_json(frame)
  if(!is.null(frame_json)) {
    frame_file <- tempfile(fileext=".json")
    writeLines(frame_json, frame_file, useBytes=TRUE)
    args <- c(args, "--frame", paste0("@", frame_file))
  }
  options_file <- tempfile(fileext=".json")
  writeLines(.pe_slides_options_json(options), options_file, useBytes=TRUE)
  args <- c(args, "--options", paste0("@", options_file))
  if(isTRUE(overwrite)) args <- c(args, "--overwrite")
  err <- tempfile()
  out <- suppressWarnings(system2(python, shQuote(args), stdout=TRUE, stderr=err))
  status <- attr(out, "status")
  if(is.null(status)) status <- 0L
  if(status!=0L) {
    message_text <- paste(c(out, readLines(err, warn=FALSE)), collapse="\n")
    if(!nzchar(message_text)) message_text <- "SLIDES_UNAVAILABLE: python -m plotengine.slides failed"
    stop(message_text, call.=FALSE)
  }
  jsonlite::fromJSON(paste(out, collapse="\n"), simplifyVector=FALSE)
}

SlideCapabilities <- function(family=NULL, kind=NULL) {
  if(!is.null(family) && (!is.character(family) || length(family)!=1L || is.na(family) || !nzchar(family)))
    .pe_slides_stop("SLIDES_UNSUPPORTED", "SlideCapabilities family requires a family name")
  if(!is.null(kind) && (!is.character(kind) || length(kind)!=1L || is.na(kind) || !nzchar(kind)))
    .pe_slides_stop("SLIDES_UNSUPPORTED", "SlideCapabilities kind requires a kind name")
  python <- .pe_slides_python()
  old_warnings <- Sys.getenv("PYTHONWARNINGS", unset="")
  Sys.setenv(PYTHONWARNINGS="ignore")
  on.exit(Sys.setenv(PYTHONWARNINGS=old_warnings), add=TRUE)
  args <- c("-m", "plotengine.slides", "capabilities")
  if(!is.null(family)) args <- c(args, "--family", family)
  if(!is.null(kind)) args <- c(args, "--kind", kind)
  err <- tempfile()
  out <- suppressWarnings(system2(python, shQuote(args), stdout=TRUE, stderr=err))
  status <- attr(out, "status")
  if(is.null(status)) status <- 0L
  if(status!=0L) {
    message_text <- paste(c(out, readLines(err, warn=FALSE)), collapse="\n")
    if(!nzchar(message_text)) message_text <- "SLIDES_UNAVAILABLE: python -m plotengine.slides capabilities failed"
    stop(message_text, call.=FALSE)
  }
  jsonlite::fromJSON(paste(out, collapse="\n"), simplifyVector=FALSE)
}

AddToSlide <- function(component, slide, PptxFrameParams, SlideExportParams=NULL) {
  if(!inherits(slide, "pe_slide_target"))
    .pe_slides_stop("SLIDES_TARGET", "R AddToSlide requires SlideTargetParams(path, index)")
  if(missing(PptxFrameParams) || is.null(PptxFrameParams))
    .pe_slides_stop("SLIDES_FRAME", "PptxFrameParams is required")
  file <- .pe_slides_component(component)
  .pe_slides_run("add", file, slide$path, index=slide$index, frame=PptxFrameParams, options=SlideExportParams, overwrite=TRUE)
}

.pe_slides_export <- function(chart, path, overwrite=FALSE, PptxFrameParams=NULL, SlideExportParams=NULL) {
  if(!is.character(path) || length(path)!=1L || !nzchar(path) || is.na(path))
    .pe_slides_stop("SLIDES_TARGET", "Export path requires a file path")
  file <- .pe_slides_component(chart)
  .pe_slides_run("export", file, path, frame=PptxFrameParams, options=SlideExportParams, overwrite=isTRUE(overwrite))
}
