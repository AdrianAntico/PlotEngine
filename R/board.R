# Low-level placement board. CSS grid positions are 1-based.
# ECharts axis, grid, and series indexes stay 0-based inside each chart.

.vi_board_positive <- function(value, name) {
  if (is.null(value)) {
    return(NULL)
  }
  if (!is.numeric(value) || length(value) != 1L || is.na(value) ||
      !is.finite(value) || value < 1 || value != floor(value)) {
    stop(sprintf("`%s` must be a positive integer.", name), call. = FALSE)
  }
  as.integer(value)
}

.vi_css_length <- function(value, name) {
  if (!is.character(value) || length(value) != 1L || is.na(value) ||
      !grepl("^[0-9]+(\\.[0-9]+)?(px|rem|em|%)$", value)) {
    stop(
      sprintf("`%s` must be one CSS length such as \"280px\" or \"100%%\".", name),
      call. = FALSE
    )
  }
  value
}

.vi_board_copy_widget <- function(widget) {
  copied <- widget
  copied$x <- widget$x
  copied$x$option <- widget$x$option
  copied$x$controls <- widget$x$controls
  if (is.list(widget$sizingPolicy)) {
    copied$sizingPolicy <- widget$sizingPolicy
    if (is.list(widget$sizingPolicy$browser)) {
      copied$sizingPolicy$browser <- widget$sizingPolicy$browser
      copied$sizingPolicy$browser$fill <- FALSE
    }
    if (is.list(widget$sizingPolicy$viewer)) {
      copied$sizingPolicy$viewer <- widget$sizingPolicy$viewer
      copied$sizingPolicy$viewer$fill <- FALSE
    }
  }
  copied$width <- "100%"
  copied$height <- "100%"
  copied
}

.vi_board_materialize <- function(chart) {
  if (inherits(chart,"pe_reader_panel")) return(chart)
  if (is.data.frame(chart)) {
    stop("A panel holds one chart. A data frame is not placed on the board.", call. = FALSE)
  }
  if (inherits(chart, "vi_panel") || inherits(chart, "vi_board") ||
      inherits(chart,"vi_tabs") || inherits(chart,"vi_sections") ||
      inherits(chart, "vi_chart_layout") || inherits(chart, "vi_payload") ||
      inherits(chart, "vi_controls")) {
    stop("A panel holds one chart.", call. = FALSE)
  }
  if (inherits(chart, "htmlwidget")) {
    if (!inherits(chart, "plotengine") ||
        !is.list(chart[["x"]][["option"]]) ||
        !is.list(chart[["x"]][["controls"]])) {
      stop("A panel widget must be a plotengine htmlwidget.", call. = FALSE)
    }
    return(.vi_board_copy_widget(chart))
  }
  if (inherits(chart, "vi_visualization")) {
    return(.vi_board_copy_widget(vi_widget(chart, width = "100%", height = "100%")))
  }
  if (inherits(chart, "vi_chart") || is.list(chart)) {
    return(.vi_board_copy_widget(vi_render(chart, width = "100%", height = "100%")))
  }
  stop(
    "A panel accepts a plotengine widget, a vi_chart, a vi_visualization, or a named ECharts option list.",
    call. = FALSE
  )
}

.vi_board_link_widget <- function(widget, link, link_mode="all") {
  if (is.null(link)) {
    return(widget)
  }
  current <- widget$x$controls$group
  if (!is.null(current) && !identical(as.character(current), link)) {
    stop(
      "This panel already has chart group \"", current,
      "\". Use that group as `link`, or leave `link` empty.",
      call. = FALSE
    )
  }
  widget$x$controls$group <- link
  widget$x$controls$connect <- identical(link_mode,"all")
  widget
}

.vi_board_cells <- function(row, col, rowspan, colspan) {
  keys <- character(rowspan * colspan)
  n <- 0L
  for (r in seq.int(row, row + rowspan - 1L)) {
    for (c in seq.int(col, col + colspan - 1L)) {
      n <- n + 1L
      keys[[n]] <- paste(r, c, sep = ":")
    }
  }
  keys
}

#' Place one chart on a presentation board.
#'
#' \code{row} and \code{col} are 1-based CSS grid positions. They are not
#' ECharts axis, grid, or series indexes. Leave both \code{NULL} to flow the
#' panel in order. A flowing panel uses \code{rowspan} 1 and \code{colspan} 1.
#'
#' @param chart A plotengine htmlwidget, a \code{vi_chart},
#'   a \code{vi_visualization}, or a named ECharts option list.
#' @param row,col 1-based grid position. Supply both, or neither.
#' @param rowspan,colspan Positive span in grid cells.
#' @param height CSS height of the cell. A length such as \code{"400px"}.
#' @return A \code{vi_panel} list. The chart is stored and rendered when the
#'   board is built.
vi_panel <- function(chart, row = NULL, col = NULL, rowspan = 1L, colspan = 1L,
                     height = "400px") {
  if (is.data.frame(chart)) {
    stop("A panel holds one chart. A data frame is not placed on the board.", call. = FALSE)
  }
  row <- .vi_board_positive(row, "row")
  col <- .vi_board_positive(col, "col")
  rowspan <- .vi_board_positive(rowspan, "rowspan")
  colspan <- .vi_board_positive(colspan, "colspan")
  if (is.null(rowspan) || is.null(colspan)) {
    stop("`rowspan` and `colspan` must be positive integers.", call. = FALSE)
  }
  if (is.null(row) != is.null(col)) {
    stop("Supply both `row` and `col`, or leave both empty.", call. = FALSE)
  }
  if(!identical(height,"auto"))height <- .vi_css_length(height, "height")
  structure(
    list(
      chart = chart,
      row = row,
      col = col,
      rowspan = rowspan,
      colspan = colspan,
      height = height
    ),
    class = c("vi_panel", "list")
  )
}

#' Arrange independent charts on a placement board.
#'
#' Each panel keeps its own ECharts option. The board places cells with CSS
#' grid. \code{link} copies each widget and sets the same \code{group} and
#' \code{connect = TRUE} so the widget calls \code{echarts.connect}. The
#' caller's chart is left unchanged. A panel that already has a different
#' group stops the board. Flowing cells use \code{repeat(auto-fit, minmax())}.
#' Placed cells use explicit 1-based \code{row} and \code{col} spans. A
#' container query collapses the board to one column when the board is at
#' most 720px wide.
#'
#' @param panels A nonempty list of \code{vi_panel()} cells or charts.
#' @param columns Column count. For a placed board, \code{NULL} uses the
#'   furthest occupied column. For a flowing board, \code{NULL} sizes columns
#'   with \code{minmax(min_column, 1fr)}; a count uses that many equal columns.
#' @param link A group id shared by every panel, or \code{NULL}.
#' @param link_mode all shares native positional actions and supplied-identity selection; selection shares only supplied identities. Use selection for differently ordered or differently coordinated tables.
#' @param min_column Minimum column size for a flowing board.
#' @param gap CSS gap between cells.
#' @param frame \code{NULL} keeps separate cells. \code{"instrument"} draws one shared frame with no gap.
#' @return A \code{vi_board} of version \code{"0.2.0"}.
vi_board <- function(panels, columns = NULL, link = NULL, min_column = "280px",
                     gap = "16px", link_mode = c("all","selection"), frame = NULL,
                     layout=NULL,widths=NULL,breakpoints=list(),ids=NULL,row_height=220,adaptive=FALSE,aspects=list()) {
  link_mode <- match.arg(link_mode)
  if (!is.null(frame) && !identical(frame, "instrument")) {
    stop("`frame` must be NULL or \"instrument\".", call. = FALSE)
  }
  if (!is.list(panels) || is.data.frame(panels) || !length(panels)) {
    stop("`panels` must be a nonempty list of vi_panel() cells or charts.", call. = FALSE)
  }
  if (!is.null(link)) {
    if (!is.character(link) || length(link) != 1L || is.na(link) || !nzchar(link)) {
      stop("`link` must be a single non-empty string or NULL.", call. = FALSE)
    }
  }
  min_column <- .vi_css_length(min_column, "min_column")
  gap <- .vi_css_length(gap, "gap")
  columns <- .vi_board_positive(columns, "columns")
  panels <- lapply(panels, function(panel) {
    if (inherits(panel, "vi_panel")) panel else vi_panel(panel)
  })
  placed <- vapply(panels, function(panel) !is.null(panel$row), logical(1))
  if (any(placed) && !all(placed)) {
    stop("Place every panel with row and col, or leave every panel to flow.", call. = FALSE)
  }
  mode <- if (any(placed)) "placed" else "auto"
  if (identical(mode, "auto")) {
    spans <- vapply(panels, function(panel) {
      panel$rowspan != 1L || panel$colspan != 1L
    }, logical(1))
    if (any(spans)) {
      stop("Flowing panels use rowspan 1 and colspan 1. Set row and col to span cells.", call. = FALSE)
    }
  }
  if (identical(mode, "placed")) {
    used <- character()
    for (panel in panels) {
      keys <- .vi_board_cells(panel$row, panel$col, panel$rowspan, panel$colspan)
      if (any(keys %in% used)) {
        stop("Panels overlap on the grid.", call. = FALSE)
      }
      used <- c(used, keys)
    }
    need <- max(vapply(panels, function(panel) panel$col + panel$colspan - 1L, integer(1)))
    if (is.null(columns)) {
      columns <- need
    } else if (need > columns) {
      stop("A panel extends past `columns`.", call. = FALSE)
    }
  }
  placement_options <- if(adaptive||length(aspects)||!is.null(layout)||length(breakpoints)||!is.null(widths)||!is.null(ids)) .vi_layout_options(length(panels),ids,layout,widths,breakpoints,as.numeric(sub("px$","",gap)),as.numeric(sub("px$","",min_column)),row_height,aspects) else NULL
  if(!is.null(placement_options)&&!is.null(placement_options$widths)&&is.null(placement_options$layout)&& (is.null(columns)||length(placement_options$widths)!=columns)) .vi_layout_error("positive widths must match column count")
  resolved <- lapply(panels, function(panel) {
    widget <- if(inherits(panel$chart,c("vi_board","vi_tabs","vi_sections"))) .vi_display_map(panel$chart,function(w).vi_board_link_widget(w,link,link_mode)) else .vi_board_link_widget(.vi_board_materialize(panel$chart), link, link_mode)
    if(inherits(widget,"htmlwidget")&&is.null(widget$elementId))widget$elementId<-.vi_composition_id("vi-component-")
    list(
      widget = widget,
      chart = panel$chart,
      row = panel$row,
      col = panel$col,
      rowspan = panel$rowspan,
      colspan = panel$colspan,
      height = if(identical(panel$height,"auto"))paste0(.vi_layout_height(panel$chart,.vi_layout_widget_height(widget)),"px") else panel$height
    )
  })
  widget_ids <- vapply(resolved, function(panel) {
    id <- panel$widget$elementId
    if (is.null(id) || !nzchar(id)) "" else as.character(id)
  }, character(1))
  repeated <- unique(widget_ids[nzchar(widget_ids) & duplicated(widget_ids)])
  if (length(repeated)) {
    for (i in seq_along(resolved)) {
      id <- resolved[[i]]$widget$elementId
      if (!is.null(id) && id %in% repeated) {
        resolved[[i]]$widget$elementId <- NULL
      }
    }
  }
  structure(
    list(
      contract = "plotengine.board",
      version = "0.2.0",
      panels = resolved,
      columns = columns,
      link = link,
      link_mode = link_mode,
      min_column = min_column,
      gap = gap,
      mode = mode,
      frame = frame,
      layout_id = .vi_composition_id("vi-layout-"),
      layout_options = placement_options
    ),
    class = c("vi_board", "list")
  )
}

#' Render a placement board as HTML.
#'
#' Each cell contains that panel's htmlwidget at \code{width} and \code{height}
#' \code{"100\%"}. The cell height is the panel height. At a board width of
#' 720px or less, a container query stacks the cells in one column and clears
#' explicit grid placement. At 700px the cell shadow drops. At 420px the gap
#' tightens and the corner radius shrinks. Cell height stays the panel height.
#'
#' @param x A \code{vi_board}.
#' @return A browsable HTML tag list.
vi_board_html <- function(x) {
  if (!inherits(x, "vi_board")) {
    stop("`x` must be a vi_board().", call. = FALSE)
  }
  if(!is.null(x$layout_options))return(.vi_layout_board_html(x))
  dark <- .vi_board_dark(x)
  rules <- paste0(
    ".vi-board-frame{container-type:inline-size;container-name:vi-board;width:100%;background:var(--vi-canvas,#f4f7fb);border-radius:16px;padding:12px;box-sizing:border-box;}",
    ".vi-board{display:grid;width:100%;align-items:stretch;}",
    ".vi-board-auto{grid-template-columns:repeat(auto-fit,minmax(min(100%,var(--vi-min-column,280px)),1fr));}",
    ".vi-board-counted,.vi-board-placed{grid-template-columns:repeat(var(--vi-board-columns),minmax(0,1fr));}",
    ".vi-board-cell{min-width:0;min-height:0;height:var(--vi-cell-height,400px);background:var(--vi-surface,#ffffff);border:1px solid var(--vi-border,#e5edf5);border-radius:14px;box-shadow:0 8px 22px rgba(15,23,42,0.06);overflow:hidden;}",
    ".vi-board-cell:focus-within{outline:3px solid #38bdf8;outline-offset:2px;box-shadow:0 0 0 1px var(--vi-surface,#0f172a);}",
    ".vi-board-cell .html-widget{width:100% !important;height:100% !important;}",
    "@container vi-board (max-width:720px){.vi-board{grid-template-columns:minmax(0,1fr);}",
    ".vi-board-cell{grid-column:auto !important;grid-row:auto !important;}}",
    "@container vi-board (max-width:700px){.vi-board-cell{border-radius:10px;box-shadow:none;}}",
    "@container vi-board (max-width:420px){.vi-board{gap:8px !important;}",
    ".vi-board-cell{border-radius:8px;box-shadow:none;}}"
  )
  if (isTRUE(dark)) rules <- paste0(rules,
    ".vi-board-frame.vi-board-dark{background:var(--vi-surface,#0f172a);color:var(--vi-ink,#e8eef6);}",
    ".vi-board-frame.vi-board-dark .vi-board-cell{background:var(--vi-surface,#0f172a);border-color:var(--vi-border,#4b6078);box-shadow:none;}"
  )
  if (identical(x$frame, "instrument")) rules <- paste0(rules,
    ".vi-board-frame.vi-board-instrument{padding:0;overflow:hidden;border:1px solid var(--vi-border,#e5edf5);}",
    ".vi-board-frame.vi-board-instrument .vi-board{gap:0 !important;}",
    ".vi-board-frame.vi-board-instrument .vi-board-cell{border:0;border-radius:0;box-shadow:none;background:transparent;}",
    ".vi-board-frame.vi-board-instrument .vi-board-cell + .vi-board-cell{border-top:1px solid var(--vi-border,#e5edf5);}",
    ".vi-board-frame.vi-board-instrument .vi-board-cell:nth-child(3){border-left:1px solid var(--vi-border,#e5edf5);}",
    "@container vi-board (max-width:720px){.vi-board-frame.vi-board-instrument .vi-board-cell:nth-child(3){border-left:0;}}"
  )
  cells <- lapply(x$panels, function(panel) {
    style <- paste0("height:", panel$height, ";--vi-cell-height:", panel$height, ";")
    if (identical(x$mode, "placed")) {
      style <- paste0(
        style,
        "grid-column:", panel$col, " / span ", panel$colspan, ";",
        "grid-row:", panel$row, " / span ", panel$rowspan, ";"
      )
    }
    htmltools::tags$div(class = "vi-board-cell", style = style, panel$widget)
  })
  board_class <- if (identical(x$mode, "placed")) {
    "vi-board vi-board-placed"
  } else if (is.null(x$columns)) {
    "vi-board vi-board-auto"
  } else {
    "vi-board vi-board-counted"
  }
  board_style <- paste0("gap:", x$gap, ";--vi-min-column:", x$min_column, ";")
  if (!is.null(x$columns)) {
    board_style <- paste0(board_style, "--vi-board-columns:", x$columns, ";")
  }
  frame_class <- "vi-board-frame"
  if (isTRUE(dark)) frame_class <- paste(frame_class, "vi-board-dark")
  if (identical(x$frame, "instrument")) frame_class <- paste(frame_class, "vi-board-instrument")
  htmltools::browsable(htmltools::tagList(
    htmltools::tags$style(htmltools::HTML(rules)),
    htmltools::tags$div(
      class = frame_class,
      style = .vi_composition_style(lapply(x$panels,`[[`,"widget")),
      `data-vi-board` = x$version,
      `data-vi-board-mode` = x$mode,
      `data-vi-board-link` = if (is.null(x$link)) "" else x$link,
      htmltools::tags$div(class = board_class, style = board_style, cells)
    )
  ))
}

#' Render a board when htmltools flattens a tag list.
#'
#' htmltools splices a bare list. This method renders the grid instead.
#'
#' @param x A \code{vi_board}.
#' @param ... Passed to \code{htmltools::as.tags()}.
#' @return HTML tags for the board.
as.tags.vi_board <- function(x, ...) {
  htmltools::as.tags(vi_board_html(x), ...)
}

#' Embed a board in a knitr document.
#'
#' @param x A \code{vi_board}.
#' @param ... Passed to knitr.
#' @return The knitr result for the board HTML.
knit_print.vi_board <- function(x, ...) {
  knitr::knit_print(vi_board_html(x), ...)
}

#' Print a placement board.
#'
#' @param x A \code{vi_board}.
#' @param ... Passed to HTML printing.
#' @return \code{x}, invisibly.
print.vi_board <- function(x, ...) {
  print(vi_board_html(x), ...)
  invisible(x)
}
