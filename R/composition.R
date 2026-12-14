# Tabs and sections place the same charts as vi_board. They do not share
# scales or estimate a facet. link uses the board's group and connect path.

.vi_composition_env <- new.env(parent = emptyenv())

.vi_composition_id <- function(prefix) {
  n <- 0L
  if (exists("n", envir = .vi_composition_env, inherits = FALSE)) {
    n <- get("n", envir = .vi_composition_env, inherits = FALSE)
  }
  n <- n + 1L
  assign("n", n, envir = .vi_composition_env)
  paste0(prefix, n)
}

.vi_composition_titles <- function(titles, fallback_names, n, label, prefix) {
  if (is.null(titles)) {
    if (!is.null(fallback_names) && length(fallback_names) == n && all(nzchar(fallback_names))) {
      return(as.character(fallback_names))
    }
    return(paste(prefix, seq_len(n)))
  }
  if (!is.character(titles) || length(titles) != n || anyNA(titles) || any(!nzchar(titles))) {
    stop(sprintf("`%s` must be %d non-empty strings.", label, n), call. = FALSE)
  }
  titles
}

# Reuse existing display objects; only copy small placement/control structures.
.vi_display_map <- function(display,fn) {
  if(inherits(display,"vi_board")) {
    display$panels<-lapply(display$panels,function(panel){panel$widget<-.vi_display_map(panel$widget,fn);panel})
    return(display)
  }
  if(inherits(display,"vi_tabs")) {display$widgets<-lapply(display$widgets,.vi_display_map,fn=fn);return(display)}
  if(inherits(display,"vi_sections")) {
    display$boards<-lapply(display$boards,.vi_display_map,fn=fn)
    return(display)
  }
  fn(display)
}
.vi_display_widgets <- function(display) {
  if(inherits(display,"pe_reader_panel"))return(list())
  if(inherits(display,"vi_board"))return(unlist(lapply(display$panels,function(p).vi_display_widgets(p$widget)),recursive=FALSE))
  if(inherits(display,"vi_tabs"))return(unlist(lapply(display$widgets,.vi_display_widgets),recursive=FALSE))
  if(inherits(display,"vi_sections"))return(unlist(lapply(display$boards,.vi_display_widgets),recursive=FALSE))
  list(display)
}
.vi_composition_widgets <- function(charts, link, label, link_mode="all") {
  if (!is.list(charts) || is.data.frame(charts) || !length(charts)) {
    stop(sprintf("`%s` must be a nonempty list of charts.", label), call. = FALSE)
  }
  widgets <- lapply(unname(charts),function(chart) {
    if(inherits(chart,c("vi_board","vi_sections"))) {
      resolved<-.vi_display_map(chart,function(w).vi_board_link_widget(.vi_board_materialize(w),link,link_mode))
      if(!is.null(link)) {
        resolved$link<-link;resolved$link_mode<-link_mode
        if(inherits(resolved,"vi_sections"))resolved$boards<-lapply(resolved$boards,function(b){b$link<-link;b$link_mode<-link_mode;b})
      }
      return(resolved)
    }
    .vi_board_link_widget(.vi_board_materialize(chart),link,link_mode)
  })
  leaves<-unlist(lapply(widgets,.vi_display_widgets),recursive=FALSE)
  ids<-vapply(leaves,function(w)if(is.null(w$elementId))"" else as.character(w$elementId),"")
  repeated<-unique(ids[nzchar(ids)&duplicated(ids)])
  if(length(repeated))widgets<-lapply(widgets,.vi_display_map,fn=function(w){if(!is.null(w$elementId)&&w$elementId%in%repeated)w$elementId<-NULL;w})
  widgets
}

.vi_composition_link <- function(link) {
  if (is.null(link)) {
    return(NULL)
  }
  if (!is.character(link) || length(link) != 1L || is.na(link) || !nzchar(link)) {
    stop("`link` must be a single non-empty string or NULL.", call. = FALSE)
  }
  link
}

.vi_tab_script <- function(root_id) {
  sprintf(
    "(function(){var root=document.getElementById('%s');if(!root)return;var buttons=Array.from(root.querySelectorAll('[data-vi-tab]')).filter(function(b){return b.closest('[data-vi-tabs]')===root;});var panels=Array.from(root.querySelectorAll('[data-vi-tab-panel]')).filter(function(p){return p.closest('[data-vi-tabs]')===root;});function show(index){for(var i=0;i<buttons.length;i++){var on=i===index;buttons[i].setAttribute('aria-selected',on?'true':'false');buttons[i].tabIndex=on?0:-1;buttons[i].classList.toggle('is-selected',on);if(panels[i])panels[i].hidden=!on;}if(panels[index]){void panels[index].offsetWidth;}window.dispatchEvent(new Event('resize'));}for(var i=0;i<buttons.length;i++){buttons[i].addEventListener('click',function(){show(Number(this.getAttribute('data-vi-tab')));});buttons[i].addEventListener('keydown',function(e){var index=Number(this.getAttribute('data-vi-tab')),next=null;if(e.key==='ArrowRight')next=(index+1)%%buttons.length;else if(e.key==='ArrowLeft')next=(index+buttons.length-1)%%buttons.length;else if(e.key==='Home')next=0;else if(e.key==='End')next=buttons.length-1;if(next!==null){e.preventDefault();show(next);buttons[next].focus();}});}})();",
    root_id
  )
}

.vi_section_script <- function(root_id) {
  sprintf(
    "(function(){var root=document.getElementById('%s');if(!root)return;var sections=root.querySelectorAll('details');for(var i=0;i<sections.length;i++){sections[i].addEventListener('toggle',function(){void this.offsetWidth;window.dispatchEvent(new Event('resize'));});}})();",
    root_id
  )
}

.vi_widget_background <- function(widget) {
  if (inherits(widget, "htmlwidget") && is.list(widget$x) && is.list(widget$x$option)) widget$x$option$backgroundColor else NULL
}
.vi_displays_dark <- function(widgets) {
  leaves <- list()
  for (item in widgets) {
    for (leaf in .vi_display_widgets(item)) leaves[[length(leaves) + 1L]] <- leaf
  }
  if (!length(leaves)) return(FALSE)
  dark <- vapply(leaves, function(widget) isTRUE(.vi_color_dark(.vi_widget_background(widget))), logical(1))
  sum(dark) * 2L >= length(dark)
}
.vi_board_dark <- function(x) {
  if (!length(x$panels)) return(FALSE)
  leaves<-.vi_display_widgets(x)
  if(!length(leaves))return(FALSE)
  dark <- vapply(leaves, function(w) isTRUE(.vi_color_dark(.vi_widget_background(w))), logical(1))
  sum(dark) * 2L >= length(dark)
}
.vi_composition_style <- function(widgets) {
  leaves <- unlist(lapply(widgets,.vi_display_widgets),recursive=FALSE)
  hex <- function(x,fallback) if(is.character(x)&&length(x)==1L&&!is.na(x)&&grepl("^#[0-9a-fA-F]{6}$",x))x else fallback
  papers <- vapply(leaves,function(w)hex(.vi_widget_background(w),"#ffffff"),"")
  paper <- if(length(papers))names(sort(table(papers),decreasing=TRUE))[[1L]] else "#ffffff"
  w <- if(length(leaves))leaves[[match(paper,papers)]] else NULL
  option <- if(is.null(w))list() else w$x$option
  dark <- isTRUE(.vi_color_dark(paper))
  ink <- hex(option$textStyle$color,if(dark)"#edf3fc" else "#172d4a")
  accent <- option$color[[1L]]
  if(is.list(accent))accent<-accent$colorStops[[1L]]$color
  accent <- hex(accent,if(dark)"#7dd3fc" else "#2458a6")
  mix <- function(a,b,t){v<-as.numeric((grDevices::col2rgb(a)*(1-t)+grDevices::col2rgb(b)*t)/255);grDevices::rgb(v[1L],v[2L],v[3L])}
  face <- option$textStyle$fontFamily
  if(is.null(face)||length(face)!=1L||!grepl("^[a-zA-Z0-9 ,_-]+$",face))face<-"system-ui,sans-serif"
  values <- c(canvas=mix(paper,if(dark)"#000000" else ink,if(dark).14 else .035),surface=paper,ink=ink,muted=mix(paper,ink,.68),border=mix(paper,ink,.17),soft=mix(paper,ink,.055),accent=accent,`active-ink`=if(isTRUE(.vi_color_dark(accent)))"#ffffff" else "#101a2e",font=face)
  paste0(paste0("--vi-",names(values),":",values,collapse=";"),";")
}

.vi_composition_css <- function(dark = FALSE) {
  css <- paste0(
    ".vi-tabs,.vi-sections{width:100%;container-type:inline-size;container-name:vi-composition;font-family:var(--vi-font,system-ui),sans-serif;color:var(--vi-ink,#18263b);}",
    ".vi-tab-list{display:flex;flex-wrap:wrap;gap:8px;margin:0 0 12px;}",
    ".vi-tab-list button{font:600 13px/1.2 \"Segoe UI\",system-ui,sans-serif;border:1px solid var(--vi-border,#d5e0ea);",
    "background:var(--vi-surface,#fff);color:var(--vi-ink,#18263b);border-radius:999px;padding:8px 14px;cursor:pointer;min-height:40px;}",
    ".vi-tab-list button.is-selected{background:var(--vi-accent,#1d4e89);border-color:var(--vi-accent,#1d4e89);color:var(--vi-active-ink,#f8fafc);box-shadow:0 6px 16px rgba(29,78,137,0.25);}",
    ".vi-tab-panel{min-width:0;background:var(--vi-surface,#fff);border:1px solid var(--vi-border,#e5edf5);border-radius:14px;overflow:hidden;}",
    ".vi-tab-panel .html-widget,.vi-section .html-widget{width:100% !important;height:100% !important;}",
    ".vi-sections{display:flex;flex-direction:column;gap:12px;}",
    ".vi-section{min-width:0;background:var(--vi-surface,#fff);border:1px solid var(--vi-border,#e5edf5);border-radius:14px;padding:12px 14px;box-shadow:0 8px 22px rgba(15,23,42,0.05);}",
    ".vi-section h2,.vi-section summary{font-size:18px;font-weight:700;color:var(--vi-ink,#18263b);margin:0 0 12px;overflow-wrap:anywhere;line-height:1.25;}",
    ".vi-section summary{cursor:pointer;overflow-wrap:anywhere;}",
    ".vi-tab-list button{max-width:100%;overflow-wrap:anywhere;}.vi-tab-list button:focus-visible,.vi-tab-panel:focus-visible,.vi-section summary:focus-visible{outline:3px solid #38bdf8;outline-offset:3px;box-shadow:0 0 0 1px var(--vi-surface,#0f172a);}",
    "@media (pointer:coarse){.vi-tab-list button{min-height:44px;min-width:44px;}}",
    "@container vi-composition (max-width:700px){.vi-tab-list{gap:6px;}.vi-tab-list button{padding:8px 12px;font-size:12px;min-height:40px;}.vi-section{padding:8px 10px;}}",
    "@container vi-composition (max-width:420px){.vi-tab-list{gap:6px;}.vi-tab-list button{padding:8px 12px;font-size:12px;min-height:40px;}",
    ".vi-section{padding:8px 10px;border-radius:10px;box-shadow:none;margin-bottom:8px;}",
    ".vi-section h2,.vi-section summary{font-size:15px;}}"
  )
  if (!isTRUE(dark)) return(css)
  paste0(css,
    ".vi-tabs.vi-composition-dark,.vi-sections.vi-composition-dark{color:var(--vi-ink,#e8eef6);}",
    ".vi-composition-dark .vi-tab-list button{background:var(--vi-soft,#1e293b);color:var(--vi-ink,#e8eef6);border-color:var(--vi-border,#4b6078);}",
    ".vi-composition-dark .vi-tab-list button.is-selected{background:var(--vi-accent,#1d4e89);border-color:var(--vi-accent,#1d4e89);color:var(--vi-active-ink,#f8fafc);}",
    ".vi-composition-dark .vi-tab-panel,.vi-composition-dark .vi-section{background:var(--vi-surface,#0f172a);border-color:var(--vi-border,#4b6078);box-shadow:none;}",
    ".vi-composition-dark .vi-section h2,.vi-composition-dark .vi-section summary{color:var(--vi-ink,#e8eef6);}",
    ".vi-composition-dark .vi-tab-list button:focus-visible,.vi-composition-dark .vi-tab-panel:focus-visible,.vi-composition-dark .vi-section summary:focus-visible{outline-color:#7dd3fc;}"
  )
}

#' Place charts on a tab strip.
#'
#' One chart is visible. The others stay in the page so a shared
#' \code{link} group remains connected. Choosing a tab dispatches a window
#' resize, and each chart uses its own client size. \code{link} follows
#' \code{vi_board()}: the caller's chart is unchanged.
#'
#' @param charts A nonempty list of existing vi_board/vi_sections displays, plotengine widgets,
#'   \code{vi_chart} values, \code{vi_visualization} values, or named
#'   ECharts option lists.
#' @param titles Tab labels. \code{NULL} uses the list names, or
#'   \code{"Chart 1"} and so on.
#' @param label Accessible name for the tab strip. Arrow keys, Home and End activate tabs while keeping chart instances.
#' @param selected 1-based tab shown first.
#' @param height CSS height of the visible panel, or auto. Existing boards/sections default to auto height when omitted; direct widgets use 400px under auto. Fixed composed panels scroll instead of clipping.
#' @param link A group id shared by every chart, or \code{NULL}.
#' @param link_mode all shares native positional actions and supplied-identity selection; selection shares only supplied identities.
#' @return A \code{vi_tabs} list of version \code{"0.3.0"}.
vi_tabs <- function(charts, titles = NULL, selected = 1L, height = "400px",
                    link = NULL, link_mode = c("all","selection"), label = "Visualization views") {
  link_mode <- match.arg(link_mode)
  .vi_parameter_text(label,"label",FALSE)
  link <- .vi_composition_link(link)
  composed<-is.list(charts)&&any(vapply(charts,inherits,logical(1),c("vi_board","vi_sections")))
  if(missing(height)&&composed)height<-"auto"
  if(!identical(height,"auto"))height <- .vi_css_length(height, "height")
  widgets <- .vi_composition_widgets(charts, link, "charts", link_mode)
  n <- length(widgets)
  titles <- .vi_composition_titles(titles, names(charts), n, "titles", "Chart")
  selected <- .vi_board_positive(selected, "selected")
  if (is.null(selected) || selected > n) {
    stop("`selected` must be a tab index from 1 through the number of charts.", call. = FALSE)
  }
  structure(
    list(
      contract = "plotengine.tabs",
      version = "0.3.0",
      widgets = widgets,
      titles = titles,
      selected = selected,
      label = label,
      height = height,
      link_mode = link_mode,
      link = link
    ),
    class = c("vi_tabs", "list")
  )
}

#' Render a tab strip as HTML.
#'
#' @param x A \code{vi_tabs} value.
#' @return A browsable HTML tag list.
vi_tabs_html <- function(x) {
  if (!inherits(x, "vi_tabs")) {
    stop("`x` must be a vi_tabs().", call. = FALSE)
  }
  root_id <- .vi_composition_id("vi-tabs-")
  buttons <- lapply(seq_along(x$titles), function(i) {
    selected <- i == x$selected
    htmltools::tags$button(
      type = "button",
      class = if (selected) "is-selected" else NULL,
      role = "tab",
      id = paste0(root_id,"-tab-",i),
      `aria-controls` = paste0(root_id,"-panel-",i),
      tabindex = if(selected) 0L else -1L,
      `data-vi-tab` = i - 1L,
      `aria-selected` = if (selected) "true" else "false",
      x$titles[[i]]
    )
  })
  panels <- lapply(seq_along(x$widgets), function(i) {
    htmltools::tags$div(
      class = "vi-tab-panel",
      role = "tabpanel",
      id = paste0(root_id,"-panel-",i),
      `aria-labelledby` = paste0(root_id,"-tab-",i),
      tabindex = 0L,
      `data-vi-tab-panel` = i - 1L,
      hidden = if (i == x$selected) NULL else NA,
      style = paste0("height:",if(identical(x$height,"auto")&&inherits(x$widgets[[i]],c("htmlwidget","pe_reader_panel")))"400px" else x$height,";",if(inherits(x$widgets[[i]],c("vi_board","vi_sections")))"overflow:auto;" else ""),
      x$widgets[[i]]
    )
  })
  dark <- .vi_displays_dark(x$widgets)
  htmltools::browsable(htmltools::tagList(
    htmltools::tags$style(htmltools::HTML(.vi_composition_css(dark))),
    htmltools::tags$div(
      id = root_id,
      style = .vi_composition_style(x$widgets),
      class = if (dark) "vi-tabs vi-composition-dark" else "vi-tabs",
      `data-vi-tabs` = x$version,
      `data-vi-tabs-link` = if (is.null(x$link)) "" else x$link,
      htmltools::tags$div(class = "vi-tab-list", role = "tablist", `aria-label` = if(is.null(x$label))"Visualization views" else x$label, buttons),
      panels,
      htmltools::tags$script(htmltools::HTML(.vi_tab_script(root_id)))
    )
  ))
}

#' @param x A \code{vi_tabs} value.
#' @param ... Passed to \code{htmltools::as.tags()}.
#' @return HTML tags for the tab strip.
as.tags.vi_tabs <- function(x, ...) {
  htmltools::as.tags(vi_tabs_html(x), ...)
}

#' @param x A \code{vi_tabs} value.
#' @param ... Passed to knitr.
#' @return The knitr result for the tab HTML.
knit_print.vi_tabs <- function(x, ...) {
  knitr::knit_print(vi_tabs_html(x), ...)
}

#' @param x A \code{vi_tabs} value.
#' @param ... Passed to HTML printing.
#' @return \code{x}, invisibly.
print.vi_tabs <- function(x, ...) {
  print(vi_tabs_html(x), ...)
  invisible(x)
}

.vi_section_charts <- function(section, index) {
  if (inherits(section, "pe_reader_panel")) return(list(section))
  if (inherits(section, "htmlwidget") || inherits(section, "vi_chart") ||
      inherits(section, "vi_visualization")) {
    return(list(section))
  }
  if (inherits(section, "vi_board") || inherits(section, "vi_panel") ||
      inherits(section, "vi_tabs") || inherits(section, "vi_sections") ||
      inherits(section, "vi_chart_layout") || inherits(section, "vi_payload") ||
      inherits(section, "vi_controls")) {
    stop(sprintf("`sections[[%d]]` must be a chart or a list of charts.", index), call. = FALSE)
  }
  if (is.list(section) && !is.data.frame(section) && !is.null(names(section)) &&
      "series" %in% names(section) &&
      !inherits(section[[1]], "htmlwidget") &&
      !inherits(section[[1]], "vi_chart") &&
      !inherits(section[[1]], "vi_visualization")) {
    return(list(section))
  }
  if (!is.list(section) || is.data.frame(section) || !length(section)) {
    stop(sprintf("`sections[[%d]]` must be a chart or a list of charts.", index), call. = FALSE)
  }
  section
}

#' Place charts in report sections.
#'
#' Each section is a \code{vi_board()}. The board's container query still
#' stacks a section at 720px. \code{link} is shared by every chart in every
#' section. Opening or closing a collapsible section dispatches a window
#' resize. This is not a facet grammar.
#'
#' @param sections A nonempty list. Each element is one chart or a list of
#'   charts. Names become the section titles when \code{titles} is
#'   \code{NULL}.
#' @param titles Section titles.
#' @param columns Column count forwarded to each board. \code{NULL} flows.
#' @param height CSS height of each chart cell.
#' @param collapsible When \code{TRUE}, each section is a \code{details}
#'   element.
#' @param open \code{TRUE}, \code{FALSE}, or one logical value per section.
#'   Used when \code{collapsible} is \code{TRUE}.
#' @param link A group id shared by every chart, or \code{NULL}.
#' @param link_mode all shares native positional actions and supplied-identity selection; selection shares only supplied identities.
#' @param gap CSS gap inside each board.
#' @param section_gap CSS gap between sections.
#' @return A \code{vi_sections} list of version \code{"0.3.0"}.
vi_sections <- function(sections, titles = NULL, columns = NULL, height = "400px",
                        collapsible = TRUE, open = TRUE, link = NULL,
                        gap = "16px", section_gap = "16px", link_mode = c("all","selection")) {
  link_mode <- match.arg(link_mode)
  if (!is.list(sections) || is.data.frame(sections) || !length(sections)) {
    stop("`sections` must be a nonempty list of chart lists.", call. = FALSE)
  }
  link <- .vi_composition_link(link)
  height <- .vi_css_length(height, "height")
  gap <- .vi_css_length(gap, "gap")
  section_gap <- .vi_css_length(section_gap, "section_gap")
  if (!is.logical(collapsible) || length(collapsible) != 1L || is.na(collapsible)) {
    stop("`collapsible` must be TRUE or FALSE.", call. = FALSE)
  }
  n <- length(sections)
  if (!is.logical(open) || !length(open) || anyNA(open) ||
      !(length(open) == 1L || length(open) == n)) {
    stop("`open` must be TRUE, FALSE, or one logical value per section.", call. = FALSE)
  }
  if (length(open) == 1L) {
    open <- rep(open, n)
  }
  titles <- .vi_composition_titles(titles, names(sections), n, "titles", "Section")
  boards <- lapply(seq_len(n), function(i) {
    charts <- .vi_section_charts(sections[[i]], i)
    panels <- lapply(charts, function(chart) vi_panel(chart, height = height))
    vi_board(panels, columns = columns, link = link, gap = gap, link_mode = link_mode)
  })
  structure(
    list(
      contract = "plotengine.sections",
      version = "0.3.0",
      boards = boards,
      titles = titles,
      collapsible = collapsible,
      open = open,
      link = link,
      link_mode = link_mode,
      section_gap = section_gap
    ),
    class = c("vi_sections", "list")
  )
}

#' Render report sections as HTML.
#'
#' @param x A \code{vi_sections} value.
#' @return A browsable HTML tag list.
vi_sections_html <- function(x) {
  if (!inherits(x, "vi_sections")) {
    stop("`x` must be a vi_sections().", call. = FALSE)
  }
  root_id <- .vi_composition_id("vi-sections-")
  blocks <- lapply(seq_along(x$boards), function(i) {
    grid <- vi_board_html(x$boards[[i]])
    if (isTRUE(x$collapsible)) {
      htmltools::tags$details(
        class = "vi-section",
        open = if (isTRUE(x$open[[i]])) NA else NULL,
        htmltools::tags$summary(x$titles[[i]]),
        grid
      )
    } else {
      htmltools::tags$section(
        class = "vi-section",
        htmltools::tags$h2(x$titles[[i]]),
        grid
      )
    }
  })
  dark <- .vi_displays_dark(x$boards)
  htmltools::browsable(htmltools::tagList(
    htmltools::tags$style(htmltools::HTML(.vi_composition_css(dark))),
    htmltools::tags$div(
      id = root_id,
      class = if (dark) "vi-sections vi-composition-dark" else "vi-sections",
      style = paste0(.vi_composition_style(x$boards),"gap:", x$section_gap, ";"),
      `data-vi-sections` = x$version,
      `data-vi-sections-link` = if (is.null(x$link)) "" else x$link,
      blocks,
      htmltools::tags$script(htmltools::HTML(.vi_section_script(root_id)))
    )
  ))
}

#' @param x A \code{vi_sections} value.
#' @param ... Passed to \code{htmltools::as.tags()}.
#' @return HTML tags for the sections.
as.tags.vi_sections <- function(x, ...) {
  htmltools::as.tags(vi_sections_html(x), ...)
}

#' @param x A \code{vi_sections} value.
#' @param ... Passed to knitr.
#' @return The knitr result for the section HTML.
knit_print.vi_sections <- function(x, ...) {
  knitr::knit_print(vi_sections_html(x), ...)
}

#' @param x A \code{vi_sections} value.
#' @param ... Passed to HTML printing.
#' @return \code{x}, invisibly.
print.vi_sections <- function(x, ...) {
  print(vi_sections_html(x), ...)
  invisible(x)
}
