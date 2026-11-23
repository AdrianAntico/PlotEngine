# Codex independent chart layout; native widgets own rendering/lifecycle.
.vi_layout_validate <- function(x) {
  if(!inherits(x,"vi_chart_layout")||!is.list(x$plots)||!length(x$plots)) .vi_chart_stop("INVALID_LAYOUT","plots","requires retained chart list")
  if(!is.numeric(x$ncol)||length(x$ncol)!=1L||is.na(x$ncol)||!is.finite(x$ncol)||x$ncol<1||x$ncol!=floor(x$ncol)) .vi_chart_stop("INVALID_LAYOUT","ncol","requires positive integer")
  if(!is.numeric(x$height)||length(x$height)!=1L||is.na(x$height)||!is.finite(x$height)||x$height<100) .vi_chart_stop("INVALID_LAYOUT","height","requires finite height of at least100px")
  for(p in x$plots)vi_plot_option(p)
  invisible(x)
}
#' Arrange independent retained charts as responsive small multiples
#' @param plots Nonempty list of vi_visualization objects, already explicitly prepared.
#' @param ncol Maximum grid columns; small screens show one column.
#' @param height Per-chart pixel height.
#' @return vi_chart_layout retaining complete copied child envelopes. No grouping,
#'   scale sharing, dataset merging or facet estimation is performed.
vi_layout <- function(plots,ncol=2L,height=420) .vi_chart_try({
  if(!is.list(plots)||!length(plots)||!all(vapply(plots,inherits,logical(1),"vi_visualization")))
    .vi_chart_stop("INVALID_LAYOUT","plots","supply a nonempty list of retained visualizations")
  retained <- lapply(plots,function(p){vi_plot_option(p);p$prepared <- .vi_chart_snapshot(p$prepared);p})
  out <- structure(list(plots=retained,ncol=ncol,height=height),class=c("vi_chart_layout","list"))
  .vi_layout_validate(out);out
})
#' Render every child of a retained chart layout
#' @param x A vi_chart_layout.
#' @return Browsable HTML tags with native child widgets. Any child refusal stops
#'   the entire layout; failed charts are not replaced with empty success output.
vi_layout_widget <- function(x) .vi_chart_try({
  .vi_layout_validate(x)
  # Retained scientific envelopes stay on x; Grok owns placement and lifecycle.
  height<-paste0(format(x$height,scientific=FALSE,trim=TRUE),"px")
  board<-vi_board(lapply(x$plots,function(p)vi_panel(p,height=height)),columns=x$ncol)
  contexts<-lapply(seq_along(x$plots),function(i)htmltools::tags$p(
    style="font:12px system-ui,sans-serif;white-space:pre-wrap;overflow-wrap:anywhere;margin:8px;",
    paste0("Panel ",i,": ",vi_plot_option(x$plots[[i]])$title$subtext)))
  htmltools::browsable(htmltools::tagList(vi_board_html(board),
    htmltools::tags$div(class="vi-layout-context",contexts)))
})
#' Print an independent chart layout
#' @param x A vi_chart_layout.
#' @param ... Passed to HTML printing.
#' @return x invisibly.
print.vi_chart_layout <- function(x,...) {print(vi_layout_widget(x),...);invisible(x)}
#' Save a chart or layout with local assets
#' @param x A VI chart, player, layout, board, tabs or sections.
#' @param file HTML or editable RDS output path; missing parents are created.
#' @param format auto chooses editable RDS for a .rds extension; otherwise HTML.
#' @param overwrite Explicitly replace an existing file.
#' @return file invisibly. Dependencies are saved alongside the HTML; keep them
#'   together for HTML reopening. RDS retains the editable object for vi_open().
.vi_pin_widget_id <- function(widget, source) {
  if (!inherits(widget, "htmlwidget")) return(widget)
  if (!is.null(widget$elementId) && nzchar(widget$elementId)) return(widget)
  raw <- serialize(.vi_resolution_strip(source), NULL, version = 3)
  widget$elementId <- paste0("htmlwidget-", substr(digest::digest(raw, algo = "sha256", serialize = FALSE), 1, 20))
  widget
}

vi_save <- function(x,file,format=c("auto","html","rds"),overwrite=FALSE) .vi_chart_try({
  if(inherits(x,"vi_theme_ref")) {
   .vi_hl_text(file,"file",FALSE);.vi_parameter_flag(overwrite,"overwrite")
   if(!identical(format,c("auto","html","rds"))&&!identical(format,"auto"))stop("VI_THEME: themes save as portable JSON",call.=FALSE)
   if(file.exists(file)&&!overwrite)stop("VI_SAVE: file exists; choose overwrite=TRUE",call.=FALSE)
   registry<-x$registry;registry$entries<-registry$entries[x$name]
   text<-vi_design_export(registry)
   writeLines(text,file,useBytes=TRUE);return(invisible(file))
  }
  .vi_hl_text(file,"file",FALSE);format<-match.arg(format)
  .vi_parameter_flag(overwrite,"overwrite")
  if(format=="auto")format<-if(grepl("\\.rds$",file,ignore.case=TRUE))"rds" else "html"
  if(file.exists(file)&&!overwrite)stop("VI_SAVE: file exists; choose overwrite=TRUE or another path",call.=FALSE)
  if(inherits(x,"vi_proxy"))x<-vi_snapshot(x)
  supported<-inherits(x,c("vi_visualization","vi_chart","vi_chart_layout","plotengine","vi_board","vi_tabs","vi_sections"))
  if(!supported)stop("VI_SAVE: requires a VI chart, player or display",call.=FALSE)
  parent<-dirname(file);if(!dir.exists(parent)&&!dir.create(parent,recursive=TRUE,showWarnings=FALSE))stop("VI_SAVE: cannot create output parent: ",parent,call.=FALSE)
  if(format=="rds") {
   # The derived option is a cache. The saved chart keeps data and the authored
   # specification; reopening resolves from those inputs.
   saveRDS(list(contract="plotengine.saved",version="1.0",visualization=.vi_resolution_strip(x)),file=file,version=3)
  } else if(inherits(x,"vi_chart_layout"))htmltools::save_html(.vi_pin_widget_id(vi_layout_widget(x), x),file=file)
  else if(inherits(x,"vi_board"))htmltools::save_html(.vi_pin_widget_id(vi_board_html(x), x),file=file)
  else if(inherits(x,"vi_tabs"))htmltools::save_html(.vi_pin_widget_id(vi_tabs_html(x), x),file=file)
  else if(inherits(x,"vi_sections"))htmltools::save_html(.vi_pin_widget_id(vi_sections_html(x), x),file=file)
  else {
   widget<-if(inherits(x,"plotengine"))x else vi_widget(x)
   htmlwidgets::saveWidget(.vi_pin_widget_id(widget, x),file=file,selfcontained=FALSE)
  }
  invisible(file)
})
#' Reopen a saved editable VI visualization
#' @param file An RDS file produced by vi_save(format="rds").
#' @return The same retained chart, player or display, ready for ordinary modification.
vi_open <- function(file) {
 .vi_hl_text(file,"file",FALSE)
 if(!file.exists(file)||dir.exists(file))stop("VI_OPEN: saved file not found; supply an editable RDS created with Save()",call.=FALSE)
 saved<-tryCatch(readRDS(file),error=function(e)stop("VI_OPEN: cannot read editable RDS; use Save(chart, 'chart.rds') for editable output. HTML exports are browser snapshots. Details: ",conditionMessage(e),call.=FALSE))
 if(!is.list(saved)||!identical(saved$contract,"plotengine.saved")||!identical(saved$version,"1.0"))stop("VI_OPEN: unsupported saved visualization",call.=FALSE)
 x<-.vi_resolution_restore(.vi_resolution_strip(saved$visualization))
 if(!inherits(x,c("vi_visualization","vi_chart","vi_chart_layout","plotengine","vi_board","vi_tabs","vi_sections")))stop("VI_OPEN: invalid visualization",call.=FALSE)
 x
}

# The saved file keeps authored state. Reopening rebuilds the derived option
# from that state so the chart can continue without a stale cache.
.vi_resolution_restore <- function(x) {
  if (!is.list(x) || is.data.frame(x)) return(x)
  if (inherits(x, "vi_visualization")) return(.vi_resolution_store(x))
  if (inherits(x, "vi_chart_layout") && is.list(x$plots)) {
    x$plots <- lapply(x$plots, .vi_resolution_restore)
    return(x)
  }
  for (nm in intersect(names(x), c("plots", "chart", "visualization", "frames", "widgets", "panels"))) {
    item <- x[[nm]]
    if (inherits(item, c("vi_visualization", "vi_chart_layout"))) {
      x[[nm]] <- .vi_resolution_restore(item)
    } else if (is.list(item) && !is.data.frame(item) && is.null(names(item))) {
      x[[nm]] <- lapply(item, function(el) {
        if (inherits(el, c("vi_visualization", "vi_chart_layout"))) .vi_resolution_restore(el) else el
      })
    }
  }
  x
}

# Drop derived renderer options before they can be treated as authored state.
.vi_resolution_strip <- function(x) {
  if (!is.list(x) || is.data.frame(x)) return(x)
  if (inherits(x, "vi_visualization")) {
    x$resolution <- NULL
    return(x)
  }
  if (inherits(x, "vi_chart_layout") && is.list(x$plots)) {
    x$plots <- lapply(x$plots, .vi_resolution_strip)
    return(x)
  }
  for (nm in intersect(names(x), c("plots", "chart", "visualization", "frames", "widgets", "panels"))) {
    item <- x[[nm]]
    if (inherits(item, c("vi_visualization", "vi_chart_layout"))) {
      x[[nm]] <- .vi_resolution_strip(item)
    } else if (is.list(item) && !is.data.frame(item) && is.null(names(item))) {
      x[[nm]] <- lapply(item, function(el) {
        if (inherits(el, c("vi_visualization", "vi_chart_layout"))) .vi_resolution_strip(el) else el
      })
    }
  }
  x
}
