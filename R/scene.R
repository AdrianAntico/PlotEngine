# Supplied process scene. Callers supply nodes, relationships, and groups.
# Layered placement uses those edges. Painters are registered custom series.
# This file does not interpret source or estimate a state.

# Light text on a dark fill, dark text on a light fill. Non-hex paints keep dark ink.
.vi_ink_on <- function(fill) {
  if (!is.character(fill) || length(fill) != 1L || is.na(fill) || !nzchar(fill)) return("#14253d")
  hex <- fill[[1L]]
  if (grepl("^#[0-9A-Fa-f]{3}$", hex)) {
    chars <- substring(hex, 2L, 4L)
    hex <- paste0("#", paste0(strsplit(chars, "")[[1L]], strsplit(chars, "")[[1L]], collapse = ""))
  }
  if (!grepl("^#[0-9A-Fa-f]{6}$", hex)) return("#14253d")
  channel <- strtoi(substring(hex, c(2L, 4L, 6L), c(3L, 5L, 7L)), 16L) / 255
  linear <- ifelse(channel <= 0.03928, channel / 12.92, ((channel + 0.055) / 1.055) ^ 2.4)
  luminance <- 0.2126 * linear[[1L]] + 0.7152 * linear[[2L]] + 0.0722 * linear[[3L]]
  if ((1.05) / (luminance + 0.05) >= 4.5) "#f8fafc" else "#14253d"
}

.vi_scene_default_style <- function() {
  list(
    background = "#f5f7fb",
    node_fill = "#1f4e79",
    node_stroke = "#143652",
    node_radius = 8,
    label_color = "#f8fafc",
    edge_color = "#5b6d82",
    edge_width = 1.5,
    group_fill = "rgba(29,78,137,0.07)",
    group_stroke = "rgba(29,78,137,0.28)",
    group_label = "#1e3a5f",
    note_color = "#334155",
    group_pad = 4,
    node_width = 16,
    node_height = 10,
    font = "600 13px \"Segoe UI\", system-ui, sans-serif",
    route = "straight",
    arrow = TRUE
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
    } else if (identical(nm, "arrow")) {
      if (!is.logical(value) || length(value) != 1L || is.na(value)) {
        stop("`style$arrow` must be TRUE or FALSE.", call. = FALSE)
      }
      base[[nm]] <- isTRUE(value)
    } else if (identical(nm, "route")) {
      if (!is.character(value) || length(value) != 1L || is.na(value) ||
          !(value %in% c("straight", "orthogonal", "feedback"))) {
        stop("`style$route` must be straight, orthogonal or feedback.", call. = FALSE)
      }
      base[[nm]] <- value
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
  # Tabular root groups and ungrouped nodes express omission as NA.
  # Required identities/endpoints still take the strict branch below.
  if (!required && is.atomic(value) && length(value) == 1L && is.na(value)) return(NULL)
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
      render = .vi_js(
        "function(params, api) { var x = api.value(0), y = api.value(1), w = api.value(2), h = api.value(3); var center = api.coord([x, y]); var edge = api.coord([x + w / 2, y + h / 2]); var width = Math.abs(edge[0] - center[0]) * 2; var height = Math.abs(edge[1] - center[1]) * 2; var payload = params.itemPayload || {}; var style = api.style(); if (!style.fill) style.fill = payload.fill; if (!style.stroke) style.stroke = payload.stroke; if (!style.lineWidth || style.lineWidth < 1) style.lineWidth = 1; if (style.shadowBlur == null) { style.shadowBlur = 10; style.shadowOffsetY = 3; style.shadowColor = 'rgba(15,23,42,0.18)'; } var label = payload.labelShow === false ? '' : (api.ordinalRawValue(4) || ''); return {type:'rect', transition:['shape'], shape:{x:center[0] - width / 2, y:center[1] - height / 2, width:width, height:height, r:payload.radius || 0}, style:style, emphasis:{style:{stroke:'#b45309', lineWidth:2}}, select:{style:{stroke:'#9a3412', lineWidth:2.5}}, textContent:{type:'text', style:{text:label, fill:width<60?(payload.labelOutside||'#94a3b8'):((params.data&&params.data.viLabelInk)||payload.label||'#f8fafc'), font:payload.font || '600 13px sans-serif', overflow:'break', lineHeight:14, width:Math.max(Math.min(width - 4, payload.labelWidth || Infinity), width<60?56:8), ellipsis:'...'}}, textConfig:{position:width<60?'bottom':'inside',distance:4}}; }"
      )
    ),
    list(
      name = "vi.scene.edge",
      render = .vi_js(
        "function(params, api) { var x1 = api.value(0), y1 = api.value(1), x2 = api.value(2), y2 = api.value(3); var a = api.coord([x1, y1]); var b = api.coord([x2, y2]); var payload = params.itemPayload || {}; var style = api.style(); var stroke = style.stroke || style.fill || payload.color || '#64748b'; var lineWidth = api.value(4); if (!(lineWidth > 0)) lineWidth = payload.width || 1.5; if (style.lineWidth && style.lineWidth > lineWidth) lineWidth = style.lineWidth; var route = api.value(5); if (!(route > 0)) route = 0; var points; if(route >= 3) { points=[a,api.coord([api.value(7),api.value(8)]),api.coord([api.value(9),api.value(10)]),b]; } else if (route === 1) { points = [a, api.coord([(x1 + x2) / 2, y1]), api.coord([(x1 + x2) / 2, y2]), b]; } else if (route === 2) { points = [a, api.coord([x1, (y1 + y2) / 2]), api.coord([x2, (y1 + y2) / 2]), b]; } else { points = [a, b]; } var last = points[points.length - 1]; var prev = points[points.length - 2]; var dx = last[0] - prev[0], dy = last[1] - prev[1]; var len = Math.sqrt(dx * dx + dy * dy) || 1; var ux = dx / len, uy = dy / len; var showArrow = payload.arrow !== false; var size = showArrow ? Math.min(9, len * 0.55) : 0; var tip = last; var lineEnd = [last[0] - ux * size, last[1] - uy * size]; points = points.slice(); points[points.length - 1] = lineEnd; var children = [{type:route>=3?'bezierCurve':'polyline', transition:['shape'], shape:route>=3?{x1:a[0],y1:a[1],x2:lineEnd[0],y2:lineEnd[1],cpx1:points[1][0],cpy1:points[1][1],cpx2:points[2][0],cpy2:points[2][1]}:{points:points}, style:{stroke:stroke, lineWidth:lineWidth, fill:null}, emphasis:{style:{stroke:'#b45309', lineWidth:Math.max(lineWidth, 2)}}, select:{style:{stroke:'#9a3412', lineWidth:Math.max(lineWidth, 2.5)}}}]; if (showArrow) { var px = -uy * size * 0.42, py = ux * size * 0.42; children.push({type:'polygon', transition:['shape'], shape:{points:[tip, [lineEnd[0] + px, lineEnd[1] + py], [lineEnd[0] - px, lineEnd[1] - py]]}, style:{fill:stroke, stroke:stroke}, emphasis:{style:{fill:'#b45309', stroke:'#b45309'}}, select:{style:{fill:'#9a3412', stroke:'#9a3412'}}}); } var raw = api.ordinalRawValue(6); var shown=raw; if(typeof raw==='string'&&raw.length>18){ if(raw.indexOf('_')>=0){ shown=raw.replace(/_/g,String.fromCharCode(10)); } else if(raw.indexOf(' ')>=0||raw.indexOf('-')>=0){ var bits=[], rest=raw, n=0; while(rest.length>18&&n<3){ var cut=Math.max(rest.lastIndexOf(' ',18), rest.lastIndexOf('-',18)); if(cut<8)cut=18; bits.push(rest.slice(0,cut)); rest=rest.slice(cut).replace(/^ /,''); n++; } if(rest.length)bits.push(rest); shown=bits.slice(0,4).join(String.fromCharCode(10)); } if(shown.length>64)shown=raw.slice(0,16)+String.fromCharCode(8230); } if (payload.labelShow !== false && typeof raw === 'string' && raw) { var mx, my; var lane=(params.data&&typeof params.data.viLabelLane==='number')?params.data.viLabelLane:0; var lines=(typeof shown==='string')?shown.split(String.fromCharCode(10)):[String(raw||'')]; var widest=1; for(var li=0; li<lines.length; li++) if(lines[li].length>widest) widest=lines[li].length; var textW=Math.max(36, widest*7.2+18), textH=Math.max(24, lines.length*15+6); if (route>=3) { mx=(a[0]+3*points[1][0]+3*points[2][0]+last[0])/8; my=(a[1]+3*points[1][1]+3*points[2][1]+last[1])/8; var bdx=b[0]-a[0], bdy=b[1]-a[1], bl=Math.hypot(bdx,bdy)||1; var pitch=Math.abs(-bdy/bl)*textW+Math.abs(bdx/bl)*textH+10; mx += -bdy/bl*(12+lane*pitch); my += bdx/bl*(12+lane*pitch); } else { var best=0, bi=0; for (var i=0;i<points.length-1;i++){ var sx=points[i+1][0]-points[i][0], sy=points[i+1][1]-points[i][1], sl=Math.sqrt(sx*sx+sy*sy); if(sl>best){best=sl;bi=i;} } var p0=points[bi], p1=points[bi+1]; var vx=p1[0]-p0[0], vy=p1[1]-p0[1], vl=Math.sqrt(vx*vx+vy*vy)||1; var px=-vy/vl, py=vx/vl, pitch=Math.abs(px)*textW+Math.abs(py)*textH+10; mx=p0[0]+vx*0.5; my=p0[1]+vy*0.5; mx += px*(12+lane*pitch); my += py*(12+lane*pitch); } var da=Math.hypot(mx-a[0], my-a[1]), db=Math.hypot(mx-b[0], my-b[1]); if (lane===0 && Math.min(da,db)<42) { var near=da<db?a:b, ax=mx-near[0], ay=my-near[1], al=Math.hypot(ax,ay)||1; mx += ax/al*22; my += ay/al*22; } var chartW=api.getWidth(), chartH=api.getHeight(), half=textW/2, clamped=false; if (mx+half>chartW-8) { mx=chartW-8-half; clamped=true; } if (mx-half<8) { mx=8+half; clamped=true; } if (my<16) { my=16; clamped=true; } if (my>chartH-16) { my=chartH-16; clamped=true; } if (clamped) { my += lane*(textH+6); if (my<16) my=16; if (my>chartH-16) my=chartH-16; } children.push({type:'text', x:mx, y:my, z2:20, transition:['x','y'], style:{text:shown, fill:(params.data&&params.data.viLabelInk)||payload.label||'#1e3a5f', font:payload.font || '600 12px sans-serif', align:'center', verticalAlign:'middle', backgroundColor:payload.background || '#ffffff', padding:[3,6], borderRadius:4, overflow:'none'}}); } return {type:'group', children:children}; }"
      )
    ),
    list(
      name = "vi.scene.group",
      render = .vi_js(
        "function(params, api) { var x = api.value(0), y = api.value(1), w = api.value(2), h = api.value(3); var center = api.coord([x, y]); var edge = api.coord([x + w / 2, y + h / 2]); var width = Math.abs(edge[0] - center[0]) * 2; var height = Math.abs(edge[1] - center[1]) * 2; var payload = params.itemPayload || {}; var style = api.style(); if (!style.fill) style.fill = payload.fill; if (!style.stroke) style.stroke = payload.stroke; if (!style.lineWidth || style.lineWidth < 1) style.lineWidth = 1; var label = payload.labelShow === false ? '' : (api.ordinalRawValue(4) || ''); return {type:'rect', transition:['shape'], shape:{x:center[0] - width / 2, y:center[1] - height / 2, width:width, height:height, r:8}, style:style, textContent:{type:'text', style:{text:label, fill:payload.label || '#1e3a5f', font:payload.font || '600 12px sans-serif'}}, textConfig:{position:payload.labelPosition || 'top', distance:4}}; }"
      )
    ),
    list(
      name = "vi.scene.note",
      render = .vi_js(
        "function(params, api) { var p = api.coord([api.value(0), api.value(1)]); var payload = params.itemPayload || {}; var style = api.style(); var text = payload.labelShow === false ? '' : (api.ordinalRawValue(2) || ''); var chartW=api.getWidth(), chartH=api.getHeight(); var x=p[0], y=p[1]; if (x<12) x=12; if (x>chartW-16) x=chartW-16; if (y<18) y=18; if (y>chartH-12) y=chartH-12; return {type:'text', x:x, y:y, transition:['x','y'], style:{text:text, width:Math.max(48, chartW-x-12), overflow:'break', fill:style.fill || payload.color || '#334155', font:payload.font || '12px sans-serif', align:'left', verticalAlign:'middle', backgroundColor:payload.background || 'rgba(255,255,255,0.94)', padding:[3,6], borderRadius:4}}; }"
      )
    )
  )
}

.vi_scene_layout_mode <- function(layout, all_positioned) {
  if (is.null(layout)) {
    return(if (isTRUE(all_positioned)) "supplied" else "layered")
  }
  if (!is.character(layout) || length(layout) != 1L || is.na(layout) ||
      !(layout %in% c("supplied", "layered"))) {
    stop("`layout` must be \"supplied\", \"layered\", or NULL.", call. = FALSE)
  }
  layout
}

.vi_scene_route <- function(route, label) {
  if (is.null(route)) {
    return(NULL)
  }
  if (!is.character(route) || length(route) != 1L || is.na(route) ||
      !(route %in% c("straight", "orthogonal", "feedback"))) {
    stop(sprintf("`%s` must be straight, orthogonal or feedback.", label), call. = FALSE)
  }
  route
}

.vi_scene_ports <- function(from, to, route) {
  if (!identical(route, "orthogonal")) {
    return(list(
      start = .vi_scene_boundary(from$x, from$y, to$x, to$y, from$width / 2, from$height / 2),
      end = .vi_scene_boundary(to$x, to$y, from$x, from$y, to$width / 2, to$height / 2),
      code = 0
    ))
  }
  dx <- to$x - from$x
  dy <- to$y - from$y
  if (abs(dx) >= abs(dy)) {
    if (dx >= 0) {
      start <- c(from$x + from$width / 2, from$y)
      end <- c(to$x - to$width / 2, to$y)
    } else {
      start <- c(from$x - from$width / 2, from$y)
      end <- c(to$x + to$width / 2, to$y)
    }
    code <- 1
  } else {
    if (dy >= 0) {
      start <- c(from$x, from$y + from$height / 2)
      end <- c(to$x, to$y - to$height / 2)
    } else {
      start <- c(from$x, from$y - from$height / 2)
      end <- c(to$x, to$y + to$height / 2)
    }
    code <- 2
  }
  list(start = start, end = end, code = code)
}

.vi_scene_assign_layers <- function(ids, edges) {
  # Display placement only: first traversal fixes a layer, so feedback cannot
  # repeatedly advance already placed nodes. Sort traversal, retain input IDs.
  layer <- stats::setNames(rep(NA_integer_, length(ids)), ids)
  if (!length(edges)) { layer[] <- 0L; return(layer) }
  from <- vapply(edges, `[[`, "", "source")
  to <- vapply(edges, `[[`, "", "target")
  adjacency <- lapply(split(to, from), function(x) sort(unique(x), method="radix"))
  roots <- c(sort(setdiff(ids, to), method="radix"), sort(ids, method="radix"))
  queue <- character(length(ids))
  for (root in roots) {
    if (!is.na(layer[[root]])) next
    layer[[root]] <- 0L; head <- 1L; tail <- 1L; queue[[tail]] <- root
    while (head <= tail) {
      id <- queue[[head]]; head <- head + 1L
      for (child in adjacency[[id]]) if (is.na(layer[[child]])) {
        layer[[child]] <- layer[[id]] + 1L
        tail <- tail + 1L; queue[[tail]] <- child
      }
    }
  }
  layer
}

.vi_scene_group_path <- function(group_id, group_meta) {
  if (is.null(group_id) || !nzchar(group_id)) {
    return("")
  }
  parts <- character()
  seen <- character()
  current <- group_id
  while (!is.null(current) && nzchar(current) && !is.null(group_meta[[current]])) {
    if (current %in% seen) {
      break
    }
    seen <- c(seen, current)
    parts <- c(current, parts)
    current <- group_meta[[current]]$parent
  }
  paste(parts, collapse = "/")
}

.vi_scene_place <- function(prepared, edges, group_meta, style) {
  ids <- vapply(prepared, function(node) node$id, character(1))
  layer <- .vi_scene_assign_layers(ids, edges)
  order_key <- vapply(prepared, function(node) {
    paste(.vi_scene_group_path(node$group, group_meta), node$id, sep = "\t")
  }, character(1))
  widths <- vapply(prepared, function(node) node$width, numeric(1))
  x_step <- max(widths) + style$node_width
  y_gap <- style$node_height * 0.6
  group_gap <- style$group_pad + style$node_height * 0.5
  for (rank in sort(unique(as.integer(layer)))) {
    index <- which(layer[ids] == rank)
    index <- index[order(order_key[index])]
    cursor <- 0
    previous <- NULL
    centers <- numeric(length(index))
    for (slot in seq_along(index)) {
      node <- prepared[[index[[slot]]]]
      group_id <- if (is.null(node$group)) "" else node$group
      if (slot > 1L && !identical(group_id, previous)) {
        cursor <- cursor + group_gap
      }
      previous <- group_id
      centers[[slot]] <- cursor + node$height / 2
      cursor <- cursor + node$height + y_gap
    }
    lows <- numeric(length(index))
    highs <- numeric(length(index))
    for (slot in seq_along(index)) {
      node <- prepared[[index[[slot]]]]
      lows[[slot]] <- centers[[slot]] - node$height / 2
      highs[[slot]] <- centers[[slot]] + node$height / 2
    }
    mid <- (min(lows) + max(highs)) / 2
    for (slot in seq_along(index)) {
      prepared[[index[[slot]]]]$x <- unname(rank) * x_step
      prepared[[index[[slot]]]]$y <- centers[[slot]] - mid
    }
  }
  prepared
}

.vi_scene_parent_cycle <- function(group_meta) {
  for (id in names(group_meta)) {
    parent <- group_meta[[id]]$parent
    if (!is.null(parent) && is.null(group_meta[[parent]])) {
      stop(sprintf("`groups` parent \"%s\" is not a group id.", parent), call. = FALSE)
    }
  }
  for (id in names(group_meta)) {
    seen <- character()
    current <- id
    while (!is.null(current) && nzchar(current)) {
      if (current %in% seen) {
        stop("`groups` parent links form a cycle.", call. = FALSE)
      }
      seen <- c(seen, current)
      current <- group_meta[[current]]$parent
    }
  }
  invisible(group_meta)
}

.vi_scene_group_depth <- function(id, group_meta) {
  depth <- 0L
  seen <- character()
  current <- group_meta[[id]]$parent
  while (!is.null(current) && nzchar(current) && !is.null(group_meta[[current]])) {
    if (current %in% seen) {
      break
    }
    seen <- c(seen, current)
    depth <- depth + 1L
    current <- group_meta[[current]]$parent
  }
  depth
}

.vi_scene_group_boxes <- function(prepared, group_meta, label_band) {
  depths <- vapply(names(group_meta), function(id) {
    .vi_scene_group_depth(id, group_meta)
  }, integer(1))
  compute_order <- names(group_meta)[order(-depths, names(group_meta))]
  boxes <- list()
  for (id in compute_order) {
    group <- group_meta[[id]]
    if (!is.null(group$box)) {
      boxes[[id]] <- group$box
      next
    }
    left <- Inf
    right <- -Inf
    bottom <- Inf
    top <- -Inf
    for (node in prepared) {
      if (!identical(node$group, id)) {
        next
      }
      left <- min(left, node$x - node$width / 2)
      right <- max(right, node$x + node$width / 2)
      bottom <- min(bottom, node$y - node$height / 2)
      top <- max(top, node$y + node$height / 2)
    }
    for (other in names(group_meta)) {
      if (!identical(group_meta[[other]]$parent, id) || is.null(boxes[[other]])) {
        next
      }
      child <- boxes[[other]]
      left <- min(left, child[[1]] - child[[3]] / 2)
      right <- max(right, child[[1]] + child[[3]] / 2)
      bottom <- min(bottom, child[[2]] - child[[4]] / 2)
      top <- max(top, child[[2]] + child[[4]] / 2)
    }
    if (!is.finite(left)) {
      next
    }
    pad <- group$pad
    left <- left - pad
    right <- right + pad
    bottom <- bottom - pad
    top <- top + pad + label_band
    boxes[[id]] <- c((left + right) / 2, (bottom + top) / 2, right - left, top - bottom)
  }
  emit <- names(group_meta)[order(depths, names(group_meta))]
  emit <- emit[emit %in% names(boxes)]
  group_data <- vector("list", length(emit))
  for (i in seq_along(emit)) {
    group <- group_meta[[emit[[i]]]]
    value <- boxes[[group$id]]
    group_data[[i]] <- list(
      id = group$id,
      viKey=paste0("group:",group$id),
      viLabel=group$label,
      viGroup=if(is.null(group$parent))NULL else paste0("group:",group$parent),
      name = paste0("group:",group$id),
      value = .vi_scene_labeled(value, group$label),
      itemStyle = list(color = group$fill, borderColor = group$stroke)
    )
  }
  group_data
}

.vi_scene_edge_dimensions <- function() {
  list(
    list(name = "x1", type = "float"),
    list(name = "y1", type = "float"),
    list(name = "x2", type = "float"),
    list(name = "y2", type = "float"),
    list(name = "width", type = "float"),
    list(name = "route", type = "float"),
    list(name = "label", type = "ordinal"),
    list(name="cpx1",type="float"),list(name="cpy1",type="float"),
    list(name="cpx2",type="float"),list(name="cpy2",type="float")
  )
}

.vi_scene_interactive <- function(series) {
  series$selectedMode <- "multiple"
  series$emphasis <- list(itemStyle = list(borderColor = "#b45309", borderWidth = 2))
  series$select <- list(itemStyle = list(borderColor = "#9a3412", borderWidth = 2.5))
  series
}

#' Render a supplied process scene.
#'
#' \code{x} and \code{y} are centers. When every node supplies them, those
#' centers are kept. When \code{layout} is \code{"layered"}, or a node omits
#' \code{x} or \code{y}, every node is placed in layers from the supplied
#' edges and groups. A layered node that omits \code{width} grows with its
#' label. \code{width} and \code{height} use that same coordinate
#' system. A straight edge meets the rectangle boundaries. An orthogonal
#' edge leaves the facing side and bends once. The painter draws an arrow
#' unless \code{style$arrow} is \code{FALSE}. A group box is the padded
#' bounds of its members and nested groups, or the box supplied on that
#' group. The result is a \code{vi_chart} whose custom series are registered
#' by name. Visible text is an ordinal dimension on each item's value, which
#' the painter reads with the custom-series ordinal accessor. Nodes and
#' relationships select by name. A later chart with the same ids replaces
#' the scene on the current instance when \code{transition} is \code{TRUE},
#' and a caller-supplied \code{universalTransition} runs. This function does
#' not invent a relationship, parse source text, or invent a missing entity.
#'
#' @param nodes A data frame or a list of records with \code{id}. \code{x}
#'   and \code{y} are required when \code{layout} is \code{"supplied"}.
#'   Optional fields are \code{label}, \code{width}, \code{height},
#'   \code{group}, \code{fill}, and \code{stroke}.
#' @param edges A data frame or list of records with \code{id}, \code{source},
#'   and \code{target}, or \code{NULL}. Optional \code{color}, \code{width},
#'   \code{route} (\code{"straight"} or \code{"orthogonal"}), and
#'   \code{label}.
#' @param groups A data frame or list of records with \code{id}, or
#'   \code{NULL}. Optional \code{label}, \code{parent}, \code{pad},
#'   \code{fill}, \code{stroke}, and a box whose \code{x} and \code{y} are
#'   the center and whose \code{width} and \code{height} use the same system
#'   as a node. A node \code{group} that is not listed still draws a box.
#'   Layered placement recomputes group boxes from the placed nodes.
#' @param annotations A data frame or list of records with \code{id},
#'   \code{text}, \code{x}, and \code{y}, or \code{NULL}. Optional \code{color}.
#' @param x_range,y_range Two finite numbers, low then high, or \code{NULL}
#'   to pad the geometry.
#' @param style Named presentation overrides. Unknown names are refused.
#' @param title Optional chart title.
#' @param selection Multiple, single or disabled identity selection.
#' @param transition When \code{TRUE}, the chart updates with
#'   \code{update = "reset"} and \code{universalTransition}. When
#'   \code{FALSE}, the same reset runs with animation off.
#' @param layout \code{"supplied"}, \code{"layered"}, or \code{NULL}.
#'   \code{NULL} uses supplied centers when every node has them, and layers
#'   otherwise.
#' @return A \code{vi_chart} of contract version \code{"0.1.1"}.
vi_scene <- function(nodes, edges = NULL, groups = NULL, annotations = NULL,
                     x_range = NULL, y_range = NULL, style = NULL, title = NULL,
                     transition = TRUE, layout = NULL,selection=c("multiple","single","none")) {
  selection<-match.arg(selection)
  if (!is.logical(transition) || length(transition) != 1L || is.na(transition)) {
    stop("`transition` must be TRUE or FALSE.", call. = FALSE)
  }
  if (!is.null(title) && (!is.character(title) || length(title) != 1L ||
      is.na(title) || !nzchar(title))) {
    stop("`title` must be a non-empty string or NULL.", call. = FALSE)
  }
  authored_style <- style
  supplied_style <- is.list(style) && !is.data.frame(style) && !is.null(names(style))
  label_explicit <- supplied_style && "label_color" %in% names(style)
  group_label_explicit <- supplied_style && "group_label" %in% names(style)
  note_explicit <- supplied_style && "note_color" %in% names(style)
  style <- .vi_scene_style(style)
  if (!group_label_explicit) style$group_label <- .vi_ink_on(style$background)
  if (!note_explicit) style$note_color <- .vi_ink_on(style$background)
  x_range <- .vi_scene_range(x_range, "x_range")
  y_range <- .vi_scene_range(y_range, "y_range")
  node_rows <- .vi_scene_rows(nodes, "nodes")
  edge_rows <- .vi_scene_rows(edges, "edges")
  group_rows <- .vi_scene_rows(groups, "groups")
  note_rows <- .vi_scene_rows(annotations, "annotations")
  all_positioned <- TRUE
  for (row in node_rows) {
    if (is.null(row[["x"]]) || is.null(row[["y"]])) {
      all_positioned <- FALSE
    }
  }
  layout_mode <- .vi_scene_layout_mode(layout, all_positioned)
  require_xy <- identical(layout_mode, "supplied")

  if(require_xy) {
    supplied_gap<-function(field,fallback) {
      values<-sort(unique(vapply(node_rows,function(row).vi_scene_number(row,field,paste0("nodes$",field),TRUE),numeric(1))))
      if(length(values)>1L)min(diff(values)) else fallback
    }
    if(!supplied_style||!"node_width"%in%names(authored_style))style$node_width<-supplied_gap("x",16/.65)*.65
    if(!supplied_style||!"node_height"%in%names(authored_style))style$node_height<-supplied_gap("y",10/.55)*.55
  }

  prepared <- vector("list", length(node_rows))
  node_ids <- character(length(node_rows))
  for (i in seq_along(node_rows)) {
    row <- node_rows[[i]]
    node_id <- .vi_scene_text(row, "id", sprintf("nodes[[%d]]$id", i), TRUE)
    label <- .vi_scene_text(row, "label", sprintf("nodes[[%d]]$label", i), FALSE)
    if (is.null(label)) {
      label <- node_id
    }
    x <- .vi_scene_number(row, "x", sprintf("nodes[[%d]]$x", i), require_xy)
    y <- .vi_scene_number(row, "y", sprintf("nodes[[%d]]$y", i), require_xy)
    width <- .vi_scene_number(row, "width", sprintf("nodes[[%d]]$width", i), FALSE, style$node_width)
    height <- .vi_scene_number(row, "height", sprintf("nodes[[%d]]$height", i), FALSE, style$node_height)
    if (identical(layout_mode, "layered") && is.null(row[["width"]])) {
      width <- max(width, nchar(label) * 3.6)
    }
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
      label = label,
      x = if (is.null(x)) 0 else x,
      y = if (is.null(y)) 0 else y,
      width = width,
      height = height,
      group = group,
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
    parent <- .vi_scene_text(row, "parent", sprintf("groups[[%d]]$parent", i), FALSE)
    pad <- .vi_scene_number(row, "pad", sprintf("groups[[%d]]$pad", i), FALSE, style$group_pad)
    if (pad < 0) {
      stop(sprintf("`groups[[%d]]$pad` must be nonnegative.", i), call. = FALSE)
    }
    fill <- .vi_scene_text(row, "fill", sprintf("groups[[%d]]$fill", i), FALSE)
    stroke <- .vi_scene_text(row, "stroke", sprintf("groups[[%d]]$stroke", i), FALSE)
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
      parent = parent,
      pad = pad,
      fill = if (is.null(fill)) style$group_fill else fill,
      stroke = if (is.null(stroke)) style$group_stroke else stroke,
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
        parent = NULL,
        pad = style$group_pad,
        fill = style$group_fill,
        stroke = style$group_stroke,
        box = NULL
      )
    }
  }
  if (length(group_meta)) {
    .vi_scene_parent_cycle(group_meta)
  }

  edge_plan <- vector("list", length(edge_rows))
  edge_ids <- character(length(edge_rows))
  for (i in seq_along(edge_rows)) {
    row <- edge_rows[[i]]
    edge_id <- .vi_scene_text(row, "id", sprintf("edges[[%d]]$id", i), TRUE)
    source <- .vi_scene_text(row, "source", sprintf("edges[[%d]]$source", i), TRUE)
    target <- .vi_scene_text(row, "target", sprintf("edges[[%d]]$target", i), TRUE)
    color <- .vi_scene_text(row, "color", sprintf("edges[[%d]]$color", i), FALSE)
    width <- .vi_scene_number(row, "width", sprintf("edges[[%d]]$width", i), FALSE, style$edge_width)
    if (width < 0) {
      stop(sprintf("`edges[[%d]]$width` must be nonnegative.", i), call. = FALSE)
    }
    route <- .vi_scene_route(row[["route"]], sprintf("edges[[%d]]$route", i))
    if (is.null(route)) {
      route <- style$route
    }
    label <- .vi_scene_text(row, "label", sprintf("edges[[%d]]$label", i), FALSE)
    if (is.null(color)) {
      color <- style$edge_color
    }
    edge_ids[[i]] <- edge_id
    edge_plan[[i]] <- list(
      id = edge_id,
      source = source,
      target = target,
      color = color,
      width = width,
      route = route,
      label = label
    )
  }
  .vi_scene_unique(edge_ids, "edges")
  node_by_id <- prepared
  names(node_by_id) <- node_ids
  for (i in seq_along(edge_plan)) {
    source <- edge_plan[[i]]$source
    target <- edge_plan[[i]]$target
    if (is.null(node_by_id[[source]]) || is.null(node_by_id[[target]])) {
      stop(sprintf("`edges[[%d]]` source and target must be node ids.", i), call. = FALSE)
    }
  }

  if (identical(layout_mode, "layered")) {
    for (id in names(group_meta)) {
      group_meta[[id]]$box <- NULL
    }
    if(length(prepared))prepared <- .vi_scene_place(prepared, edge_plan, group_meta, style)
  }
  for (i in seq_along(prepared)) {
    node <- prepared[[i]]
    prepared[[i]]$value <- .vi_scene_labeled(
      c(node$x, node$y, node$width, node$height), node$label
    )
  }
  label_band <- if (identical(layout_mode, "layered")) max(4, style$node_height * 0.4) else 0
  group_data <- if (length(group_meta)) {
    .vi_scene_group_boxes(prepared, group_meta, label_band)
  } else {
    list()
  }

  node_by_id <- prepared
  names(node_by_id) <- node_ids
  edge_data <- vector("list", length(edge_plan))
  edge_extended <- FALSE
  for (i in seq_along(edge_plan)) {
    plan <- edge_plan[[i]]
    from <- node_by_id[[plan$source]]
    to <- node_by_id[[plan$target]]
    loop<-identical(plan$source,plan$target)
    feedback<-identical(plan$route,"feedback")||(identical(plan$route,"orthogonal")&&from$x>to$x)
    ports <- if(loop)list(start=c(from$x+from$width/2,from$y),end=c(from$x,from$y+from$height/2),code=3) else if(feedback)list(start=c(from$x,from$y+from$height/2),end=c(to$x,to$y+to$height/2),code=4) else .vi_scene_ports(from, to, plan$route)
    numbers <- c(ports$start[[1]], ports$start[[2]], ports$end[[1]], ports$end[[2]], plan$width)
    if (ports$code != 0 || !is.null(plan$label)) {
      edge_extended <- TRUE
      value <- .vi_scene_labeled(c(numbers, ports$code), if (is.null(plan$label)) "" else plan$label)
    } else {
      value <- numbers
    }
    if(ports$code>=3) {
      gap<-max(from$height,to$height)*2
      cp<-if(loop)c(from$x+from$width/2+gap,from$y,from$x,from$y+from$height/2+gap) else c(ports$start[1],max(from$y,to$y)+gap,ports$end[1],max(from$y,to$y)+gap)
      value<-c(value,as.list(unname(cp)))
    }
    item <- list(
      id = plan$id,
      viKey=paste0("relationship:",plan$id),
      viLabel=if(is.null(plan$label))plan$id else plan$label,
      name = paste0("relationship:",plan$id),
      source = plan$source,
      target = plan$target,
      value = value,
      itemStyle = list(color = plan$color)
    )
    if (!is.null(plan$label)) {
      item$label <- plan$label
    }
    edge_data[[i]] <- item
  }
  if (length(edge_data) > 1L) {
    keys <- vapply(edge_data, function(item) {
      target <- item$target
      if (is.null(target) || !nzchar(as.character(target))) "" else as.character(target)
    }, "")
    for (key in unique(keys[nzchar(keys)])) {
      idx <- which(keys == key)
      if (length(idx) < 2L) next
      lanes <- seq_along(idx) - (length(idx) + 1) / 2
      for (j in seq_along(idx)) edge_data[[idx[[j]]]]$viLabelLane <- lanes[[j]]
    }
  }
  if (edge_extended) {
    for (i in seq_along(edge_data)) {
      value <- edge_data[[i]]$value
      if (is.numeric(value)) {
        edge_data[[i]]$value <- .vi_scene_labeled(c(value, 0), "")
      }
    }
  }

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
    for(edge in edge_data)if(length(edge$value)>=11L) {
      xs<-c(xs,unlist(edge$value[c(8L,10L)]));ys<-c(ys,unlist(edge$value[c(9L,11L)]))
    }
    if(!length(xs))xs<-c(0,1)
    if(!length(ys))ys<-c(0,1)
    floor_pad <- max(style$node_width, style$node_height, .Machine$double.eps)
    if (is.null(x_range)) {
      x_range <- .vi_scene_limits(min(xs), max(xs), if(require_xy)style$node_width else floor_pad)
    }
    if (is.null(y_range)) {
      y_range <- .vi_scene_limits(min(ys), max(ys), if(require_xy)style$node_height else floor_pad)
    }
  }

  node_payload <- list(
    fill = style$node_fill,
    stroke = style$node_stroke,
    label = style$label_color,
    radius = style$node_radius,
    font = style$font
  )
  series <- list(
    .vi_scene_interactive(.vi_scene_series(
      "vi-scene-nodes", "Nodes", "vi.scene.node", node_payload,
      lapply(prepared, function(node) {
        item <- list(id = node$id, viKey=paste0("node:",node$id),viLabel=node$name,viGroup=if(is.null(node$group))NULL else paste0("group:",node$group),name = paste0("node:",node$id), value = node$value, itemStyle = node$itemStyle)
        if (!label_explicit) item$viLabelInk <- .vi_ink_on(node$itemStyle$color)
        item
      }),
      3, transition, FALSE, .vi_scene_box_dimensions()
    ))
  )
  if (length(edge_data)) {
    series <- c(list(.vi_scene_interactive(.vi_scene_series(
      "vi-scene-edges", "Relationships", "vi.scene.edge",
      list(
        color = style$edge_color,
        width = style$edge_width,
        arrow = isTRUE(style$arrow),
        label = style$group_label,
        font = "600 12px \"Segoe UI\", sans-serif",
        background = style$background
      ),
      edge_data, 2, transition, FALSE,
      if (edge_extended) .vi_scene_edge_dimensions() else NULL
    ))), series)
  }
  if (length(group_data)) {
    series <- c(list(.vi_scene_interactive(.vi_scene_series(
      "vi-scene-groups", "Groups", "vi.scene.group",
      list(
        fill = style$group_fill,
        stroke = style$group_stroke,
        label = style$group_label,
        font = "600 12px \"Segoe UI\", sans-serif",
        labelPosition = if (identical(layout_mode, "layered")) "insideTop" else "top"
      ),
      group_data, 1, transition, FALSE, .vi_scene_box_dimensions()
    ))), series)
  }
  if (length(note_data)) {
    series <- c(series, list(.vi_scene_series(
      "vi-scene-notes", "Notes", "vi.scene.note",
      list(color = style$note_color, font = "12px \"Segoe UI\", sans-serif", background = style$background),
      note_data, 4, transition, FALSE, list(
        list(name = "x", type = "float"),
        list(name = "y", type = "float"),
        list(name = "text", type = "ordinal")
      )
    )))
  }
  for(i in seq_along(series))if(!is.null(series[[i]]$selectedMode))series[[i]]$selectedMode<-if(selection=="none")FALSE else selection
  option <- list(
    backgroundColor = style$background,
    animation = isTRUE(transition),
    animationDurationUpdate = if (isTRUE(transition)) 450 else 0,
    tooltip = list(
      trigger = "item",
      formatter = .vi_js(
        "function(params) { var data = params.data || {}; var series = params.seriesName || ''; var name = params.name || ''; if (data.source && data.target) { return series + '\\n' + (data.label || name); } var value = data.value || []; var last = value.length ? value[value.length - 1] : ''; if (typeof last === 'string' && last) name = last; return series + '\\n' + name; }"
      )
    ),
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
