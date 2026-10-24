# Supplied process scene. Positions and relationships are the caller's.
# The painters are registered custom series. This file does not lay out a
# graph, interpret source, or estimate a state.

.vi_scene_default_style <- function() {
  list(
    background = "#f7f8fa",
    node_fill = "#1f4e79",
    node_stroke = "#0e2a43",
    node_radius = 6,
    label_color = "#f8fafc",
    edge_color = "#64748b",
    edge_width = 1.5,
    group_fill = "rgba(31,78,121,0.08)",
    group_stroke = "rgba(31,78,121,0.28)",
    group_label = "#1e3a5f",
    note_color = "#334155",
    group_pad = 4,
    node_width = 16,
    node_height = 10
  )
}

.vi_scene_style <- function(style) {
  base <- .vi_scene_default_style()
  if (is.null(style)) {
    return(base)
  }
  if (!is.list(style) || is.data.frame(style) || is.null(names(style)) ||
      any(!nzchar(names(style)))) {
    stop("`style` must be a named list or NULL.", call. = FALSE)
  }
  unknown <- setdiff(names(style), names(base))
  if (length(unknown)) {
    stop(sprintf("`style` has %s.", paste(unknown, collapse = ", ")), call. = FALSE)
  }
  numeric_fields <- c("node_radius", "edge_width", "group_pad", "node_width", "node_height")
  for (nm in names(style)) {
    value <- style[[nm]]
    if (nm %in% numeric_fields) {
      if (!is.numeric(value) || length(value) != 1L || is.na(value) ||
          !is.finite(value) || value < 0) {
        stop(sprintf("`style$%s` must be a nonnegative finite number.", nm), call. = FALSE)
      }
      if (nm %in% c("node_width", "node_height") && value <= 0) {
        stop(sprintf("`style$%s` must be a positive number.", nm), call. = FALSE)
      }
      base[[nm]] <- as.numeric(value)
    } else if (!is.character(value) || length(value) != 1L || is.na(value) || !nzchar(value)) {
      stop(sprintf("`style$%s` must be a non-empty string.", nm), call. = FALSE)
    } else {
      base[[nm]] <- value
    }
  }
  base
}

.vi_scene_rows <- function(x, name) {
  if (is.null(x)) {
    return(list())
  }
  if (is.data.frame(x)) {
    if (any(vapply(x, is.list, logical(1)))) {
      stop(sprintf("`%s` columns must be atomic.", name), call. = FALSE)
    }
    if (!nrow(x)) {
      return(list())
    }
    rows <- vector("list", nrow(x))
    for (i in seq_len(nrow(x))) {
      row <- as.list(x[i, , drop = FALSE])
      for (nm in names(row)) {
        if (is.factor(row[[nm]])) {
          row[[nm]] <- as.character(row[[nm]])
        }
      }
      rows[[i]] <- row
    }
    return(rows)
  }
  if (!is.list(x)) {
    stop(sprintf("`%s` must be a data frame, a list of records, or NULL.", name), call. = FALSE)
  }
  if (!length(x)) {
    return(list())
  }
  x <- unname(x)
  for (item in x) {
    if (!is.list(item) || is.data.frame(item)) {
      stop(sprintf("`%s` must be a list of records.", name), call. = FALSE)
    }
  }
  x
}

.vi_scene_text <- function(row, field, label, required) {
  value <- row[[field]]
  if (is.null(value)) {
    if (required) {
      stop(sprintf("`%s` is required.", label), call. = FALSE)
    }
    return(NULL)
  }
  if (is.factor(value)) {
    value <- as.character(value)
  }
  if (is.numeric(value) && length(value) == 1L && !is.na(value) && is.finite(value)) {
    value <- as.character(value)
  }
  if (!is.character(value) || length(value) != 1L || is.na(value) || !nzchar(value)) {
    stop(sprintf("`%s` must be a non-empty string.", label), call. = FALSE)
  }
  value
}

.vi_scene_number <- function(row, field, label, required, default = NULL) {
  value <- row[[field]]
  if (is.null(value)) {
    if (required) {
      stop(sprintf("`%s` is required.", label), call. = FALSE)
    }
    return(default)
  }
  if (!is.numeric(value) || length(value) != 1L || is.na(value) || !is.finite(value)) {
    stop(sprintf("`%s` must be one finite number.", label), call. = FALSE)
  }
  as.numeric(value)
}

.vi_scene_unique <- function(ids, label) {
  if (anyDuplicated(ids)) {
    stop(sprintf("`%s` names an id more than once.", label), call. = FALSE)
  }
  ids
}

.vi_scene_labeled <- function(numbers, label) {
  c(as.list(as.numeric(numbers)), list(as.character(label)))
}

.vi_scene_box_dimensions <- function() {
  list(
    list(name = "x", type = "float"),
    list(name = "y", type = "float"),
    list(name = "width", type = "float"),
    list(name = "height", type = "float"),
    list(name = "label", type = "ordinal")
  )
}

.vi_scene_boundary <- function(sx, sy, tx, ty, half_width, half_height) {
  dx <- tx - sx
  dy <- ty - sy
  if (dx == 0 && dy == 0) {
    return(c(sx, sy))
  }
  x_scale <- if (dx == 0) Inf else half_width / abs(dx)
  y_scale <- if (dy == 0) Inf else half_height / abs(dy)
  scale <- min(x_scale, y_scale)
  if (!is.finite(scale) || scale > 1) {
    return(c(sx, sy))
  }
  c(sx + dx * scale, sy + dy * scale)
}

.vi_scene_limits <- function(low, high, floor_pad) {
  span <- high - low
  pad <- if (span == 0) floor_pad else max(span * 0.08, floor_pad * 0.25)
  if (!is.finite(pad) || pad <= 0) {
    pad <- 1
  }
  c(low - pad, high + pad)
}

.vi_scene_range <- function(value, name) {
  if (is.null(value)) {
    return(NULL)
  }
  if (!is.numeric(value) || length(value) != 2L || anyNA(value) ||
      any(!is.finite(value)) || value[[1]] >= value[[2]]) {
    stop(sprintf("`%s` must be two finite numbers, low then high.", name), call. = FALSE)
  }
  as.numeric(value)
}

.vi_scene_painters <- function() {
  list(
    list(
      name = "vi.scene.node",
      render = htmlwidgets::JS(
        "function(params, api) { var x = api.value(0), y = api.value(1), w = api.value(2), h = api.value(3); var center = api.coord([x, y]); var edge = api.coord([x + w / 2, y + h / 2]); var width = Math.abs(edge[0] - center[0]) * 2; var height = Math.abs(edge[1] - center[1]) * 2; var payload = params.itemPayload || {}; var style = api.style(); if (!style.fill) style.fill = payload.fill; if (!style.stroke) style.stroke = payload.stroke; style.lineWidth = 1; var label = api.ordinalRawValue(4) || ''; return {type:'rect', shape:{x:center[0] - width / 2, y:center[1] - height / 2, width:width, height:height, r:payload.radius || 0}, style:style, textContent:{type:'text', style:{text:label, fill:payload.label || '#f8fafc', font:'12px sans-serif'}}, textConfig:{position:'inside'}}; }"
      )
    ),
    list(
      name = "vi.scene.edge",
      render = htmlwidgets::JS(
        "function(params, api) { var a = api.coord([api.value(0), api.value(1)]); var b = api.coord([api.value(2), api.value(3)]); var payload = params.itemPayload || {}; var style = api.style(); return {type:'line', shape:{x1:a[0], y1:a[1], x2:b[0], y2:b[1]}, style:{stroke:style.fill || style.stroke || payload.color || '#64748b', lineWidth:api.value(4), fill:null}}; }"
      )
    ),
    list(
      name = "vi.scene.group",
      render = htmlwidgets::JS(
        "function(params, api) { var x = api.value(0), y = api.value(1), w = api.value(2), h = api.value(3); var center = api.coord([x, y]); var edge = api.coord([x + w / 2, y + h / 2]); var width = Math.abs(edge[0] - center[0]) * 2; var height = Math.abs(edge[1] - center[1]) * 2; var payload = params.itemPayload || {}; var style = api.style(); if (!style.fill) style.fill = payload.fill; if (!style.stroke) style.stroke = payload.stroke; style.lineWidth = 1; var label = api.ordinalRawValue(4) || ''; return {type:'rect', shape:{x:center[0] - width / 2, y:center[1] - height / 2, width:width, height:height, r:8}, style:style, textContent:{type:'text', style:{text:label, fill:payload.label || '#1e3a5f', font:'12px sans-serif'}}, textConfig:{position:'top'}}; }"
      )
    ),
    list(
      name = "vi.scene.note",
      render = htmlwidgets::JS(
        "function(params, api) { var p = api.coord([api.value(0), api.value(1)]); var payload = params.itemPayload || {}; var style = api.style(); var text = api.ordinalRawValue(2) || ''; return {type:'text', x:p[0], y:p[1], style:{text:text, fill:style.fill || payload.color || '#334155', font:'12px sans-serif', align:'left', verticalAlign:'bottom'}}; }"
      )
    )
  )
}

#' Render a supplied process scene.
#'
#' Nodes, relationships, groups, and annotations are already positioned.
#' \code{x} and \code{y} are centers in the supplied coordinate system.
#' \code{width} and \code{height} use that same system. An edge is a straight
#' segment between the rectangle boundaries of its source and target. A group
#' box is the padded bounds of its member nodes, or the box supplied on that
#' group. The result is a \code{vi_chart} whose custom series are registered
#' by name. Visible text is an ordinal dimension on each item's value, which
#' the painter reads with the custom-series ordinal accessor. A later chart
#' with the same ids replaces the scene on the current
#' instance when \code{transition} is \code{TRUE}, and a caller-supplied
#' \code{universalTransition} runs. This function does not place nodes, parse
#' source text, or invent a missing entity.
#'
#' @param nodes A data frame or a list of records with \code{id}, \code{x},
#'   and \code{y}. Optional fields are \code{label}, \code{width},
#'   \code{height}, \code{group}, \code{fill}, and \code{stroke}.
#' @param edges A data frame or list of records with \code{id}, \code{source},
#'   and \code{target}, or \code{NULL}. Optional \code{color} and \code{width}.
#' @param groups A data frame or list of records with \code{id}, or
#'   \code{NULL}. Optional \code{label}, \code{pad}, and a box whose
#'   \code{x} and \code{y} are the center and whose \code{width} and
#'   \code{height} use the same system as a node. A node \code{group}
#'   that is not listed still draws a box.
#' @param annotations A data frame or list of records with \code{id},
#'   \code{text}, \code{x}, and \code{y}, or \code{NULL}. Optional \code{color}.
#' @param x_range,y_range Two finite numbers, low then high, or \code{NULL}
#'   to pad the supplied geometry.
#' @param style Named presentation overrides. Unknown names are refused.
#' @param title Optional chart title.
#' @param transition When \code{TRUE}, the chart updates with
#'   \code{update = "reset"} and \code{universalTransition}. When
#'   \code{FALSE}, the same reset runs with animation off.
#' @return A \code{vi_chart} of contract version \code{"0.1.1"}.
#' @export
vi_scene <- function(nodes, edges = NULL, groups = NULL, annotations = NULL,
                     x_range = NULL, y_range = NULL, style = NULL, title = NULL,
                     transition = TRUE) {
  if (!is.logical(transition) || length(transition) != 1L || is.na(transition)) {
    stop("`transition` must be TRUE or FALSE.", call. = FALSE)
  }
  if (!is.null(title) && (!is.character(title) || length(title) != 1L ||
      is.na(title) || !nzchar(title))) {
    stop("`title` must be a non-empty string or NULL.", call. = FALSE)
  }
  style <- .vi_scene_style(style)
  x_range <- .vi_scene_range(x_range, "x_range")
  y_range <- .vi_scene_range(y_range, "y_range")
  node_rows <- .vi_scene_rows(nodes, "nodes")
  if (!length(node_rows)) {
    stop("`nodes` must contain at least one node.", call. = FALSE)
  }
  edge_rows <- .vi_scene_rows(edges, "edges")
  group_rows <- .vi_scene_rows(groups, "groups")
  note_rows <- .vi_scene_rows(annotations, "annotations")

  prepared <- vector("list", length(node_rows))
  node_ids <- character(length(node_rows))
  for (i in seq_along(node_rows)) {
    row <- node_rows[[i]]
    node_id <- .vi_scene_text(row, "id", sprintf("nodes[[%d]]$id", i), TRUE)
    label <- .vi_scene_text(row, "label", sprintf("nodes[[%d]]$label", i), FALSE)
    if (is.null(label)) {
      label <- node_id
    }
    x <- .vi_scene_number(row, "x", sprintf("nodes[[%d]]$x", i), TRUE)
    y <- .vi_scene_number(row, "y", sprintf("nodes[[%d]]$y", i), TRUE)
    width <- .vi_scene_number(row, "width", sprintf("nodes[[%d]]$width", i), FALSE, style$node_width)
    height <- .vi_scene_number(row, "height", sprintf("nodes[[%d]]$height", i), FALSE, style$node_height)
    if (width <= 0 || height <= 0) {
      stop(sprintf("`nodes[[%d]]` width and height must be positive.", i), call. = FALSE)
    }
    group <- .vi_scene_text(row, "group", sprintf("nodes[[%d]]$group", i), FALSE)
    fill <- .vi_scene_text(row, "fill", sprintf("nodes[[%d]]$fill", i), FALSE)
    stroke <- .vi_scene_text(row, "stroke", sprintf("nodes[[%d]]$stroke", i), FALSE)
    if (is.null(fill)) {
      fill <- style$node_fill
    }
    if (is.null(stroke)) {
      stroke <- style$node_stroke
    }
    node_ids[[i]] <- node_id
    prepared[[i]] <- list(
      id = node_id,
      name = label,
      x = x,
      y = y,
      width = width,
      height = height,
      group = group,
      value = .vi_scene_labeled(c(x, y, width, height), label),
      itemStyle = list(color = fill, borderColor = stroke)
    )
  }
  .vi_scene_unique(node_ids, "nodes")

  group_meta <- list()
  for (i in seq_along(group_rows)) {
    row <- group_rows[[i]]
    group_id <- .vi_scene_text(row, "id", sprintf("groups[[%d]]$id", i), TRUE)
    if (!is.null(group_meta[[group_id]])) {
      stop("`groups` names an id more than once.", call. = FALSE)
    }
    label <- .vi_scene_text(row, "label", sprintf("groups[[%d]]$label", i), FALSE)
    pad <- .vi_scene_number(row, "pad", sprintf("groups[[%d]]$pad", i), FALSE, style$group_pad)
    if (pad < 0) {
      stop(sprintf("`groups[[%d]]$pad` must be nonnegative.", i), call. = FALSE)
    }
    box_x <- .vi_scene_number(row, "x", sprintf("groups[[%d]]$x", i), FALSE)
    box_y <- .vi_scene_number(row, "y", sprintf("groups[[%d]]$y", i), FALSE)
    box_w <- .vi_scene_number(row, "width", sprintf("groups[[%d]]$width", i), FALSE)
    box_h <- .vi_scene_number(row, "height", sprintf("groups[[%d]]$height", i), FALSE)
    supplied_box <- c(!is.null(box_x), !is.null(box_y), !is.null(box_w), !is.null(box_h))
    if (any(supplied_box) && !all(supplied_box)) {
      stop(sprintf("`groups[[%d]]` box needs x, y, width, and height.", i), call. = FALSE)
    }
    if (all(supplied_box) && (box_w <= 0 || box_h <= 0)) {
      stop(sprintf("`groups[[%d]]` width and height must be positive.", i), call. = FALSE)
    }
    group_meta[[group_id]] <- list(
      id = group_id,
      label = if (is.null(label)) group_id else label,
      pad = pad,
      box = if (all(supplied_box)) c(box_x, box_y, box_w, box_h) else NULL
    )
  }
  for (node in prepared) {
    if (is.null(node$group)) {
      next
    }
    if (is.null(group_meta[[node$group]])) {
      group_meta[[node$group]] <- list(
        id = node$group,
        label = node$group,
        pad = style$group_pad,
        box = NULL
      )
    }
  }

  group_data <- list()
  for (group in group_meta) {
    if (!is.null(group$box)) {
      value <- group$box
    } else {
      members <- prepared[vapply(prepared, function(node) identical(node$group, group$id), logical(1))]
      if (!length(members)) {
        stop(sprintf("`groups` id \"%s\" has no nodes and no box.", group$id), call. = FALSE)
      }
      left <- min(vapply(members, function(node) node$x - node$width / 2, numeric(1))) - group$pad
      right <- max(vapply(members, function(node) node$x + node$width / 2, numeric(1))) + group$pad
      bottom <- min(vapply(members, function(node) node$y - node$height / 2, numeric(1))) - group$pad
      top <- max(vapply(members, function(node) node$y + node$height / 2, numeric(1))) + group$pad
      value <- c((left + right) / 2, (bottom + top) / 2, right - left, top - bottom)
    }
    group_data[[length(group_data) + 1L]] <- list(
      id = group$id,
      name = group$label,
      value = .vi_scene_labeled(value, group$label),
      itemStyle = list(color = style$group_fill, borderColor = style$group_stroke)
    )
  }

  edge_data <- vector("list", length(edge_rows))
  edge_ids <- character(length(edge_rows))
  node_by_id <- prepared
  names(node_by_id) <- node_ids
  for (i in seq_along(edge_rows)) {
    row <- edge_rows[[i]]
    edge_id <- .vi_scene_text(row, "id", sprintf("edges[[%d]]$id", i), TRUE)
    source <- .vi_scene_text(row, "source", sprintf("edges[[%d]]$source", i), TRUE)
    target <- .vi_scene_text(row, "target", sprintf("edges[[%d]]$target", i), TRUE)
    if (identical(source, target)) {
      stop(sprintf("`edges[[%d]]` must join two different nodes.", i), call. = FALSE)
    }
    if (is.null(node_by_id[[source]]) || is.null(node_by_id[[target]])) {
      stop(sprintf("`edges[[%d]]` source and target must be node ids.", i), call. = FALSE)
    }
    color <- .vi_scene_text(row, "color", sprintf("edges[[%d]]$color", i), FALSE)
    width <- .vi_scene_number(row, "width", sprintf("edges[[%d]]$width", i), FALSE, style$edge_width)
    if (width < 0) {
      stop(sprintf("`edges[[%d]]$width` must be nonnegative.", i), call. = FALSE)
    }
    if (is.null(color)) {
      color <- style$edge_color
    }
    from <- node_by_id[[source]]
    to <- node_by_id[[target]]
    start <- .vi_scene_boundary(
      from$x, from$y, to$x, to$y, from$width / 2, from$height / 2
    )
    end <- .vi_scene_boundary(
      to$x, to$y, from$x, from$y, to$width / 2, to$height / 2
    )
    edge_ids[[i]] <- edge_id
    edge_data[[i]] <- list(
      id = edge_id,
      name = edge_id,
      source = source,
      target = target,
      value = c(start[[1]], start[[2]], end[[1]], end[[2]], width),
      itemStyle = list(color = color)
    )
  }
  .vi_scene_unique(edge_ids, "edges")

  note_data <- vector("list", length(note_rows))
  note_ids <- character(length(note_rows))
  for (i in seq_along(note_rows)) {
    row <- note_rows[[i]]
    note_id <- .vi_scene_text(row, "id", sprintf("annotations[[%d]]$id", i), TRUE)
    text <- .vi_scene_text(row, "text", sprintf("annotations[[%d]]$text", i), TRUE)
    x <- .vi_scene_number(row, "x", sprintf("annotations[[%d]]$x", i), TRUE)
    y <- .vi_scene_number(row, "y", sprintf("annotations[[%d]]$y", i), TRUE)
    color <- .vi_scene_text(row, "color", sprintf("annotations[[%d]]$color", i), FALSE)
    if (is.null(color)) {
      color <- style$note_color
    }
    note_ids[[i]] <- note_id
    note_data[[i]] <- list(
      id = note_id,
      name = text,
      value = .vi_scene_labeled(c(x, y), text),
      itemStyle = list(color = color)
    )
  }
  .vi_scene_unique(note_ids, "annotations")

  if (is.null(x_range) || is.null(y_range)) {
    xs <- unlist(lapply(prepared, function(node) c(node$x - node$width / 2, node$x + node$width / 2)))
    ys <- unlist(lapply(prepared, function(node) c(node$y - node$height / 2, node$y + node$height / 2)))
    if (length(group_data)) {
      xs <- c(xs, unlist(lapply(group_data, function(group) {
        c(group$value[[1]] - group$value[[3]] / 2, group$value[[1]] + group$value[[3]] / 2)
      })))
      ys <- c(ys, unlist(lapply(group_data, function(group) {
        c(group$value[[2]] - group$value[[4]] / 2, group$value[[2]] + group$value[[4]] / 2)
      })))
    }
    if (length(note_data)) {
      xs <- c(xs, vapply(note_data, function(note) note$value[[1]], numeric(1)))
      ys <- c(ys, vapply(note_data, function(note) note$value[[2]], numeric(1)))
    }
    floor_pad <- max(style$node_width, style$node_height, 1)
    if (is.null(x_range)) {
      x_range <- .vi_scene_limits(min(xs), max(xs), floor_pad)
    }
    if (is.null(y_range)) {
      y_range <- .vi_scene_limits(min(ys), max(ys), floor_pad)
    }
  }

  node_payload <- list(
    fill = style$node_fill,
    stroke = style$node_stroke,
    label = style$label_color,
    radius = style$node_radius
  )
  series <- list(
    .vi_scene_series(
      "vi-scene-nodes", "Nodes", "vi.scene.node", node_payload,
      lapply(prepared, function(node) {
        list(id = node$id, name = node$name, value = node$value, itemStyle = node$itemStyle)
      }),
      3, transition, FALSE, .vi_scene_box_dimensions()
    )
  )
  if (length(edge_data)) {
    series <- c(list(.vi_scene_series(
      "vi-scene-edges", "Relationships", "vi.scene.edge",
      list(color = style$edge_color, width = style$edge_width),
      edge_data, 2, transition, FALSE, NULL
    )), series)
  }
  if (length(group_data)) {
    series <- c(list(.vi_scene_series(
      "vi-scene-groups", "Groups", "vi.scene.group",
      list(fill = style$group_fill, stroke = style$group_stroke, label = style$group_label),
      group_data, 1, transition, TRUE, .vi_scene_box_dimensions()
    )), series)
  }
  if (length(note_data)) {
    series <- c(series, list(.vi_scene_series(
      "vi-scene-notes", "Notes", "vi.scene.note",
      list(color = style$note_color),
      note_data, 4, transition, FALSE, list(
        list(name = "x", type = "float"),
        list(name = "y", type = "float"),
        list(name = "text", type = "ordinal")
      )
    )))
  }
  option <- list(
    backgroundColor = style$background,
    animation = isTRUE(transition),
    tooltip = list(trigger = "item"),
    grid = list(left = 24, right = 24, top = if (is.null(title)) 24 else 48, bottom = 24),
    xAxis = list(type = "value", min = x_range[[1]], max = x_range[[2]], show = FALSE),
    yAxis = list(type = "value", min = y_range[[1]], max = y_range[[2]], show = FALSE),
    series = series
  )
  if (!is.null(title)) {
    option$title <- list(text = title, left = "center", top = 8)
  }
  vi_chart(
    option,
    vi_controls(
      update = "reset",
      register_series = .vi_scene_painters()
    )
  )
}

.vi_scene_series <- function(id, name, render, payload, data, z, transition, silent,
                              dimensions) {
  series <- list(
    type = "custom",
    id = id,
    name = name,
    coordinateSystem = "cartesian2d",
    renderItem = render,
    itemPayload = payload,
    data = data,
    z = z,
    cursor = if (silent) "default" else "pointer"
  )
  if (!is.null(dimensions)) {
    series$dimensions <- dimensions
  }
  if (isTRUE(silent)) {
    series$silent <- TRUE
  }
  if (isTRUE(transition)) {
    series$universalTransition <- TRUE
  }
  series
}
