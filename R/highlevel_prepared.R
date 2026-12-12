# Codex-owned prepared-data constructors. Dots validates/prepares; Grok renders.
.vi_plot_columns <- function(x, columns) {
  if (!is.character(columns) || !length(columns) || anyNA(columns) ||
      any(!nzchar(columns)) || anyDuplicated(columns) || any(!columns %in% names(x$data)))
    stop("Plot mappings require distinct existing primary-table columns.", call. = FALSE)
}
.vi_plot_validate_spec <- function(d, s) {
  .vi_hl_named(s, "specification")
  .vi_plot_columns(d, s$x); .vi_plot_columns(d, if(!is.null(s$composition))unique(s$y) else s$y)
  if (length(s$x) != 1L) stop("x must name one column.", call. = FALSE)
  if (!is.character(s$type) || length(s$type) != length(s$y) || anyNA(s$type) ||
      any(!s$type %in% c("line", "bar", "scatter", "effectScatter")))
    stop("Specification needs one supported type per y column.", call. = FALSE)
  .vi_hl_index(s$y_axis, "y_axis")
  retained<-s$retained_axis_count
  if(!is.null(retained)&&(!is.numeric(retained)||length(retained)!=1L||is.na(retained)||retained<1||retained!=floor(retained)||retained>10000))
    stop("Invalid retained native axis domain.",call.=FALSE)
  if (length(s$y_axis) != length(s$y) || max(s$y_axis) >= (if(is.null(retained))length(s$y) else retained) ||
      (is.null(retained)&&!identical(as.integer(sort(unique(s$y_axis))), seq.int(0L, max(s$y_axis)))))
    stop("Specification needs contiguous y_axis indexes, one per y.", call. = FALSE)
  if (!is.character(s$x_type) || length(s$x_type) != 1L || is.na(s$x_type) ||
      !s$x_type %in% c("category", "value", "time"))
    stop("x_type must be category, value or time.", call. = FALSE)
  v <- d$data[[s$x]]
  plain <- is.numeric(v) && is.null(attr(v,"class")) && is.null(dim(v))
  if (s$x_type == "value" && !plain)
    stop("VALUE_X_TYPE: value axes require plain numeric x; no parsing/coercion.", call. = FALSE)
  if (s$x_type == "time" && !(inherits(v,"Date") || inherits(v,"POSIXct") || plain))
    stop("TIME_X_TYPE: use Date/POSIXct or explicitly declared Unix epoch milliseconds; no character date parsing.", call. = FALSE)
  .vi_hl_named(s$options, "options"); .vi_hl_text(s$title, "title")
  invisible(s)
}
.vi_plot_unit <- function(x, column) {
  hits <- Filter(function(u) identical(u$ref$table, "data") &&
                   identical(u$ref$column, column), x$metadata$units)
  if (length(hits)) hits[[1L]]$unit else NULL
}
.vi_plot_caption <- function(x) {
  source <- x$metadata$source
  id <- if (is.list(source)) source$id else NULL
  state <- x$metadata$currentness
  if (is.null(state) && is.list(source)) state <- source$currentness
  valid_id <- is.character(id) && length(id)==1L && !is.na(id) && nzchar(id) && id!="unspecified"
  valid_state <- is.character(state) && length(state)==1L && !is.na(state) && nzchar(state) && state!="unknown"
  if (!is.null(state) && !is.character(state)) {state <- "inspect retained metadata"; valid_state <- TRUE}
  # Unknown metadata stays in the retained representation. A generated placeholder
  # is not scientific provenance and should not consume visible plot space.
  if (!valid_id && !valid_state) return(NULL)
  if (!valid_id) id <- "unspecified"
  if (!valid_state) state <- "unknown"
  paste0("Source: ", id, "; currentness: ", state)
}
#' Construct a chart from an admitted prepared-data envelope
#'
#' Retains one owned snapshot separately from native options. No
#' aggregation, grouping, fitting, sorting or scientific calculation is performed.
#' Multiple y columns compose multiple series; types and axis indexes are explicit.
#' Attached uncertainty on a mapped target refuses until its representation is
#' implemented. Axis assignment is the caller's explicit visualization intent;
#' analytical validity and unit compatibility belong upstream.
#' @param data A Dots vi_prepared_data object, schema0.1.0.
#' @param x One primary-table column.
#' @param y One or more distinct primary-table plain numeric columns.
#' @param type line,bar or scatter; one value or one per y column.
#' @param y_axis Native zero-based axis index per y column. Explicit indexes must
#'   form a contiguous domain starting at0. Defaults to one shared axis.
#' @param x_type category,value or time, explicitly chosen. Value requires plain
#'   numeric x; time accepts Date/POSIXct or numeric Unix epoch milliseconds with
#'   milliseconds by explicit axis choice. No character date parsing or coercion.
#' @param title Optional human-authored title.
#' @param options Distinct native root option fields.
#' @param controls Renderer controls, passed to vi_chart().
#' @return A vi_visualization with prepared and specification fields. Printing
#'   renders it; vi_widget() returns a widget. Neither confers scientific authority.
vi_plot <- function(data, x, y, type = "line", y_axis = NULL,
                    x_type = c("category", "value", "time"), title = NULL,
                    options = list(), controls = NULL) .vi_chart_try({
  retained <- .vi_chart_snapshot(data)
  .vi_plot_columns(retained, x); .vi_plot_columns(retained, y)
  if (length(x) != 1L) stop("x must name one column.", call. = FALSE)
  if (!is.character(type) || !length(type) || anyNA(type) ||
      any(!type %in% c("line", "bar", "scatter", "effectScatter")) || !length(type) %in% c(1L, length(y)))
    stop("type must be line/bar/scatter, one value or one per y column.", call. = FALSE)
  if (length(type) == 1L) type <- rep(type, length(y))
  if (is.null(y_axis)) y_axis <- rep(0L, length(y))
  .vi_hl_index(y_axis, "y_axis")
  if (length(y_axis) != length(y) || max(y_axis) >= length(y) || !identical(as.integer(sort(unique(y_axis))), seq.int(0L, max(y_axis))))
    stop("y_axis must map each y to contiguous native indexes starting at0.", call. = FALSE)
  .vi_hl_named(options, "options"); .vi_hl_text(title, "title")
  out <- structure(list(prepared = retained, specification = list(x=x, y=y,
    type=type, y_axis=y_axis, x_type=match.arg(x_type), title=title,
    options=options, controls=controls)), class=c("vi_visualization", "list"))
  vi_chart(vi_plot_option(out), controls)
  out
})
# Existing admitted option construction; no configuration engine is duplicated here.
.vi_plot_option_base <- function(x,palette=NULL) .vi_chart_try({
  if (!inherits(x, "vi_visualization")) stop("Requires vi_visualization.", call. = FALSE)
  d <- x$prepared; s <- x$specification
  .vi_chart_structure(d)
  if(identical(s$kind,"grouped")) return(.vi_present_option(.vi_grouped_option(d,s),s,d,palette))
  if(identical(s$kind,"family")) return(.vi_present_option(.vi_family_option(d,s),s,d,palette))
  if(identical(s$kind,"histogram")) return(.vi_present_option(.vi_histogram_option(d,s),s,d,palette))
  if(identical(s$kind,"uncertainty")) return(.vi_present_option(.vi_uncertainty_option(d,s),s,d,palette))
  if(!is.null(s$kind)&&!s$kind%in%c("cartesian","bars")) .vi_chart_stop("INVALID_CHART_KIND","kind","unsupported chart kind")
  .vi_single_series(d)
  .vi_plot_validate_spec(d,s)
  if(!is.null(s$required_shape)) .vi_known_shape(d,s$required_shape)
  for (y in s$y) {
    v <- d$data[[y]]
    if (!length(v)) stop("No rows to plot. Check the data filter.", call. = FALSE)
    if (all(is.na(v)))
      stop("Mapped y column '", y, "' has no observed values. Supply numeric observations.", call. = FALSE)
    if (!is.numeric(v) || !is.null(attr(v, "class")) || !is.null(dim(v)))
      stop("Mapped y columns must be plain numeric supplied values.", call. = FALSE)
  }
  for (u in d$metadata$uncertainty)
    if (identical(u$target$table, "data") && u$target$column %in% c(s$x, s$y) && !.vi_composition_covers(d,s,u))
      stop("UNSUPPORTED_UNCERTAINTY: this constructor cannot omit attached target intervals; retain the envelope and use a qualified adapter.", call. = FALSE)
  units <- lapply(s$y, function(y) .vi_plot_unit(d,y))
  axes <- lapply(seq.int(0L, if(is.null(s$retained_axis_count))max(s$y_axis) else s$retained_axis_count-1L), function(i) {
    at <- which(s$y_axis == i); us <- units[at]
    known <- Filter(Negate(is.null),us)
    unit <- if(length(known)==length(at)&&length(known)&&length(unique(unlist(known)))==1L)known[[1L]] else NULL
    label <- if(!length(at))NULL else paste0(paste(unique(s$y[at]), collapse=" / "), if (is.null(unit)) "" else paste0(" (",unit,")"))
    vi_axis_spec("value", name=label, position=if (i == 0L) "left" else "right",
      options=c(if(!length(at))list(show=FALSE) else list(),if (i > 1L) list(offset=60*(i-1L)) else list()))
  })
  series <- lapply(seq_along(s$y), function(i) vi_series_spec(s$type[[i]], name=s$y[[i]],
    y_axis=s$y_axis[[i]], encode=list(x=s$x, y=s$y[[i]])))
  x_unit <- .vi_plot_unit(d,s$x)
  x_label <- if (is.null(x_unit)) s$x else paste0(s$x," (",x_unit,")")
  option <- vi_cartesian_option(series, x_axis=vi_axis_spec(s$x_type, name=x_label,
    data=if(s$x_type=="category"&&is.factor(d$data[[s$x]]))unname(base::levels(d$data[[s$x]])) else NULL),
    y_axis=axes, title=s$title, options=s$options)
  # Supplied provenance/currentness stays visible; absent metadata has no placeholder.
  if (is.null(option$title)) option$title <- list(text="")
  caption <- .vi_plot_caption(d)
  # Keep the exact leaf: removing it permits R partial matching to subtextStyle.
  option$title$subtext <- if (is.null(caption)) "" else caption
  option$title$subtextStyle <- list(fontSize=11,lineHeight=15,fontWeight="500")
  option$legend$top <- 44
  if (is.null(option$grid)) option$grid <- list(top=72,bottom=40,left=28,right=24,containLabel=TRUE)
  if(identical(s$kind,"bars")) option <- .vi_bars_option(option,d,s)
  if(!is.null(s$diagnostic)) option <- .vi_diagnostic_option(option,d,s)
  if(!is.null(s$distribution)) {
    shape <- s$distribution
    if(!is.character(shape)||length(shape)!=1L||!shape%in%c("density","qq")||!identical(s$required_shape,shape)) .vi_chart_stop("INVALID_DISTRIBUTION","kind","requires the original supplied density/QQ shape")
    expected <- if(shape=="density")c("x","y","line") else c("theoretical","observed","scatter")
    if(!identical(s$x,expected[[1L]])||!identical(s$y,expected[[2L]])||!identical(s$type,expected[[3L]])||!identical(s$x_type,"value")||any(s$y_axis!=0L)) .vi_chart_stop("DISTRIBUTION_MAPPING","specification","supplied shape mappings cannot be relabeled or moved to other axes")
    .vi_single_series(d,s$group)
    option <- .vi_finish_option(option,d,paste("Supplied",s$distribution,"coordinates; method/reference retained, not inferred"))
  }
  option <- .vi_composition_option(option,d,s)
  option <- .vi_aesthetic_option(option,x)
  .vi_present_option(option,s,d,palette)
})
#' Render a retained prepared chart through the owned renderer
#' @param x A vi_visualization or vi_chart (including a process scene).
#' @param width,height Optional widget dimensions.
#' @param elementId Optional stable DOM id for live consumers or compositions.
#' @param transport auto uses efficient named column arrays for ordinary tables.
#'   To preserve existing callbacks expecting object rows, auto uses the legacy
#'   row representation when JavaScript callbacks are present. Explicit columns
#'   selects native array-valued callback data; rows requests legacy object rows.
#' @return A native htmlwidget. Keep x for its full scientific metadata; the
#'   exported widget/HTML alone is not the retained scientific result.
vi_widget <- function(x, width = NULL, height = NULL, transport = c("auto","columns","rows"),elementId=NULL) {
  if(inherits(x,"vi_chart"))return(vi_render(x,width=width,height=height,elementId=elementId))
  .vi_widget_option(x,vi_plot_option(x),width,height,transport,elementId)
}
# The live chart protocol sends x only, not htmlwidget dependencies or hooks.
# Use exactly the existing selection, table and control adapters; publication
# and native paint authority remain in the ordinary live bridge.
.vi_chart_message_payload <- function(x,option=NULL,transport="auto") {
  if(is.null(option))option<-vi_plot_option(x)
  option<-.vi_selection_option(option,x)
  payload<-.vi_chart_payload(x,option,transport)
  selection<-attr(option,"vi_selection_keys");attr(option,"vi_selection_keys")<-NULL
  # This internal payload is published only by .vi_live_wire, which admits
  # every callback and nonfinite leaf before sending. Do not repeat vi_chart's
  # full admission walk here; native controls still use their ordinary adapter.
  if(!is.null(payload))option<-vi_attach_payload(option,payload)
  option<-.vi_selection_dataset(option,selection)
  option<-.vi_aesthetic_dataset(option,x)
  list(option=option,controls=vi_controls_for_widget(x$specification$controls))
}

.vi_widget_option <- function(x,option,width=NULL,height=NULL,transport="auto",elementId=NULL,option_only=FALSE,mount_only=FALSE) {
  if(is.null(width))width<-x$display$width
  if(is.null(height))height<-x$display$height
  option <- .vi_selection_option(option,x)
  payload <- .vi_chart_payload(x,option,transport)
  selection<-attr(option,"vi_selection_keys");attr(option,"vi_selection_keys")<-NULL
  # vi_render owns option validation, coordinate packing, callback admission,
  # and the published callback inventory for both native and retained charts.
  native <- list(contract = "plotengine.chart", option = option,
                 controls = x$specification$controls, display = x$display)
  if (option_only || mount_only) {
    data <- .vi_render_wire(native,payload)$data
    data$option <- .vi_aesthetic_dataset(.vi_selection_dataset(data$option,selection),x)
    if (option_only) return(data$option)
    data <- .vi_wire_size(data,x$display)
    value <- list(option=data$option,controls=data$controls)
    if (!is.null(data$size)) value$size <- data$size
    value$metadata <- x$prepared$metadata
    return(value)
  }
  widget <- vi_render(native, payload, width = width, height = height, elementId = elementId)
  widget$x$option<-.vi_selection_dataset(widget$x$option,selection)
  widget$x$option<-.vi_aesthetic_dataset(widget$x$option,x)
  attr(widget$x,"vi_presentation_native")<-.vi_chart_presentation_intent(x)
  vi_live(widget,x$prepared$metadata)
}
#' Render a prepared chart when printed
#' @param x A vi_visualization.
#' @param ... Passed to the htmlwidget print method.
#' @return x invisibly, after printing its native widget.
print.vi_visualization <- function(x, ...) {
  print(vi_widget(x), ...)
  invisible(x)
}
