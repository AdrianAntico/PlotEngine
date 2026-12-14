# Keep companion data in its native object until the HTML is requested.
.pe_panel_owner <- function(value) {
  if (!is.list(value) || is.data.frame(value)) return(NULL)
  if (identical(value[["contract"]], "tableengine.table")) return("TableEngine")
  format <- value[["format"]]
  if (identical(format, "TextEngine")) return(format)
  if (identical(format, "DiagramEngine") || identical(format, "DiagramEngineScene3D"))
    return("DiagramEngine")
  NULL
}

.pe_panel_capture <- function(value) {
  engine <- .pe_panel_owner(value)
  if (is.null(engine)) return(value)
  if (engine == "TableEngine" && !identical(value[["constructor"]], "Table"))
    stop("Supply a TableEngine table created by Table().", call.=FALSE)
  structure(list(engine=engine, document=value), class="pe_reader_panel")
}

as.tags.pe_reader_panel <- function(x, ...) {
  engine <- .pe_panel_owner(x$document)
  if (is.null(engine) || !identical(engine, x$engine))
    stop("Display requires a TableEngine table, TextEngine text or DiagramEngine diagram.", call.=FALSE)
  if (!requireNamespace(engine, quietly=TRUE))
    stop("Install ", engine, " to display this panel.", call.=FALSE)
  render <- getExportedValue(engine, "Render")
  value <- x$document
  if (identical(value[["format"]], "DiagramEngineScene3D")) {
    path <- tempfile(fileext=".html")
    on.exit(unlink(path))
    getExportedValue(engine, "Export")(value, path)
    body <- rawToChar(readBin(path, "raw", file.info(path)$size))
    Encoding(body) <- "UTF-8"
  } else if (engine == "TableEngine") {
    body <- render(value)
  } else {
    fragment <- if (engine == "DiagramEngine") render(value, mode="reader") else render(value)
    style <- if (engine == "TextEngine") {
      paper <- if (identical(value$theme$mode,"ink")) "#101827" else "#fff"
      paste0("body{padding:clamp(14px,4vw,32px);box-sizing:border-box;background:",paper,"}")
    } else ""
    body <- paste0('<!doctype html><meta charset="utf-8"><style>html,body{margin:0;height:100%}',
                   style, '</style>', as.character(fragment))
  }
  title <- value[["title"]]
  if (!is.character(title) || length(title)!=1L || !nzchar(title)) title <- engine
  htmltools::tags$iframe(`data-pe-reader`=engine, title=title,
    style="border:0;display:block;width:100%;height:100%",
    sandbox="allow-scripts allow-downloads allow-modals",
    allow="clipboard-write", srcdoc=body)
}
