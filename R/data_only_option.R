# Supplied endpoints on ordinary series data. No formatter and no renderItem.
# Forest remains the custom-painter interval. This function does not estimate.

.vi_data_only_stop <- function(message) stop(message, call. = FALSE)

.vi_data_only_column <- function(data, name, what) {
  if (!is.character(name) || length(name) != 1L || !nzchar(name) || anyNA(name))
    .vi_data_only_stop(paste0("VI_DATA_ONLY: ", what, " requires a column name"))
  if (!name %in% names(data))
    .vi_data_only_stop(paste0("VI_DATA_ONLY: missing column ", name))
  data[[name]]
}

.vi_data_only_number <- function(value, what) {
  if (length(value) != 1L || is.logical(value) || !is.numeric(value))
    .vi_data_only_stop(paste0("VI_DATA_ONLY: ", what, " must be a number or null"))
  if (is.nan(value) || !is.finite(value) && !is.na(value))
    .vi_data_only_stop("VI_NONFINITE: NaN/Infinity cannot be transported losslessly; supply explicit nulls")
  if (is.na(value)) return(NA_real_)
  value
}

.vi_data_only_label <- function(value) {
  if (length(value) != 1L || is.logical(value) || is.na(value))
    .vi_data_only_stop("VI_DATA_ONLY: each interval needs a text or numeric label")
  if (is.numeric(value) && !is.finite(value))
    .vi_data_only_stop("VI_NONFINITE: NaN/Infinity cannot be transported losslessly; supply explicit nulls")
  as.character(value)
}

#' Native option for supplied intervals or diagnostic coordinates.
#'
#' The returned list has no formatter and no renderItem. A missing interval
#' endpoint is omitted. Calibration and ROC coordinates must be inside 0 to 1.
#' @param data A data.frame of supplied values.
#' @param kind interval, residuals, calibration, or roc.
#' @param reference A supplied interval reference, or NULL.
#' @return A native ECharts option list.
#' @export
data_only_option <- function(data, kind = "interval", label = NULL, estimate = NULL,
                             lower = NULL, upper = NULL, x = NULL, y = NULL,
                             reference = NULL, title = NULL) {
  kinds <- c("interval", "residuals", "calibration", "roc")
  if (!is.character(kind) || length(kind) != 1L || !kind %in% kinds)
    .vi_data_only_stop("VI_DATA_ONLY: kind must be interval, residuals, calibration, or roc")
  if (!is.data.frame(data))
    .vi_data_only_stop("VI_DATA_ONLY: supply a data.frame")
  if (!identical(kind, "interval") && !is.null(reference))
    .vi_data_only_stop("VI_DATA_ONLY: a reference is only drawn for a supplied interval")
  if (!is.null(reference)) {
    reference <- .vi_data_only_number(reference, "reference")
    if (is.na(reference))
      .vi_data_only_stop("VI_DATA_ONLY: reference must be a number")
  }
  if (!is.null(title) && (!is.character(title) || length(title) != 1L || is.na(title)))
    .vi_data_only_stop("VI_DATA_ONLY: title must be text")
  if (identical(kind, "interval")) {
    labels <- vapply(seq_len(nrow(data)), function(i) {
      .vi_data_only_label(.vi_data_only_column(data, label, "label")[[i]])
    }, character(1))
    if (anyDuplicated(labels))
      .vi_data_only_stop("VI_DATA_ONLY: duplicate labels would stack distinct intervals")
    estimates <- .vi_data_only_column(data, estimate, "estimate")
    lowers <- .vi_data_only_column(data, lower, "lower")
    uppers <- .vi_data_only_column(data, upper, "upper")
    segments <- list()
    points <- list()
    extent <- numeric()
    for (i in seq_along(labels)) {
      lo <- .vi_data_only_number(lowers[[i]], "lower")
      hi <- .vi_data_only_number(uppers[[i]], "upper")
      est <- .vi_data_only_number(estimates[[i]], "estimate")
      if (!is.na(lo) && !is.na(hi)) {
        segments[[length(segments) + 1L]] <- list(coords = list(list(lo, labels[[i]]), list(hi, labels[[i]])))
        extent <- c(extent,lo,hi)
      }
      if (!is.na(est)) {
        points[[length(points) + 1L]] <- list(est, labels[[i]])
        extent <- c(extent,est)
      }
    }
    if (!is.null(reference)) extent <- c(extent,reference)
    axis <- list(type="value")
    if(length(extent)) {axis$min<-min(extent);axis$max<-max(extent)}
    option <- list(
      grid = list(left = 100, right = 40, bottom = 48, top = 72, containLabel = TRUE),
      legend = list(show = TRUE, top = 32),
      xAxis = list(axis),
      yAxis = list(list(type = "category", data = labels)),
      tooltip = list(trigger = "item"),
      series = list(
        list(id = "vi:supplied-interval", name = "Supplied interval", type = "lines",
             coordinateSystem = "cartesian2d", symbol = "none", polyline = FALSE,
             data = segments, lineStyle = list(width = 2, color = "#2563eb", curveness = 0)),
        list(id = "vi:supplied-estimate", name = "Supplied estimate", type = "scatter",
             data = points, symbolSize = 8, itemStyle = list(color = "#2563eb"))
      )
    )
    if (!is.null(reference)) {
      option$series[[length(option$series) + 1L]] <- list(
        id = "vi:supplied-reference", name = "Supplied reference", type = "line", data = list(),
        markLine = list(silent = TRUE, symbol = "none", label = list(show = FALSE),
                        data = list(list(xAxis = reference)),
                        lineStyle = list(type = "dashed", color = "#64748b"))
      )
    }
  } else {
    xs <- .vi_data_only_column(data, x, "x")
    ys <- .vi_data_only_column(data, y, "y")
    if (length(xs) != length(ys))
      .vi_data_only_stop("VI_DATA_ONLY: diagnostic coordinates must both be numbers")
    pairs <- vector("list", length(xs))
    for (i in seq_along(xs)) {
      vx <- .vi_data_only_number(xs[[i]], "x")
      vy <- .vi_data_only_number(ys[[i]], "y")
      if (is.na(vx) || is.na(vy))
        .vi_data_only_stop("VI_DATA_ONLY: diagnostic coordinates must both be numbers")
      if (kind %in% c("calibration", "roc") && (vx < 0 || vx > 1 || vy < 0 || vy > 1))
        .vi_data_only_stop(paste0("VI_DATA_ONLY: ", kind, " coordinates must be inside 0 to 1"))
      pairs[[i]] <- list(vx, vy)
    }
    option <- list(
      grid = list(left = 70, right = 40, bottom = 48, top = 72, containLabel = TRUE),
      legend = list(show = TRUE, top = 32),
      xAxis = list(list(type = "value")),
      yAxis = list(list(type = "value")),
      tooltip = list(trigger = "item"),
      series = list(list(
        id = "vi:supplied-diagnostic", name = paste("Supplied", kind), type = "scatter",
        data = pairs, symbolSize = 8, itemStyle = list(color = "#2563eb")
      ))
    )
  }
  if (!is.null(title) && nzchar(title)) option$title <- list(text = title)
  option
}
