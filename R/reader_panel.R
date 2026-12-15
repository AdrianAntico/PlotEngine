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
    if (!is.null(x$link_by) && !identical(x$link_selection,"multiple") && nchar(body,type="bytes") > 3000000L) {
      start <- 'id="te-grid-payload">'
      end <- '</script>\n<script>TableEngineGrid.mount("te-grid");</script>'
      i <- regexpr(start,body,fixed=TRUE)[1L]
      j <- regexpr(end,body,fixed=TRUE)[1L]
      if (i>0L && j-i>1000000L) {
        data <- substr(body,i+nchar(start),j-1L)
        compressed <- memCompress(charToRaw(enc2utf8(data)),"gzip")
        # R's gzip method emits a zlib stream on supported hosts.
        encoding <- if (identical(compressed[1:2],as.raw(c(31,139)))) "gzip" else "deflate"
        body <- paste0(substr(body,1L,i-1L),'id="te-grid-payload" data-pe-packed="',encoding,'">',
                       jsonlite::base64_enc(compressed),'</script>',substring(body,j+nchar(end)))
      }
    }
  } else {
    fragment <- if (engine == "DiagramEngine") render(value, mode="reader") else render(value)
    style <- if (engine == "TextEngine") {
      paper <- if (identical(value$theme$mode,"ink")) "#101827" else "#fff"
      paste0("body{padding:clamp(14px,4vw,32px);box-sizing:border-box;background:",paper,"}")
    } else ""
    body <- paste0('<!doctype html><meta charset="utf-8"><style>html,body{margin:0;height:100%}',
                   style, '</style>', as.character(fragment))
  }
  if (!is.null(x$link_by)) {
    path <- system.file("htmlwidgets/lib/vi-live/reader-link.js",package="PlotEngine",mustWork=TRUE)
    body <- paste0(body, "<script>", paste(readLines(path, encoding="UTF-8"),collapse="\n"), "</script>")
  }
  title <- value[["title"]]
  if (!is.character(title) || length(title)!=1L || !nzchar(title)) title <- engine
  htmltools::tags$iframe(`data-pe-reader`=engine, `data-pe-link`=x$link_by[1L],
    `data-pe-fields`=if (length(x$link_by)>1L) as.character(jsonlite::toJSON(unname(x$link_by))), `data-pe-aggregate`=x$link_aggregate,
    `data-pe-marks`=if (length(x$link_marks)) as.character(jsonlite::toJSON(x$link_marks,auto_unbox=TRUE,null="null")),
    `data-pe-points`=if (length(x$link_points)) as.character(jsonlite::toJSON(x$link_points,auto_unbox=TRUE)),
    `data-pe-multiple`=if (identical(x$link_selection,"multiple")) "true", title=title,
    style="border:0;display:block;width:100%;height:100%",
    sandbox="allow-scripts allow-downloads allow-modals",
    allow="clipboard-write", srcdoc=body)
}

.pe_mark_binding <- function(option, fields, columns, supplied) {
  s <- option$series[[1L]]
  if (length(option$series)==4L && identical(option$series[[4L]]$id,"supplied-compositions")) {
    option$series <- option$series[4L]
    s <- option$series[[1L]]
  }
  if (!is.null(supplied) && length(option$series)==1L && is.null(s[["data"]])) {
    dataset <- option$dataset
    if (length(dataset)==1L && is.null(dataset$source)) dataset <- dataset[[1L]]
    if (length(dataset$source)) s$data <- vector("list",length(dataset$source[[1L]]))
  }
  # Each forest estimate owns its shaft and two end caps.
  if (identical(s$id,"supplied-effect-intervals") && length(option$series)==2L &&
      identical(option$series[[2L]]$id,"supplied-effect-estimates")) {
    option$series <- option$series[2L]
    s <- option$series[[1L]]
  }
  if (length(option$series)!=1L || !length(s[["data"]])) {
    if (!is.null(supplied)) stop("Display.link_marks requires one series with explicit data items",call.=FALSE)
    return(NULL)
  }
  if (s$type %in% c("surface","line3D","lines3D","themeRiver"))
    stop("Display.link_by requires discrete marks. Use Points3D for sampled coordinates.",call.=FALSE)
  walk <- function(items) {
    out <- list()
    for (item in items) {
      out <- c(out,list(item))
      if (is.list(item) && length(item$children)) out <- c(out,walk(item$children))
    }
    out
  }
  items <- s[["data"]]
  if (is.matrix(items)) items <- lapply(seq_len(nrow(items)),function(i) items[i,])
  rows <- if (is.null(supplied) || s$type %in% c("tree","treemap","sunburst")) walk(items) else items
  if (!is.null(supplied)) {
    if (!is.list(supplied) || length(supplied)!=1L || !length(names(supplied)))
      stop("Display.link_marks: supply list(column=labels) for this plot",call.=FALSE)
    vectors <- supplied
    candidates <- names(supplied)
  } else {
    vectors <- lapply(c("id","name"), function(attr) vapply(rows,function(row) {
      value <- if (is.list(row)) row[[attr]]
      if (is.character(value) && length(value)==1L) value else NA_character_
    },character(1)))
    if (identical(s$coordinateSystem,"calendar"))
      vectors <- c(vectors,list(vapply(rows,function(row) as.character(row[[1L]]),character(1))))
    if (s$type %in% c("bar","line","boxplot","candlestick")) for (axis in c("xAxis","yAxis")) {
      spec <- option[[axis]]
      if (length(spec) && is.null(spec$type) && is.list(spec[[1L]])) spec <- spec[[1L]]
      if (identical(spec$type,"category")) vectors <- c(vectors,list(unlist(spec$data,use.names=FALSE)))
    }
    candidates <- fields
  }
  matches <- list()
  for (field in intersect(candidates,fields)) for (labels in vectors) {
    if (is.character(labels) && length(labels)==length(rows) && !anyNA(labels) &&
        all(labels %in% unlist(columns[[field]],use.names=FALSE)))
      matches <- unique(c(matches,list(list(field=field,labels=as.list(unname(labels)),kind=s$type))))
  }
  if (length(matches)!=1L)
    stop("Display.link_marks: supply one matching text key per ",s$type," mark, e.g. list(Store=stores) in the plot's slot",call.=FALSE)
  matches[[1L]]
}

.pe_link_panels <- function(charts, key, aggregate, selection, marks) {
  if (!identical(selection,"multiple") && !identical(selection,"single"))
    stop("Display.link_selection: choose single or multiple",call.=FALSE)
  readers <- vapply(charts, inherits, logical(1), "pe_reader_panel")
  tables <- which(readers & vapply(charts, function(x)
    inherits(x, "pe_reader_panel") && identical(x$engine, "TableEngine"), logical(1)))
  if (!is.character(key) || !length(key) || anyNA(key) || anyDuplicated(key) || any(!nzchar(trimws(key))) || length(tables)!=1L)
    stop("Display.link_by requires distinct text column names and one TableEngine table",call.=FALSE)
  if (!is.null(aggregate) && (!is.character(aggregate) || length(aggregate)!=1L ||
      !aggregate %in% c("sum","count","mean","min","max")))
    stop("Display.link_aggregate: choose sum, count, mean, min or max",call.=FALSE)
  table <- charts[[tables]]$document
  fields <- unname(key)
  if (!is.null(marks) && (!is.list(marks) || length(marks)!=sum(!readers)))
    stop("Display.link_marks: give one entry per plot, omitting companion panels",call.=FALSE)
  bindings <- vector("list",sum(!readers))
  slot <- 0L
  used <- character()
  charts[[tables]]$link_points <- list()
  for (key in fields) {
    keys <- unlist(table$columns[[key]], use.names=FALSE)
    if (!is.character(keys) || !length(keys) || length(keys)!=length(table$columns[[key]]) ||
        anyNA(keys) || any(!nzchar(trimws(keys))) || anyDuplicated(tolower(unique(keys))) || length(table$suppressed))
      stop("Display.link_by: supply nonempty text keys with consistent casing in ", key, " and an unsuppressed table",call.=FALSE)
  }
  for (i in seq_along(charts)) {
    if (readers[i]) {
      if (identical(charts[[i]]$document$format,"DiagramEngineScene3D"))
        stop("Display.link_by requires a 2D diagram",call.=FALSE)
      charts[[i]]$link_by <- fields
      if (i == tables) {
        charts[[i]]$link_aggregate <- aggregate
        charts[[i]]$link_selection <- selection
      }
    } else {
      option <- PlotOption(.vi_board_materialize(charts[[i]]))
      slot <- slot+1L
      binding <- .pe_mark_binding(option,fields,table$columns,marks[[slot]])
      if (!is.null(binding)) {
        bindings[[slot]] <- binding
        used <- union(used,binding$field)
        next
      }
      dataset <- option$dataset
      if (length(dataset)==1L && is.null(dataset$source)) dataset <- dataset[[1L]]
      mark <- option$series[[1L]]
      if (length(option$series)==1L && identical(mark$type,"scatter") &&
          is.null(mark[["data"]]) && !is.null(mark$viKeyDimension)) {
        ids <- unlist(dataset$source[[mark$viKeyDimension]],use.names=FALSE)
        matches <- list()
        for (field in fields) {
          labels <- unique(unlist(table$columns[[field]],use.names=FALSE))
          encoded <- .vi_entity_keys(data.table::data.table(label=labels),"label","node")
          if (setequal(encoded,ids)) matches[[field]] <- stats::setNames(as.list(labels),encoded)
        }
        if (length(matches)!=1L)
          stop("Display.link_by: use Points(keys=...) matching exactly one linked text column",call.=FALSE)
        charts[[tables]]$link_points[[names(matches)]] <- matches[[1L]]
        used <- union(used,names(matches))
        next
      }
      if (length(fields)>1L) {
        enc <- option$series[[1L]]$encode
        key <- intersect(fields,c(enc$x,enc$y))
        if (length(key)!=1L)
          stop("Display.link_by: put exactly one linked field on each chart's axes",call.=FALSE)
        used <- union(used,key)
      }
      keys <- unlist(table$columns[[key]], use.names=FALSE)
      values <- unlist(dataset$source[[key]], use.names=FALSE)
      if (!is.character(values) || length(values)!=length(unique(keys)) || !setequal(values,keys) || !length(option$series) ||
          any(vapply(option$series,function(s) !is.null(s[["data"]]),logical(1))))
        stop("Display.link_by: build each chart from a single dataset with the same ",key," keys",call.=FALSE)
      if (!is.null(aggregate)) for (series in option$series) {
        enc <- series$encode
        metric <- if (identical(enc$x,key)) enc$y else if (identical(enc$y,key)) enc$x
        if (!is.character(metric) || length(metric)!=1L || !metric %in% names(dataset$source) ||
            (aggregate!="count" && !isTRUE(table$types[[metric]] %in% c("integer","number"))))
          stop("Display.link_aggregate: use ",key," on one axis and a numeric table column on the other (count needs only the key)",call.=FALSE)
      }
    }
  }
  if (any(lengths(bindings)>0L)) charts[[tables]]$link_marks <- bindings
  if (length(fields)>1L && !setequal(used,fields))
    stop("Display.link_by: include a chart for each linked field",call.=FALSE)
  charts
}
