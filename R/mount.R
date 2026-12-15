# Host-page embedding. Export remains a standalone htmlwidget document.
# Assets copies the same runtime the Python host loads. Mount returns the
# record VIR.mount consumes, without copying the supplied data.table.

.pe_html_escape <- function(text) {
  text <- enc2utf8(as.character(text)[[1L]])
  text <- gsub("&", "&amp;", text, fixed=TRUE)
  text <- gsub("<", "&lt;", text, fixed=TRUE)
  text <- gsub(">", "&gt;", text, fixed=TRUE)
  gsub("\"", "&quot;", text, fixed=TRUE)
}

.pe_css_box <- function(value, fallback) {
  if (is.null(value) || identical(value, "auto") || identical(value, "")) return(fallback)
  if (is.numeric(value) && length(value) == 1L && is.finite(value) && value > 0) {
    return(paste0(format(value, scientific=FALSE, trim=TRUE), "px"))
  }
  if (is.character(value) && length(value) == 1L && !is.na(value) && nzchar(value)) return(value)
  fallback
}

.pe_mount_label <- function(option) {
  text <- tryCatch(option$title$text, error=function(e) NULL)
  if (is.character(text) && length(text) == 1L && !is.na(text) && nzchar(text)) return(text)
  "Interactive analytical visualization"
}

.pe_mount_hook <- function(widget, code) {
  hooks <- widget$jsHooks$render
  if (!length(hooks)) return(NULL)
  for (hook in hooks) if (identical(hook$code, code)) return(hook$data)
  NULL
}

.pe_mount_value <- function(widget) {
  value <- list(option=widget$x$option, controls=widget$x$controls)
  if (!is.null(widget$x$size)) value$size <- widget$x$size
  value$metadata <- .pe_mount_hook(widget, "function(el,x,data){PlotEngine.attach(el,x.controls,data);}")
  wire <- .pe_mount_hook(widget, "function(el,x,data){PlotEngine.registerFrames(el,data.wire,x);}")
  if (!is.null(wire$wire)) value$frame_wire <- wire$wire
  .pe_mount_evals(value)
}

# Bound both caches to the most recent layout. Only plain atomic columns
# can change without changing the JavaScript callback paths.
.pe_mount_cache <- new.env(parent=emptyenv())

.pe_mount_shape <- function(value) {
  if (!is.list(value$option)) return(NULL)
  dataset <- value$option[["dataset"]]
  if (!is.list(dataset) || !is.list(dataset[["source"]])) return(NULL)
  source <- dataset[["source"]]
  fields <- names(source)
  if (!length(fields) || any(lengths(source)>100000L) || anyNA(fields) || any(!nzchar(fields)) ||
      !identical(names(attributes(source)), "names") ||
      !all(vapply(source, function(x) typeof(x) %in% c("integer","double","logical","character") && is.null(attributes(x)), TRUE))) return(NULL)
  value$option$dataset$source <- fields
  value
}

.pe_mount_evals <- function(value) {
  shape <- .pe_mount_shape(value)
  if (!is.null(shape)) {
    key <- serialize(shape, NULL, version=3)
    if (identical(key, .pe_mount_cache$eval_key)) {
      value$evals <- .pe_mount_cache$paths
      return(value)
    }
  }
  paths <- htmlwidgets::JSEvals(value)
  value$evals <- if (length(paths)) lapply(paths, function(path) strsplit(path, ".", fixed=TRUE)[[1L]]) else list()
  if (!is.null(shape) && length(key) <= 262144L) {
    .pe_mount_cache$paths <- value$evals
    .pe_mount_cache$eval_key <- key
  }
  value
}

.pe_mount_widget <- function(chart) {
  if (inherits(chart, "htmlwidget")) {
    if (!inherits(chart, "plotengine")) stop("VI_MOUNT: requires a PlotEngine chart", call.=FALSE)
    return(chart)
  }
  if (inherits(chart, c("vi_visualization", "vi_chart"))) return(vi_widget(chart))
  stop("VI_MOUNT: requires a retained chart, widget or composition", call.=FALSE)
}

.pe_mount_state <- function() {
  state <- new.env(parent=emptyenv())
  state$charts <- list()
  state$css <- character()
  state
}

.pe_mount_leaf <- function(node, state, framed) {
  if (inherits(node,"vi_visualization") && !inherits(node,"htmlwidget") &&
      is.null(node$frames) && is.null(node$evolution)) {
    # RI consumes the mount record directly. Retained charts have no
    # caller-supplied widget hooks; their metadata belongs to prepared data.
    value <- .pe_mount_evals(.vi_widget_option(node,vi_plot_option(node),mount_only=TRUE))
    width <- node$display$width
    height <- node$display$height
  } else {
    widget <- .pe_mount_widget(node)
    value <- .pe_mount_value(widget)
    width <- widget$width
    height <- widget$height
  }
  id <- paste0("vi-mount-", length(state$charts))
  state$charts[[length(state$charts)+1L]] <- list(id=id,value=value)
  div <- paste0('<div class="plotengine" id="', id, '" style="width:100%;height:100%;min-width:0" role="img" aria-label="', .pe_html_escape(.pe_mount_label(value$option)), '"></div>')
  if (!framed) return(div)
  width <- .pe_css_box(width, "100%")
  height <- .pe_css_box(height, "460px")
  paste0('<div class="vi-resize-host" data-vi-resize="frame" style="position:relative;box-sizing:border-box;width:', .pe_html_escape(width), ';height:', .pe_html_escape(height), ';min-width:160px;min-height:120px;border:1px solid #2458a659;border-radius:12px">', div, '</div>')
}

.pe_mount_board <- function(board, state) {
  if (!inherits(board, "vi_board") || !length(board$panels)) stop("VI_MOUNT: board requires panels", call.=FALSE)
  key <- paste0("vi-mount-layout-", length(state$charts), "-", length(state$css))
  opt <- board$layout_options
  panels <- board$panels
  cells <- vapply(seq_along(panels), function(i) {
    panel <- panels[[i]]
    body <- .pe_mount_node(panel$widget, state, framed=FALSE)
    panel_id <- if (!is.null(opt)) opt$ids[[i]] else paste0("view_", i)
    ratio <- if (!is.null(opt)) opt$aspects[[panel_id]] else NULL
    if (!is.null(ratio)) body <- paste0('<div class="vi-layout-viewport" style="aspect-ratio:', format(ratio, scientific=FALSE, trim=TRUE), ';">', body, '</div>')
    label <- if (!is.null(board$partition_labels)) board$partition_labels[[i]] else NULL
    if (!is.null(label)) {
      heading <- paste0(key, "-", panel_id, "-group")
      height_px <- suppressWarnings(as.numeric(sub("px$", "", panel$height)))
      minimum <- if (is.null(ratio)) { if (is.finite(height_px)) height_px else 460 } else 0
      body <- paste0('<h3 class="vi-partition-header" id="', heading, '" dir="auto">', .pe_html_escape(label), '</h3><div class="vi-layout-viewport vi-partition-body" style="min-height:', format(minimum, scientific=FALSE, trim=TRUE), 'px;">', body, '</div>')
      attrs <- paste0(' class="vi-partition" aria-labelledby="', heading, '"')
    } else attrs <- paste0(' aria-label="', .pe_html_escape(panel_id), '"')
    paste0('<section data-vi-panel="', .pe_html_escape(panel_id), '"', attrs, '>', body, '</section>')
  }, "")
  if (!is.null(opt)) {
    heights <- vapply(panels, function(panel) {
      height_px <- suppressWarnings(as.numeric(sub("px$", "", panel$height)))
      if (!is.finite(height_px)) 460 else height_px
    }, 1)
    container <- gsub("-", "", key, fixed=TRUE)
    state$css <- c(state$css, .vi_layout_rules(paste0("#", key), container, opt, board$columns, heights))
    return(paste0('<div class="vi-layout-frame" style="container-type:inline-size;container-name:', container, ';"><div id="', key, '" class="vi-board vi-layout">', paste(cells, collapse=""), '</div></div>'))
  }
  columns <- if (is.null(board$columns)) length(panels) else board$columns
  gap <- if (is.null(board$gap)) "18px" else board$gap
  paste0('<div class="vi-layout-frame"><div id="', key, '" class="vi-board vi-layout" style="display:grid;grid-template-columns:repeat(', columns, ',minmax(0,1fr));gap:', .pe_html_escape(gap), ';">', paste(cells, collapse=""), '</div></div>')
}

.pe_mount_tabs <- function(tabs, state) {
  if (!inherits(tabs, "vi_tabs") || !length(tabs$widgets)) stop("VI_MOUNT: tabs require charts", call.=FALSE)
  group <- paste0("vi-mount-tabs-", length(state$charts))
  if(!is.null(state$readers)) group <- paste0(group, "-reader-", state$readers)
  buttons <- vapply(seq_along(tabs$titles), function(i) {
    selected <- identical(i, tabs$selected)
    paste0('<button type="button" role="tab" id="', group, '-tab-', i, '" aria-controls="', group, '-panel-', i, '" aria-selected="', if (selected) "true" else "false", '" tabindex="', if (selected) "0" else "-1", '">', .pe_html_escape(tabs$titles[[i]]), '</button>')
  }, "")
  panels <- vapply(seq_along(tabs$widgets), function(i) {
    body <- .pe_mount_node(tabs$widgets[[i]], state, framed=FALSE)
    hint <- if (is.null(tabs$height) || identical(tabs$height, "auto")) "460px" else tabs$height
    hidden <- if (identical(i, tabs$selected)) "" else " hidden"
    paste0('<section role="tabpanel" id="', group, '-panel-', i, '" aria-labelledby="', group, '-tab-', i, '" style="position:relative;height:', .pe_html_escape(hint), ';"', hidden, '>', body, '</section>')
  }, "")
  label <- if (is.null(tabs$label) || !nzchar(tabs$label)) "Visualization views" else tabs$label
  paste0('<div data-vi-tabs id="', group, '"><div role="tablist" aria-label="', .pe_html_escape(label), '">', paste(buttons, collapse=""), '</div>', paste(panels, collapse=""), '</div>')
}

.pe_mount_sections <- function(sections, state) {
  if (!inherits(sections, "vi_sections") || !length(sections$boards)) stop("VI_MOUNT: sections require boards", call.=FALSE)
  parts <- vapply(seq_along(sections$boards), function(i) {
    body <- .pe_mount_board(sections$boards[[i]], state)
    title <- .pe_html_escape(sections$titles[[i]])
    if (isTRUE(sections$collapsible)) {
      paste0("<details", if (isTRUE(sections$open[[i]])) " open" else "", "><summary>", title, "</summary>", body, "</details>")
    } else paste0("<section><h2>", title, "</h2>", body, "</section>")
  }, "")
  content <- paste(parts, collapse="")
  if (grepl("data-pe-link=",content,fixed=TRUE)) paste0("<div data-pe-sections>",content,"</div>") else content
}

.pe_mount_layout <- function(layout, state) {
  if (!inherits(layout, "vi_chart_layout")) stop("VI_MOUNT: layout required", call.=FALSE)
  height <- paste0(format(layout$height, scientific=FALSE, trim=TRUE), "px")
  board <- vi_board(lapply(layout$plots, function(plot) vi_panel(plot, height=height)), columns=layout$ncol)
  .pe_mount_board(board, state)
}

.pe_mount_node <- function(node, state, framed=TRUE) {
  if (inherits(node, "vi_panel")) node <- if (!is.null(node$widget)) node$widget else node$chart
  if (inherits(node, "pe_reader_panel")) {
    state$readers <- if(is.null(state$readers)) 1L else state$readers+1L
    return(as.character(htmltools::as.tags(node)))
  }
  if (inherits(node, "vi_board")) return(.pe_mount_board(node, state))
  if (inherits(node, "vi_tabs")) return(.pe_mount_tabs(node, state))
  if (inherits(node, "vi_sections")) return(.pe_mount_sections(node, state))
  if (inherits(node, "vi_chart_layout")) return(.pe_mount_layout(node, state))
  .pe_mount_leaf(node, state, framed)
}

.pe_mount_style <- function() {
  paste0(
    ".vi-layout-frame{container-type:inline-size;width:100%;box-sizing:border-box}",
    ".vi-layout,.vi-board{min-width:0}",
    ".vi-layout>section,.vi-board>section{position:relative;min-width:0}",
    ".vi-layout-viewport{position:relative;width:100%;min-width:0}",
    ".vi-layout-viewport>.plotengine,.vi-layout>section>.plotengine,.vi-board>section>.plotengine,.vi-partition-body>.plotengine{position:absolute;inset:0;width:100%;height:100%}",
    ".vi-partition{display:flex;flex-direction:column}",
    ".vi-partition-header{flex:0 0 auto;margin:0;padding:12px 16px}",
    ".vi-partition-body{position:relative;flex:1 1 auto;min-width:0}",
    "[hidden]{display:none!important}"
  )
}

.pe_mount_json <- function(record) {
  if (length(record$charts) != 1L || nchar(record$markup, type="bytes") > 65536L)
    return(.pe_mount_encode(record))
  value <- record$charts[[1L]]$value
  shape <- .pe_mount_shape(value)
  if (is.null(shape)) return(.pe_mount_encode(record))
  source <- value$option$dataset$source
  record$charts[[1L]]$value <- shape
  key <- serialize(record, NULL, version=3)
  if (identical(key, .pe_mount_cache$wire_key))
    return(paste0(.pe_mount_cache$left, .pe_mount_encode(source), .pe_mount_cache$right))
  record$charts[[1L]]$value <- value
  wire <- .pe_mount_encode(record)
  if (length(key) > 262144L || nchar(wire, type="bytes") > 1048576L) return(wire)
  # Split only an unambiguous, byte-identical source. Keep no row vectors.
  field <- '"source":'
  token <- paste0(field, .pe_mount_encode(source))
  hits <- gregexpr(token, wire, fixed=TRUE)[[1L]]
  if (length(hits) == 1L && hits[1L] > 0L) {
    .pe_mount_cache$left <- substr(wire, 1L, hits[1L]+nchar(field)-1L)
    .pe_mount_cache$right <- substring(wire, hits[1L]+nchar(token))
    .pe_mount_cache$wire_key <- key
  }
  wire
}

.pe_mount_encode <- function(record) {
  attr(record, "TOJSON_ARGS") <- vi_json_args()
  text <- as.character(htmlwidgets:::toJSON(list(x=record)))
  if (!startsWith(text, "{\"x\":") || !endsWith(text, "}")) stop("VI_MOUNT: serializer wrapper changed", call.=FALSE)
  substr(text, 6L, nchar(text) - 1L)
}

.pe_asset_map <- function() {
  c(
    "vi-layout.js"="htmlwidgets/lib/vi-live/vi-layout.js",
    "r-mount.js"="htmlwidgets/lib/vi-live/r-mount.js",
    "echarts.min.js"="htmlwidgets/lib/echarts-6.1.0/echarts.min.js",
    "echarts-gl.min.js"="htmlwidgets/lib/echarts-gl-2.1.0/echarts-gl.min.js",
    "vi-selection.js"="htmlwidgets/lib/vi-live/vi-selection.js",
    "vi-live.js"="htmlwidgets/lib/vi-live/vi-live.js",
    "vi-player.js"="htmlwidgets/lib/vi-live/vi-player.js",
    "vi-resize.js"="htmlwidgets/lib/vi-live/vi-resize.js",
    "vi-table.js"="htmlwidgets/lib/vi-live/vi-table.js",
    "plotengine.js"="htmlwidgets/plotengine.js",
    "pe-application.js"="htmlwidgets/lib/vi-live/pe-application.js",
    "LICENSE"="LICENSE",
    "LICENSE.echarts"="htmlwidgets/lib/echarts-6.1.0/LICENSE",
    "NOTICE.echarts"="htmlwidgets/lib/echarts-6.1.0/NOTICE",
    "LICENSE.echarts-gl"="htmlwidgets/lib/echarts-gl-2.1.0/LICENSE"
  )
}

.pe_same_file <- function(left, right) {
  identical(readBin(left, "raw", file.info(left)$size), readBin(right, "raw", file.info(right)$size))
}

#' Copy the browser runtime a host page loads before VIR.mount
#'
#' @param path Directory that receives the scripts. Omit to inspect installed source paths without copying files.
#' @param overwrite Replace an existing file whose bytes differ. Identical files stay.
#' @return Invisible list with \code{path}, \code{scripts} in load order, and \code{files}.
#' @details The scripts are the installed PlotEngine runtime, including ECharts GL,
#'   so a later 3D chart can mount without a second copy. Load \code{scripts} in
#'   order, then call \code{VIR.mount}. This does not write a standalone page;
#'   \code{Export} remains that document.
#' @export
Assets <- function(path=NULL, overwrite=FALSE) {
  .vi_parameter_flag(overwrite, "overwrite")
  mapping <- .pe_asset_map()
  sources <- setNames(file.path(system.file(package="PlotEngine", mustWork=TRUE), unname(mapping)), names(mapping))
  missing <- names(sources)[!file.exists(sources)]
  if (length(missing)) stop("VI_ASSETS: installed runtime file missing: ", missing[[1L]], call.=FALSE)
  scripts <- setdiff(names(mapping), c("LICENSE", "LICENSE.echarts", "NOTICE.echarts", "LICENSE.echarts-gl"))
  if (is.null(path)) return(list(sources=sources, scripts=scripts, files=names(mapping)))
  .vi_parameter_text(path, "path", FALSE)
  if (file.exists(path) && !dir.exists(path)) stop("VI_ASSETS: path is a file; supply a directory", call.=FALSE)
  if (!dir.exists(path) && !dir.create(path, recursive=TRUE, showWarnings=FALSE)) stop("VI_ASSETS: cannot create directory", call.=FALSE)
  for (name in names(sources)) {
    source <- sources[[name]]
    dest <- file.path(path, name)
    if (file.exists(dest)) {
      if (.pe_same_file(source, dest)) next
      if (!overwrite) stop("VI_ASSETS: existing file differs; choose a new directory or overwrite=TRUE", call.=FALSE)
    }
    if (!file.copy(source, dest, overwrite=TRUE)) stop("VI_ASSETS: copy failed: ", name, call.=FALSE)
  }
  invisible(list(path=normalizePath(path, winslash="/", mustWork=TRUE), scripts=scripts, files=names(mapping)))
}

#' Build the record a host page passes to VIR.mount
#'
#' @param chart A retained chart, PlotEngine widget, board, tabs, sections, or layout.
#' @return A list of class \code{vi_mount}. \code{markup} is inserted into the host
#'   document. \code{charts} holds one payload per leaf. \code{json} is that record
#'   without the \code{json} field, serialized with the widget's 17-digit numeric
#'   contract. The supplied data.table is not copied.
#' @details Load \code{Assets()} first. Insert \code{markup}, call
#'   \code{VIR.install(host)}, then \code{VIR.mount(element, chart)} for each
#'   charts entry. A later edit uses \code{VIR.apply} with \code{op="chart"} and
#'   the \code{value} from a new \code{Mount(Update(...))}. The resize frame stays
#'   available in the host page unless the host sets \code{data-vi-sizing="host"}
#'   or \code{data-vi-resize="off"}. Toolbox, zoom, selection, theme, and playback
#'   stay on the native chart.
#' @param options_only Return the mounted options in leaf order, including supplied datasets.
#' @export
Mount <- function(chart, options_only=FALSE) {
  if (!is.logical(options_only) || length(options_only) != 1L || is.na(options_only))
    stop("VI_MOUNT: options_only must be TRUE or FALSE", call.=FALSE)
  if (options_only && inherits(chart,"vi_visualization") && is.null(chart$frames) && is.null(chart$evolution))
    return(list(.vi_widget_option(chart,vi_plot_option(chart),option_only=TRUE)))
  if (options_only && inherits(chart, c("vi_visualization", "vi_chart", "plotengine")))
    return(list(.pe_mount_widget(chart)$x$option))
  if (is.null(chart)) stop("VI_MOUNT: requires a retained chart, widget or composition", call.=FALSE)
  state <- .pe_mount_state()
  markup <- .pe_mount_node(chart, state, framed=TRUE)
  if (!length(state$charts) && is.null(state$readers)) stop("VI_MOUNT: chart produced no mountable leaf", call.=FALSE)
  if (options_only) return(lapply(state$charts, function(item) item$value$option))
  if (length(state$css) || inherits(chart, c("vi_board", "vi_tabs", "vi_sections", "vi_chart_layout"))) {
    markup <- paste0("<style>", .pe_mount_style(), paste(state$css, collapse=""), "</style>", markup)
  }
  record <- list(
    contract="plotengine.mount",
    version="1.0.0",
    charts=lapply(state$charts, function(item) list(id=item$id, value=item$value)),
    markup=markup
  )
  record$json <- .pe_mount_json(record)
  structure(record, class=c("vi_mount", "list"))
}
