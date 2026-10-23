# Single-column `dimensions` must be a list. htmlwidgets unboxes a
# length-one character vector into a JSON string, and ECharts expects an array.

vi_table_to_dataset <- function(data, id) {
  frame <- as.data.frame(data, stringsAsFactors = FALSE)
  names_ <- names(frame)
  if (length(names_) < 1L || anyNA(names_) || any(!nzchar(names_)) ||
      anyDuplicated(names_) > 0L) {
    stop("Tabular payload columns must have unique non-empty names.", call. = FALSE)
  }
  for (name in names_) {
    if (is.factor(frame[[name]])) {
      frame[[name]] <- as.character(frame[[name]])
    }
  }
  row_count <- nrow(frame)
  rows <- vector("list", row_count)
  for (i in seq_len(row_count)) {
    row <- vector("list", length(names_))
    names(row) <- names_
    for (j in seq_along(names_)) {
      row[[j]] <- frame[[names_[[j]]]][[i]]
    }
    rows[[i]] <- row
  }
  dataset <- list(
    dimensions = as.list(names_),
    source = rows
  )
  if (!is.null(id)) {
    dataset[["id"]] <- id
  }
  dataset
}

vi_is_dataset_object <- function(x) {
  if (!is.list(x) || is.data.frame(x)) {
    return(FALSE)
  }
  !is.null(x[["source"]]) || !is.null(x[["transform"]]) || !is.null(x[["fromDatasetId"]])
}

vi_is_dataset_collection <- function(x) {
  # Child names are not dataset markers. A list is a collection when every
  # element is itself a dataset, including a child named `source`.
  if (!is.list(x) || is.data.frame(x) || length(x) < 1L) {
    return(FALSE)
  }
  all(vapply(x, vi_is_dataset_object, logical(1)))
}

vi_finish_dataset_id <- function(dataset, id) {
  if (is.null(id)) {
    return(dataset)
  }
  current <- dataset[["id"]]
  if (!is.null(current) && !identical(current, id)) {
    stop("payload$id does not match dataset$id. The renderer leaves both unchanged.", call. = FALSE)
  }
  if (is.null(current)) {
    dataset[["id"]] <- id
  }
  dataset
}

vi_prepare_dataset <- function(dataset, id) {
  if (is.data.frame(dataset)) {
    return(vi_table_to_dataset(dataset, id))
  }
  if (vi_is_dataset_collection(dataset)) {
    if (!is.null(id)) {
      stop(
        "payload$id applies to one dataset. A list of datasets keeps the id on each dataset.",
        call. = FALSE
      )
    }
    prepared <- lapply(unname(dataset), function(element) {
      vi_prepare_dataset(element, NULL)
    })
    return(unname(prepared))
  }
  if (vi_is_dataset_object(dataset)) {
    if (is.data.frame(dataset[["source"]])) {
      converted <- vi_table_to_dataset(dataset[["source"]], id = NULL)
      dataset[["source"]] <- converted[["source"]]
      if (is.null(dataset[["dimensions"]])) {
        dataset[["dimensions"]] <- converted[["dimensions"]]
      }
    }
    return(vi_finish_dataset_id(dataset, id))
  }
  stop(
    "`payload$dataset` must be a data.frame, a data.table, or an ECharts dataset list with `source`.",
    call. = FALSE
  )
}

vi_attach_payload <- function(option, payload) {
  if (!inherits(payload, "vi_payload")) {
    stop("`payload` must be the result of vi_payload().", call. = FALSE)
  }
  payload_dataset <- payload[["dataset"]]
  option_dataset <- option[["dataset"]]
  if (!is.null(option_dataset) && !is.null(payload_dataset)) {
    stop(
      "Both option$dataset and payload$dataset are set. Refusing to merge or overwrite.",
      call. = FALSE
    )
  }
  if (is.null(payload_dataset)) {
    return(option)
  }
  out <- option
  out[["dataset"]] <- vi_prepare_dataset(payload_dataset, payload[["id"]])
  out
}
