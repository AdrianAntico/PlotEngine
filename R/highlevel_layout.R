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
#' @export
vi_layout <- function(plots,ncol=2L,height=420) .vi_chart_try({
  if(!is.list(plots)||!length(plots)||!all(vapply(plots,inherits,logical(1),"vi_visualization")))
    .vi_chart_stop("INVALID_LAYOUT","plots","supply a nonempty list of retained visualizations")
  retained <- lapply(plots,function(p){vi_plot_option(p);p$prepared <- vi_prepare_data(p$prepared$data,p$prepared$metadata,p$prepared$tables);p})
  out <- structure(list(plots=retained,ncol=ncol,height=height),class=c("vi_chart_layout","list"))
  .vi_layout_validate(out);out
})
#' Render every child of a retained chart layout
#' @param x A vi_chart_layout.
#' @return Browsable HTML tags with native child widgets. Any child refusal stops
#'   the entire layout; failed charts are not replaced with empty success output.
#' @export
vi_layout_widget <- function(x) .vi_chart_try({
  .vi_layout_validate(x)
  panels <- lapply(x$plots,function(p) {
    context <- vi_plot_option(p)$title$subtext
    htmltools::tags$section(style="min-width:0;",vi_widget(p,width="100%",height=x$height),
      htmltools::tags$p(class="vi-chart-context",style="font:12px system-ui,sans-serif;white-space:pre-wrap;overflow-wrap:anywhere;margin:0 8px 12px;",context))
  })
  htmltools::browsable(htmltools::tagList(
    htmltools::tags$style(".vi-chart-grid{display:grid;gap:16px;grid-template-columns:repeat(var(--vi-columns),minmax(0,1fr));}@media(max-width:760px){.vi-chart-grid{grid-template-columns:minmax(0,1fr);}}"),
    htmltools::tags$div(class="vi-chart-grid",style=paste0("--vi-columns:",x$ncol,";"),panels)))
})
#' Print an independent chart layout
#' @param x A vi_chart_layout.
#' @param ... Passed to HTML printing.
#' @return x invisibly.
#' @export
print.vi_chart_layout <- function(x,...) {print(vi_layout_widget(x),...);invisible(x)}
#' Save a chart or layout with local assets
#' @param x Retained vi_visualization or vi_chart_layout; revalidated before export.
#' @param file HTML output path.
#' @return file invisibly. Dependencies are saved alongside the HTML; keep them
#'   together for offline reopening. Retain saveRDS(x) separately for full metadata.
#' @export
vi_save <- function(x,file) .vi_chart_try({
  .vi_hl_text(file,"file",FALSE)
  if(inherits(x,"vi_chart_layout"))htmltools::save_html(vi_layout_widget(x),file=file)
  else if(inherits(x,"vi_visualization"))htmlwidgets::saveWidget(vi_widget(x),file=file,selfcontained=FALSE)
  else .vi_chart_stop("INVALID_EXPORT","x","requires a retained visualization or chart layout")
  invisible(file)
})
