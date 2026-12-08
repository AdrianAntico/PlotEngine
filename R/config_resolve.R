# Option resolution. Higher layers fill only paths the caller left absent.
# Explicit NULL stays NULL. vi_clear() removes the key. Same-layer disagreement
# is a conflict. The widget serializer is unchanged.

.vi_cfg_stop <- function(code, detail) {
  stop(paste0(code, ": ", detail), call. = FALSE)
}

.vi_cfg_text <- function(x, label) {
  if (!is.character(x) || length(x) != 1L || is.na(x) || !nzchar(x)) {
    .vi_cfg_stop("CONFIG_LAYER", paste(label, "must be one nonempty string"))
  }
  invisible(x)
}

.vi_cfg_is_object <- function(x) {
  if (!is.list(x)) return(FALSE)
  nm <- names(x)
  if (is.null(nm)) return(FALSE)
  if (is.object(x) && inherits(x, c("data.frame", "JS_EVAL", "vi_null", "vi_clear",
                                     "vi_replace", "Date", "POSIXt", "difftime"))) return(FALSE)
  if (length(nm) == 1L) return(nzchar(nm[[1L]]))
  # Two-property records are common in theme merges. Compare their keys
  # directly, including missing keys, under the existing nzchar semantics.
  if (length(nm) == 2L && !is.object(nm))
    return(nzchar(nm[[1L]]) && nzchar(nm[[2L]]) && !identical(nm[[1L]], nm[[2L]]))
  if (is.object(nm)) return(all(nzchar(nm)) && !anyDuplicated(nm))
  all(nzchar(nm)) && !anyDuplicated.default(nm)
}

.vi_cfg_is_unnamed_list <- function(x) {
  if (!is.list(x)) return(FALSE)
  nm <- names(x)
  if (!is.null(nm) && any(nzchar(nm))) return(FALSE)
  !is.object(x) || !inherits(x, c("data.frame", "JS_EVAL", "vi_null", "vi_clear",
                                  "vi_replace", "Date", "POSIXt", "difftime"))
}

# Supplied tuple rows, such as OHLC, are data rather than configuration.
# A winner key per cell makes every later path scan walk the whole series.
# Rank-1 arrays stay addressable: xAxis.data[3] is a real option path.
.vi_cfg_is_tuple_grid <- function(x) {
  if (!.vi_cfg_is_unnamed_list(x) || !length(x)) return(FALSE)
  el <- x[[1L]]
  nested <- is.list(el) && !.vi_cfg_is_object(el)
  wide <- is.atomic(el) && length(el) != 1L && is.null(dim(el)) &&
    !inherits(el, c("factor", "integer64", "JS_EVAL", "Date", "POSIXt", "difftime"))
  if (!nested && !wide) return(FALSE)
  lens <- lengths(x, use.names = FALSE)
  if (nested) {
    # A named child is an option object and stays addressable cell by cell.
    named <- unlist(lapply(x, names), use.names = FALSE)
    if (length(named) && any(nzchar(named))) return(FALSE)
    raw <- unlist(x, use.names = FALSE)
    is.atomic(raw) && is.null(dim(raw)) && !inherits(raw, c("factor", "integer64")) &&
      length(raw) == sum(lens)
  } else {
    all(vapply(x, function(z) {
      is.atomic(z) && length(z) != 1L && is.null(dim(z)) &&
        !inherits(z, c("factor", "integer64", "JS_EVAL", "Date", "POSIXt", "difftime"))
    }, logical(1)))
  }
}

# A category domain is one array. Index paths stay owned by that array
# without a winner key for every label.
.vi_cfg_is_scalar_array <- function(x) {
  if (!.vi_cfg_is_unnamed_list(x) || !length(x)) return(FALSE)
  el <- x[[1L]]
  if (!is.atomic(el) || length(el) != 1L || !is.null(dim(el))) return(FALSE)
  if (inherits(el, c("factor", "integer64", "JS_EVAL", "Date", "POSIXt", "difftime"))) return(FALSE)
  if (is.raw(el) || is.complex(el)) return(FALSE)
  lens <- lengths(x, use.names = FALSE)
  if (any(lens != 1L)) return(FALSE)
  raw <- unlist(x, use.names = FALSE)
  is.atomic(raw) && length(raw) == length(x) && is.null(dim(raw)) &&
    !inherits(raw, c("factor", "integer64")) && !is.raw(raw) && !is.complex(raw)
}

.vi_cfg_mark_leaf <- function(winners, path) {
  if (!nzchar(path)) return(invisible(NULL))
  leaves <- parent.env(winners)
  if (is.environment(leaves) && !identical(leaves, emptyenv())) leaves[[path]] <- TRUE
  invisible(NULL)
}

# series[0].data[3] and xAxis[0].data[3] remain the array owner's path.
.vi_cfg_leaf_owner <- function(winners, path) {
  if (!nzchar(path)) return(NULL)
  leaves <- parent.env(winners)
  if (!is.environment(leaves) || identical(leaves, emptyenv())) return(NULL)
  idx <- regexpr("\\[[0-9]+\\]$", path)
  parent <- if (idx > 0L) substr(path, 1L, idx - 1L) else {
    dot <- regexpr("\\.[^.]+$", path)
    if (dot > 0L) substr(path, 1L, dot - 1L) else ""
  }
  if (!nzchar(parent) || identical(parent, path)) return(NULL)
  if (!isTRUE(leaves[[parent]])) {
    alt <- .vi_cfg_zero_alias(parent)
    if (identical(alt, parent) || !isTRUE(leaves[[alt]])) return(NULL)
    parent <- alt
  }
  winners[[parent]]
}

.vi_cfg_check_object <- function(x, label) {
  if (inherits(x, c("vi_clear", "vi_null", "vi_replace"))) {
    .vi_cfg_stop("CONFIG_LAYER", paste(label, "must be a named list"))
  }
  if (is.list(x) && !is.data.frame(x) && length(x) == 0L) return(x)
  if (!.vi_cfg_is_object(x)) {
    .vi_cfg_stop("CONFIG_LAYER", paste(label, "must be a named list with unique names"))
  }
  reason <- .vi_cfg_hostile(x)
  if (!is.null(reason)) .vi_cfg_stop("CONFIG_INVALID", paste(label, reason))
  x
}

.vi_cfg_copy <- function(x) {
  if (inherits(x, c("JS_EVAL", "vi_null", "vi_clear", "Date", "POSIXt", "difftime")) || !is.list(x)) {
    return(x)
  }
  if (inherits(x, "vi_replace")) {
    return(structure(list(value = .vi_cfg_copy(x$value)), class = c("vi_replace", "list")))
  }
  if (.vi_cfg_is_tuple_grid(x) || .vi_cfg_is_scalar_array(x)) return(x[seq_along(x)])
  y <- lapply(x, .vi_cfg_copy)
  if (!is.null(names(x))) names(y) <- names(x)
  y
}

.vi_cfg_layer_family <- function(layer) {
  cache <- .vi_cfg_env$family
  if (is.environment(cache) && exists(layer, envir = cache, inherits = FALSE)) {
    return(cache[[layer]])
  }
  colon <- regexpr(":", layer, fixed = TRUE)
  family <- if (colon > 0L) substr(layer, 1L, colon - 1L) else layer
  if (!is.environment(cache)) {
    cache <- new.env(parent = emptyenv())
    .vi_cfg_env$family <- cache
  }
  cache[[layer]] <- family
  family
}

.vi_cfg_same_peer <- function(previous, layer) {
  !is.null(previous) &&
    identical(.vi_cfg_layer_family(previous), .vi_cfg_layer_family(layer)) &&
    .vi_cfg_layer_family(layer) %in% c("reusable", "series")
}

# A single stored component uses the same path with and without [0].
.vi_cfg_zero_alias_compute <- function(path) {
  if (!nzchar(path)) return(path)
  components <- .vi_cfg_component_keys()
  parts <- strsplit(path, ".", fixed = TRUE)[[1]]
  changed <- FALSE
  out <- character(length(parts))
  for (i in seq_along(parts)) {
    part <- parts[[i]]
    key <- sub("\\[[0-9]+\\]$", "", part)
    if (key %in% components && grepl("\\[0\\]$", part)) {
      out[[i]] <- key
      changed <- TRUE
    } else if (key %in% components && !grepl("[", part, fixed = TRUE)) {
      out[[i]] <- paste0(part, "[0]")
      changed <- TRUE
    } else {
      out[[i]] <- part
    }
  }
  if (!changed) return(path)
  paste(out, collapse = ".")
}

.vi_cfg_zero_alias <- function(path) {
  cache <- .vi_cfg_env$alias
  if (is.environment(cache) && exists(path, envir = cache, inherits = FALSE)) {
    return(cache[[path]])
  }
  alias <- .vi_cfg_zero_alias_compute(path)
  if (!is.environment(cache)) {
    cache <- new.env(parent = emptyenv())
    .vi_cfg_env$alias <- cache
  }
  cache[[path]] <- alias
  alias
}

# One structural parent. series[0].data[3] belongs under series[0].data,
# and series[0].itemStyle.color belongs under series[0].itemStyle.
.vi_cfg_path_parent <- function(path) {
  if (!nzchar(path)) return("")
  idx <- regexpr("\\[[0-9]+\\]$", path)
  if (idx > 0L) return(substr(path, 1L, idx - 1L))
  dot <- regexpr("\\.[^.]+$", path)
  if (dot > 0L) return(substr(path, 1L, dot - 1L))
  ""
}

.vi_cfg_family_key <- function(family, path) paste0(family, "\r", path)

# TRUE when a descendant winner may exist. A missing index is the slow path.
.vi_cfg_has_branch <- function(winners, path) {
  branches <- attr(winners, "branches", exact = TRUE)
  if (!is.environment(branches)) return(TRUE)
  if (isTRUE(branches[[path]])) return(TRUE)
  alt <- .vi_cfg_zero_alias(path)
  !identical(alt, path) && isTRUE(branches[[alt]])
}

.vi_cfg_family_under <- function(winners, path, family) {
  families <- attr(winners, "families", exact = TRUE)
  if (!is.environment(families)) return(TRUE)
  if (isTRUE(families[[.vi_cfg_family_key(family, path)]])) return(TRUE)
  alt <- .vi_cfg_zero_alias(path)
  !identical(alt, path) && isTRUE(families[[.vi_cfg_family_key(family, alt)]])
}

# Record that `path` is a winner, so its ancestors know a descendant exists.
# The path itself is not a branch until something is stored beneath it.
.vi_cfg_mark_branches <- function(winners, path, family) {
  branches <- attr(winners, "branches", exact = TRUE)
  if (!is.environment(branches) || !nzchar(path)) return(invisible(NULL))
  families <- attr(winners, "families", exact = TRUE)
  node <- path
  repeat {
    parent <- .vi_cfg_path_parent(node)
    if (!nzchar(parent)) break
    alt <- .vi_cfg_zero_alias(parent)
    marked <- isTRUE(branches[[parent]]) && (identical(alt, parent) || isTRUE(branches[[alt]]))
    if (!is.null(family) && is.environment(families)) {
      marked <- marked &&
        isTRUE(families[[.vi_cfg_family_key(family, parent)]]) &&
        (identical(alt, parent) || isTRUE(families[[.vi_cfg_family_key(family, alt)]]))
    }
    if (marked) break
    branches[[parent]] <- TRUE
    if (!identical(alt, parent)) branches[[alt]] <- TRUE
    if (!is.null(family) && is.environment(families)) {
      families[[.vi_cfg_family_key(family, parent)]] <- TRUE
      if (!identical(alt, parent)) families[[.vi_cfg_family_key(family, alt)]] <- TRUE
    }
    node <- parent
  }
  invisible(NULL)
}

.vi_cfg_bind_winner <- function(winners, path, layer) {
  if (!nzchar(path)) return(invisible(NULL))
  winners[[path]] <- layer
  .vi_cfg_mark_branches(winners, path, .vi_cfg_layer_family(layer))
  invisible(NULL)
}

.vi_cfg_drop_exact <- function(winners, path) {
  alt <- .vi_cfg_zero_alias(path)
  keys <- unique(c(path, alt))
  for (key in keys) {
    if (exists(key, envir = winners, inherits = FALSE)) rm(list = key, envir = winners)
  }
  leaves <- parent.env(winners)
  if (is.environment(leaves) && !identical(leaves, emptyenv())) {
    for (key in keys) {
      if (exists(key, envir = leaves, inherits = FALSE)) rm(list = key, envir = leaves)
    }
  }
  invisible(NULL)
}

# Vectorize descendant matching so zero-alias resolution runs once per path,
# rather than once per retained winner. No chart/data or mutable-result cache.
.vi_cfg_keys_match <- function(keys, path) {
  if (!nzchar(path)) return(rep(FALSE, length(keys)))
  hit <- keys == path | startsWith(keys, paste0(path, ".")) | startsWith(keys, paste0(path, "["))
  alt <- .vi_cfg_zero_alias(path)
  if (identical(alt, path)) return(hit)
  hit | keys == alt | startsWith(keys, paste0(alt, ".")) |
    (nchar(alt) > nchar(path) & startsWith(keys, paste0(alt, "[")))
}

.vi_cfg_key_matches <- function(key, path) {
  if (!nzchar(path)) return(FALSE)
  if (identical(key, path) || startsWith(key, paste0(path, ".")) || startsWith(key, paste0(path, "["))) {
    return(TRUE)
  }
  alt <- .vi_cfg_zero_alias(path)
  if (identical(alt, path)) return(FALSE)
  if (identical(key, alt) || startsWith(key, paste0(alt, "."))) return(TRUE)
  nchar(alt) > nchar(path) && startsWith(key, paste0(alt, "["))
}

.vi_cfg_winner_at <- function(winners, path) {
  hit <- winners[[path]]
  if (!is.null(hit)) return(hit)
  alt <- .vi_cfg_zero_alias(path)
  if (!identical(alt, path)) return(winners[[alt]])
  NULL
}

# Same reusable fragment or series override, at this path or under it.
# A defaults seed key must not hide the peer that owns another child.
.vi_cfg_peer_under <- function(winners, path, layer) {
  # Only these two layer families can ever be peers by .vi_cfg_same_peer.
  # Avoid a descendant scan whose answer is necessarily NULL for other layers.
  family <- .vi_cfg_layer_family(layer)
  if (!family %in% c("reusable", "series")) return(NULL)
  exact <- .vi_cfg_winner_at(winners, path)
  if (.vi_cfg_same_peer(exact, layer)) return(exact)
  # A same-family descendant cannot exist until an earlier write recorded one.
  # Theme and default children do not make a reusable path a peer.
  if (.vi_cfg_family_under(winners, path, family)) {
    keys <- ls(winners, sorted = FALSE)
    if (length(keys)) {
      hits <- sort(keys[.vi_cfg_keys_match(keys, path)])
      if (length(hits)) {
        for (key in hits) {
          owner <- winners[[key]]
          if (.vi_cfg_same_peer(owner, layer)) return(owner)
        }
      }
    }
  }
  owner <- .vi_cfg_leaf_owner(winners, path)
  if (.vi_cfg_same_peer(owner, layer)) return(owner)
  NULL
}

.vi_cfg_drop_winners <- function(winners, path) {
  if (!nzchar(path)) return(invisible(NULL))
  # Childless paths have no descendant winner. Remove only the path and its
  # [0] alias. Stale TRUE branch flags take the scan; a missing index does too.
  if (!.vi_cfg_has_branch(winners, path)) {
    .vi_cfg_drop_exact(winners, path)
    return(invisible(NULL))
  }
  keys <- ls(winners, sorted = FALSE)
  if (!length(keys)) return(invisible(NULL))
  drop <- .vi_cfg_keys_match(keys, path)
  if (any(drop)) rm(list = keys[drop], envir = winners)
  leaves <- parent.env(winners)
  if (is.environment(leaves) && !identical(leaves, emptyenv())) {
    lkeys <- ls(leaves, sorted = FALSE)
    if (length(lkeys)) {
      drop_leaves <- .vi_cfg_keys_match(lkeys, path)
      if (any(drop_leaves)) rm(list = lkeys[drop_leaves], envir = leaves)
    }
  }
  invisible(NULL)
}

.vi_cfg_shift_winners <- function(winners, stem, removed) {
  keys <- ls(winners, sorted = FALSE)
  if (!length(keys)) return(invisible(NULL))
  head <- paste0(stem, "[")
  hits <- list()
  for (key in keys) {
    if (!startsWith(key, head)) next
    rest <- substring(key, nchar(head) + 1L)
    if (!grepl("^[0-9]+\\]", rest)) next
    idx <- as.integer(sub("\\].*$", "", rest))
    if (is.na(idx) || idx <= removed) next
    suffix <- substring(rest, nchar(sub("\\].*$", "", rest)) + 2L)
    hits[[length(hits) + 1L]] <- list(
      old = key,
      new = paste0(stem, "[", idx - 1L, "]", suffix),
      idx = idx
    )
  }
  if (!length(hits)) return(invisible(NULL))
  hits <- hits[order(vapply(hits, function(hit) hit$idx, integer(1)))]
  for (hit in hits) {
    .vi_cfg_bind_winner(winners, hit$new, winners[[hit$old]])
    rm(list = hit$old, envir = winners)
  }
  invisible(NULL)
}

.vi_cfg_prefix_winners <- function(dest, source, prefix) {
  nms <- names(source)
  if (is.null(nms)) nms <- character()
  for (i in seq_along(source)) {
    rel <- nms[[i]]
    if (!nzchar(rel)) next
    .vi_cfg_bind_winner(dest, paste0(prefix, ".", rel), source[[i]])
  }
  invisible(dest)
}

.vi_cfg_uncleared <- function(report, path) {
  cleared <- report$cleared
  if (!length(cleared) || !nzchar(path)) return(invisible(NULL))
  drop <- vapply(cleared, function(item) .vi_cfg_key_matches(item, path), logical(1))
  report$cleared <- cleared[!drop]
  invisible(NULL)
}

# Drop only this path and its [0] alias. Child clears stay recorded.
.vi_cfg_uncleared_exact <- function(report, path) {
  cleared <- report$cleared
  if (!length(cleared) || !nzchar(path)) return(invisible(NULL))
  alt <- .vi_cfg_zero_alias(path)
  report$cleared <- cleared[!cleared %in% unique(c(path, alt))]
  invisible(NULL)
}

.vi_cfg_is_cleared <- function(report, path) {
  cleared <- report$cleared
  length(cleared) > 0L && any(vapply(cleared, function(item) .vi_cfg_key_matches(path, item), logical(1)))
}

.vi_cfg_mark_tree <- function(winners, value, path, layer) {
  if (nzchar(path)) .vi_cfg_bind_winner(winners, path, layer)
  if (.vi_cfg_is_tuple_grid(value) || .vi_cfg_is_scalar_array(value)) {
    .vi_cfg_mark_leaf(winners, path)
    return(invisible(NULL))
  }
  if (.vi_cfg_is_object(value)) {
    for (nm in names(value)) {
      child <- if (nzchar(path)) paste0(path, ".", nm) else nm
      .vi_cfg_mark_tree(winners, value[[nm]], child, layer)
    }
  } else if (.vi_cfg_is_unnamed_list(value)) {
    for (i in seq_along(value)) {
      .vi_cfg_mark_tree(winners, value[[i]], paste0(path, "[", i - 1L, "]"), layer)
    }
  }
  invisible(NULL)
}

.vi_cfg_components_of <- function(x) {
  .vi_cfg_is_unnamed_list(x) && (length(x) == 0L || all(vapply(x, function(el) {
    is.null(el) || .vi_cfg_is_object(el) || inherits(el, c("vi_clear", "vi_replace", "vi_null"))
  }, logical(1))))
}

.vi_cfg_note_displacement <- function(report, path, previous, layer) {
  if (is.null(previous) || identical(previous, layer)) return(invisible(NULL))
  if (!.vi_cfg_layer_family(layer) %in% c("user", "series")) return(invisible(NULL))
  .vi_cfg_push(report, "displaced", list(path = path, from = previous, to = layer))
}

.vi_cfg_conflict <- function(report, path, previous, layer, kept, refused) {
  .vi_cfg_push(report, "conflicts", list(
    path = path,
    layer = .vi_cfg_layer_family(layer),
    kept = kept,
    refused = refused,
    sources = c(previous, layer)
  ))
}

.vi_cfg_skip_user <- function(report, path, layer) {
  if (!.vi_cfg_user_owns(report$winners, path)) return(FALSE)
  .vi_cfg_push(report, "displaced", list(path = path, from = "user", to = layer))
  TRUE
}

.vi_cfg_merge_into <- function(base, patch, layer, report, path, respect_user = FALSE) {
  if (inherits(patch, "vi_replace")) patch <- patch$value
  if (is.null(patch) && !nzchar(path)) return(base)
  if (is.list(patch) && !is.data.frame(patch) && length(patch) == 0L &&
      !inherits(patch, c("vi_clear", "vi_null", "vi_replace"))) {
    return(base)
  }
  if (!.vi_cfg_is_object(patch)) {
    .vi_cfg_stop("CONFIG_LAYER", "an option layer must be a named list")
  }
  if (!.vi_cfg_is_object(base)) base <- list()
  components <- .vi_cfg_component_keys()
  for (nm in names(patch)) {
    child <- if (nzchar(path)) paste0(path, ".", nm) else nm
    item <- patch[[nm]]
    previous <- .vi_cfg_winner_at(report$winners, child)
    peer <- if (.vi_cfg_same_peer(previous, layer)) previous else .vi_cfg_peer_under(report$winners, child, layer)
    if (inherits(item, "vi_clear")) {
      if (!is.null(peer) && !.vi_cfg_is_cleared(report, child)) {
        .vi_cfg_conflict(report, child, peer, layer, base[[nm]], "clear")
        next
      }
      if (.vi_cfg_is_cleared(report, child) && !is.null(peer)) next
      if (respect_user && .vi_cfg_skip_user(report, child, layer)) next
      .vi_cfg_drop_winners(report$winners, child)
      base[[nm]] <- NULL
      .vi_cfg_bind_winner(report$winners, child, layer)
      report$cleared <- unique(c(report$cleared, child))
      next
    }
    if (is.null(item) || inherits(item, "vi_null")) {
      if (respect_user && .vi_cfg_skip_user(report, child, layer)) next
      if (!is.null(peer) && !.vi_cfg_is_cleared(report, child) && !is.null(base[[nm]])) {
        .vi_cfg_conflict(report, child, peer, layer, base[[nm]], NULL)
        next
      }
      if (.vi_cfg_is_cleared(report, child) && !is.null(peer)) {
        .vi_cfg_conflict(report, child, peer, layer, "clear", NULL)
        next
      }
      .vi_cfg_drop_winners(report$winners, child)
      .vi_cfg_uncleared(report, child)
      base[nm] <- list(NULL)
      .vi_cfg_bind_winner(report$winners, child, layer)
      .vi_cfg_note_displacement(report, child, previous, layer)
      next
    }
    replacing <- inherits(item, "vi_replace")
    if (replacing) item <- item$value
    if (.vi_cfg_is_cleared(report, child) && .vi_cfg_same_peer(previous, layer)) {
      .vi_cfg_conflict(report, child, previous, layer, "clear", item)
      next
    }
    if (!replacing && nm %in% components && (.vi_cfg_is_object(item) || .vi_cfg_components_of(item))) {
      role <- if (nm %in% .vi_cfg_chr(.vi_cfg_header()$axis_components)) "axis" else if (identical(nm, "series")) "series" else NULL
      merged <- .vi_cfg_merge_component(base[[nm]], item, layer, report, child, role, respect_user)
      .vi_cfg_uncleared_exact(report, child)
      base[nm] <- list(merged)
      next
    }
    if (!replacing && .vi_cfg_is_object(item) && (is.null(base[[nm]]) || .vi_cfg_is_object(base[[nm]]))) {
      if (is.null(base[[nm]]) && respect_user && .vi_cfg_skip_user(report, child, layer)) next
      if (is.null(base[[nm]]) && length(item) == 0L) {
        if (!is.null(peer)) {
          .vi_cfg_conflict(report, child, peer, layer, base[[nm]], item)
          next
        }
        base[nm] <- list(.vi_cfg_copy(item))
        .vi_cfg_mark_tree(report$winners, base[[nm]], child, layer)
        .vi_cfg_note_displacement(report, child, previous, layer)
        next
      }
      if (is.null(base[[nm]])) base[[nm]] <- list()
      base[[nm]] <- .vi_cfg_merge_into(base[[nm]], item, layer, report, child, respect_user)
      next
    }
    if (respect_user && .vi_cfg_skip_user(report, child, layer)) next
    if (!is.null(peer) && !identical(base[[nm]], item)) {
      .vi_cfg_conflict(report, child, peer, layer, base[[nm]], item)
      next
    }
    .vi_cfg_drop_winners(report$winners, child)
    .vi_cfg_uncleared(report, child)
    base[nm] <- list(.vi_cfg_copy(item))
    .vi_cfg_mark_tree(report$winners, base[[nm]], child, layer)
    .vi_cfg_note_displacement(report, child, previous, layer)
  }
  base
}

.vi_cfg_merge_component <- function(base, patch, layer, report, path, role, respect_user = FALSE) {
  patch_object <- .vi_cfg_is_object(patch)
  if (.vi_cfg_is_object(base)) {
    base_elems <- list(base)
  } else if (.vi_cfg_components_of(base)) {
    base_elems <- base
  } else {
    base_elems <- list()
  }
  patch_elems <- if (patch_object) list(patch) else patch
  patch_n <- length(patch_elems)
  keep_n <- patch_n
  if (length(base_elems) > patch_n) {
    extra <- paste0(path, "[", patch_n, "]")
    if (!is.null(.vi_cfg_peer_under(report$winners, extra, layer))) keep_n <- length(base_elems)
  }
  out <- vector("list", keep_n)
  seed <- if (identical(role, "axis")) report$axis_seed else if (identical(role, "series")) report$series_seed else NULL
  for (i in seq_len(patch_n)) {
    el_path <- paste0(path, "[", i - 1L, "]")
    el <- patch_elems[[i]]
    if (is.null(el) || inherits(el, "vi_null")) {
      if (respect_user && .vi_cfg_skip_user(report, el_path, layer)) {
        if (i <= length(base_elems)) out[[i]] <- base_elems[[i]]
        next
      }
      owner <- if (i <= length(base_elems)) .vi_cfg_peer_under(report$winners, el_path, layer) else NULL
      if (!is.null(owner) && i <= length(base_elems) && !is.null(base_elems[[i]])) {
        .vi_cfg_conflict(report, el_path, owner, layer, base_elems[[i]], NULL)
        out[[i]] <- base_elems[[i]]
        next
      }
      .vi_cfg_drop_winners(report$winners, el_path)
      .vi_cfg_uncleared(report, el_path)
      out[i] <- list(NULL)
      .vi_cfg_bind_winner(report$winners, el_path, layer)
      next
    }
    if (inherits(el, "vi_clear")) {
      .vi_cfg_stop("CONFIG_LAYER", "clear a component with a path or omit it; array holes are not shifted")
    }
    if (inherits(el, "vi_replace")) {
      if (respect_user && .vi_cfg_skip_user(report, el_path, layer)) {
        if (i <= length(base_elems)) out[[i]] <- base_elems[[i]]
        next
      }
      if (i <= length(base_elems)) {
        owner <- .vi_cfg_peer_under(report$winners, el_path, layer)
        if (!is.null(owner) && !identical(base_elems[[i]], el$value)) {
          .vi_cfg_conflict(report, el_path, owner, layer, base_elems[[i]], el$value)
          out[[i]] <- base_elems[[i]]
          next
        }
      }
      .vi_cfg_drop_winners(report$winners, el_path)
      .vi_cfg_uncleared(report, el_path)
      out[[i]] <- .vi_cfg_copy(el$value)
      .vi_cfg_mark_tree(report$winners, out[[i]], el_path, layer)
      next
    }
    lower <- if (i <= length(base_elems)) base_elems[[i]] else NULL
    if (is.null(lower) || !.vi_cfg_is_object(lower)) {
      if (is.null(seed) || !length(seed$value)) {
        lower <- list()
      } else {
        lower <- .vi_cfg_copy(seed$value)
        .vi_cfg_prefix_winners(report$winners, seed$winners, el_path)
      }
    }
    out[[i]] <- .vi_cfg_merge_into(
      if (.vi_cfg_is_object(lower)) lower else list(), el, layer, report, el_path, respect_user
    )
    .vi_cfg_bind_winner(report$winners, el_path, layer)
  }
  if (keep_n > patch_n) {
    for (i in (patch_n + 1L):keep_n) out[[i]] <- base_elems[[i]]
  }
  if (patch_object && length(out) == 1L) out[[1L]] else out
}

.vi_cfg_as_theme <- function(theme) {
  if (inherits(theme, "vi_config_theme")) return(theme)
  if (inherits(theme, "vi_theme_spec")) {
    return(vi_config_theme(
      option = theme$options,
      axis = theme$axis,
      series = theme$series,
      name = theme$preset
    ))
  }
  if (.vi_cfg_is_object(theme)) return(vi_config_theme(option = theme))
  .vi_cfg_stop("CONFIG_THEME", "theme must be vi_config_theme(), vi_theme(), or a named option list")
}

.vi_cfg_theme_parents <- function(extends) {
  if (is.null(extends)) return(list())
  if (inherits(extends, c("vi_config_theme", "vi_theme_spec")) || .vi_cfg_is_object(extends)) {
    return(list(extends))
  }
  if (is.list(extends)) return(extends)
  .vi_cfg_stop("CONFIG_THEME", "extends must be a theme or a list of themes")
}

.vi_cfg_accumulate_roles <- function(roles, theme, axis_report, series_report, stack = character(), depth = 0L) {
  if (depth > 12L) .vi_cfg_stop("CONFIG_THEME", "theme inheritance is deeper than 12")
  theme <- .vi_cfg_as_theme(theme)
  if (!is.null(theme$name)) {
    if (theme$name %in% stack) .vi_cfg_stop("CONFIG_THEME", paste("theme cycle at", theme$name))
    stack <- c(stack, theme$name)
  }
  for (parent in .vi_cfg_theme_parents(theme$extends)) {
    roles <- .vi_cfg_accumulate_roles(roles, parent, axis_report, series_report, stack, depth + 1L)
  }
  if (length(theme$axis)) roles$axis <- .vi_cfg_merge_into(roles$axis, theme$axis, "theme", axis_report, "")
  if (length(theme$series)) roles$series <- .vi_cfg_merge_into(roles$series, theme$series, "theme", series_report, "")
  roles
}

.vi_cfg_apply_theme_option <- function(option, theme, report, stack = character(), depth = 0L) {
  if (depth > 12L) .vi_cfg_stop("CONFIG_THEME", "theme inheritance is deeper than 12")
  theme <- .vi_cfg_as_theme(theme)
  if (!is.null(theme$name)) {
    if (theme$name %in% stack) .vi_cfg_stop("CONFIG_THEME", paste("theme cycle at", theme$name))
    stack <- c(stack, theme$name)
  }
  for (parent in .vi_cfg_theme_parents(theme$extends)) {
    option <- .vi_cfg_apply_theme_option(option, parent, report, stack, depth + 1L)
  }
  .vi_cfg_merge_into(option, theme$option, "theme", report, "")
}

.vi_cfg_apply_family <- function(option, family, report, depth = 0L) {
  if (is.null(family)) return(option)
  if (is.character(family) && length(family) == 1L) family <- vi_config_family(family)
  if (!inherits(family, "vi_config_family")) {
    .vi_cfg_stop("CONFIG_FAMILY", "family must be a family name or vi_config_family()")
  }
  if (depth > 12L) .vi_cfg_stop("CONFIG_FAMILY", "family inheritance is deeper than 12")
  if (!is.null(family$extends)) option <- .vi_cfg_apply_family(option, family$extends, report, depth + 1L)
  if (!is.null(family$preset)) option <- .vi_cfg_merge_into(option, family$preset, "family", report, "")
  if (!is.null(family$option)) option <- .vi_cfg_merge_into(option, family$option, "family-option", report, "")
  option
}

.vi_cfg_box <- function(x, class_name, label) {
  if (is.null(x)) return(list())
  if (inherits(x, class_name)) return(list(x))
  if (is.list(x) && !is.data.frame(x) && (length(x) == 0L || all(vapply(x, inherits, logical(1), what = class_name)))) {
    return(unname(x))
  }
  .vi_cfg_stop("CONFIG_LAYER", paste(label, "must be one record or a list of records"))
}

.vi_cfg_normalize_defaults <- function(defaults) {
  if (isFALSE(defaults)) return(list(option = list(), axis = list(), series = list()))
  if (is.null(defaults)) defaults <- vi_presentation_defaults()
  if (inherits(defaults, "vi_config_defaults")) {
    return(list(option = defaults$option, axis = defaults$axis, series = defaults$series))
  }
  if (.vi_cfg_is_object(defaults)) return(list(option = defaults, axis = list(), series = list()))
  .vi_cfg_stop("CONFIG_LAYER", "defaults must be NULL, FALSE, a named list, or vi_presentation_defaults()")
}

.vi_cfg_parse_path <- function(path) {
  ok <- grepl("^[A-Za-z_][A-Za-z0-9_]*(\\[[0-9]+\\])?(\\.[A-Za-z_][A-Za-z0-9_]*(\\[[0-9]+\\])?)*$", path)
  if (!ok) .vi_cfg_stop("CONFIG_PATH", paste("cannot parse option path", path))
  lapply(strsplit(path, ".", fixed = TRUE)[[1]], function(part) {
    if (!grepl("[", part, fixed = TRUE)) return(list(key = part, index = NA_integer_))
    list(
      key = sub("\\[[0-9]+\\]$", "", part),
      index = as.integer(sub("^.*\\[([0-9]+)\\]$", "\\1", part))
    )
  })
}

.vi_cfg_user_owns <- function(winners, path) {
  if (.vi_cfg_family_under(winners, path, "user")) {
    keys <- ls(winners, sorted = FALSE)
    if (length(keys)) {
      hits <- .vi_cfg_keys_match(keys, path)
      if (any(hits) && any(vapply(keys[hits], function(key) identical(.vi_cfg_layer_family(winners[[key]]), "user"), logical(1)))) {
        return(TRUE)
      }
    }
  } else {
    exact <- .vi_cfg_winner_at(winners, path)
    if (!is.null(exact) && identical(.vi_cfg_layer_family(exact), "user")) return(TRUE)
  }
  owner <- .vi_cfg_leaf_owner(winners, path)
  !is.null(owner) && identical(.vi_cfg_layer_family(owner), "user")
}

.vi_cfg_remove_at <- function(option, steps, state = NULL) {
  if (!length(steps) || is.null(option)) return(option)
  step <- steps[[1]]
  if (!.vi_cfg_is_object(option) || is.null(option[[step$key]]) && !(step$key %in% names(option))) {
    return(option)
  }
  if (length(steps) == 1L && is.na(step$index)) {
    option[[step$key]] <- NULL
    if (!is.null(state)) state$changed <- TRUE
    return(option)
  }
  node <- option[[step$key]]
  if (is.null(node)) return(option)
  if (!is.na(step$index)) {
    elements <- if (.vi_cfg_is_object(node)) list(node) else if (.vi_cfg_is_unnamed_list(node)) node else NULL
    if (is.null(elements)) return(option)
    at <- step$index + 1L
    if (at < 1L || at > length(elements)) return(option)
    if (length(steps) == 1L) {
      elements <- elements[-at]
      option[step$key] <- list(if (.vi_cfg_is_object(node) && length(elements) == 1L) elements[[1]] else elements)
      if (!is.null(state)) {
        state$removed <- TRUE
        state$changed <- TRUE
      }
      return(option)
    }
    elements[[at]] <- .vi_cfg_remove_at(elements[[at]], steps[-1], state)
    option[step$key] <- list(if (.vi_cfg_is_object(node)) elements[[1]] else elements)
    return(option)
  }
  # series.name is the first element only. Later elements stay.
  if (length(steps) > 1L && step$key %in% .vi_cfg_component_keys() && .vi_cfg_is_unnamed_list(node)) {
    if (!length(node)) return(option)
    node[[1L]] <- .vi_cfg_remove_at(node[[1L]], steps[-1], state)
    option[step$key] <- list(node)
    return(option)
  }
  option[[step$key]] <- .vi_cfg_remove_at(node, steps[-1], state)
  option
}

.vi_cfg_apply_clear <- function(option, paths, report) {
  steps_list <- lapply(paths, .vi_cfg_parse_path)
  depth <- vapply(steps_list, length, integer(1))
  tip <- vapply(steps_list, function(steps) {
    idx <- steps[[length(steps)]]$index
    if (is.na(idx)) -1L else idx
  }, integer(1))
  for (path in paths[order(depth, tip, decreasing = TRUE)]) {
    steps <- .vi_cfg_parse_path(path)
    owned <- .vi_cfg_user_owns(report$winners, path)
    state <- new.env(parent = emptyenv())
    state$removed <- FALSE
    state$changed <- FALSE
    option <- .vi_cfg_remove_at(option, steps, state)
    if (!isTRUE(state$changed)) next
    if (owned) .vi_cfg_conflict(report, path, "user", "clear", "clear", "user")
    .vi_cfg_drop_winners(report$winners, path)
    .vi_cfg_bind_winner(report$winners, path, "clear")
    report$cleared <- unique(c(report$cleared, path))
    last <- steps[[length(steps)]]
    if (isTRUE(state$removed) && !is.na(last$index)) {
      parent_steps <- steps[-length(steps)]
      parent <- if (!length(parent_steps)) {
        last$key
      } else {
        paste0(paste(vapply(parent_steps, function(step) {
          if (is.na(step$index)) step$key else paste0(step$key, "[", step$index, "]")
        }, character(1)), collapse = "."), ".", last$key)
      }
      .vi_cfg_shift_winners(report$winners, parent, last$index)
    }
  }
  option
}

.vi_cfg_series_elements <- function(series) {
  if (.vi_cfg_is_object(series)) {
    list(elements = list(series), object = TRUE)
  } else if (.vi_cfg_is_unnamed_list(series)) {
    list(elements = series, object = FALSE)
  } else {
    list(elements = list(), object = FALSE)
  }
}

.vi_cfg_match_series <- function(elements, target, by) {
  if (identical(by, "index") || (identical(by, "auto") && is.numeric(target))) {
    ok <- is.numeric(target) && length(target) == 1L && !is.na(target) && is.finite(target) &&
      target >= 0 && target == floor(target) && target <= .Machine$integer.max
    if (!ok) return(NA_integer_)
    at <- as.integer(target) + 1L
    if (is.na(at) || at < 1L || at > length(elements)) return(NA_integer_)
    return(at)
  }
  take <- function(field) {
    vapply(elements, function(el) {
      value <- el[[field]]
      if (is.character(value) && length(value) == 1L && !is.na(value)) value else NA_character_
    }, character(1))
  }
  if (identical(by, "id")) {
    hit <- which(take("id") == target)
  } else if (identical(by, "name")) {
    hit <- which(take("name") == target)
  } else {
    hit <- which(take("name") == target)
    if (!length(hit)) hit <- which(take("id") == target)
  }
  if (length(hit) == 1L) hit else as.integer(hit)
}

.vi_cfg_apply_series <- function(option, overrides, report) {
  if (!length(overrides)) return(option)
  found <- option[["series"]]
  if (is.null(found)) {
    for (override in overrides) {
      .vi_cfg_push(report, "invalid", list(path = "series", reason = "series override has no series to modify"))
    }
    return(option)
  }
  boxed <- .vi_cfg_series_elements(found)
  elements <- boxed$elements
  for (override in overrides) {
    at <- .vi_cfg_match_series(elements, override$target, override$by)
    label <- if (is.numeric(override$target)) as.character(override$target) else override$target
    if (length(at) != 1L || is.na(at[[1L]])) {
      reason <- if (length(at) > 1L) {
        "series override target is ambiguous"
      } else {
        "series override target was not found"
      }
      .vi_cfg_push(report, "invalid", list(path = paste0("series:", label), reason = reason))
      next
    }
    el_path <- paste0("series[", at - 1L, "]")
    elements[[at]] <- .vi_cfg_merge_into(
      elements[[at]], override$option, paste0("series:", label), report, el_path, respect_user = TRUE
    )
  }
  option[c("series")] <- list(if (boxed$object && length(elements) == 1L) elements[[1L]] else elements)
  option
}

.vi_cfg_scan_null <- function(value, path, acc) {
  if (is.null(value)) {
    if (nzchar(path)) acc <- c(acc, path)
    return(acc)
  }
  if (!is.list(value)) return(acc)
  if (.vi_cfg_is_tuple_grid(value) || .vi_cfg_is_scalar_array(value)) return(acc)
  if (.vi_cfg_is_object(value)) {
    for (nm in names(value)) {
      item <- value[[nm]]
      if (!is.null(item) && !is.list(item)) next
      child <- if (nzchar(path)) paste0(path, ".", nm) else nm
      if (is.null(item)) acc <- c(acc, child) else acc <- .vi_cfg_scan_null(item, child, acc)
    }
  } else if (.vi_cfg_is_unnamed_list(value)) {
    for (i in seq_along(value)) acc <- .vi_cfg_scan_null(value[[i]], paste0(path, "[", i - 1L, "]"), acc)
  }
  acc
}

# htmlwidgets unboxes a length-one atomic. A keyed column of one value has to
# be a one-element list before the wire is written, after schema validation
# has accepted the scalar.
.vi_cfg_seal_columns <- function(source) {
  if (!.vi_cfg_is_object(source)) return(source)
  for (nm in names(source)) {
    if (.vi_cfg_is_object(source[[nm]])) return(source)
  }
  for (nm in names(source)) {
    column <- source[[nm]]
    if (is.atomic(column) && length(column) == 1L && !inherits(column, "JS_EVAL")) {
      boxed <- vector("list", 1L)
      boxed[[1L]] <- column
      source[[nm]] <- boxed
    }
  }
  source
}

.vi_cfg_seal_datasets <- function(dataset) {
  if (is.null(dataset)) return(dataset)
  if (is.list(dataset) && !is.null(dataset[["source"]])) {
    dataset[["source"]] <- .vi_cfg_seal_columns(dataset[["source"]])
    return(dataset)
  }
  if (is.list(dataset) && !.vi_cfg_is_object(dataset)) {
    for (i in seq_along(dataset)) {
      dataset[[i]] <- .vi_cfg_seal_datasets(dataset[[i]])
    }
  }
  dataset
}

.vi_cfg_finish <- function(report, option, on_conflict, on_invalid) {
  explicit_null <- .vi_cfg_scan_null(option, "", character())
  out <- .vi_cfg_report_list(report, explicit_null)
  lines <- character()
  if (identical(on_conflict, "refuse") && length(out$conflicts)) {
    lines <- c(lines, paste(vapply(out$conflicts, function(item) {
      paste0(item$path, " [", item$layer, "]")
    }, character(1)), collapse = "; "))
  }
  if (identical(on_invalid, "refuse") && length(out$invalid)) {
    lines <- c(lines, paste(vapply(out$invalid, function(item) {
      paste(item$path, item$reason)
    }, character(1)), collapse = "; "))
  }
  if (length(lines)) {
    code <- if (length(out$invalid) && identical(on_invalid, "refuse")) "CONFIG_INVALID" else "CONFIG_CONFLICT"
    if (length(out$conflicts) && identical(on_conflict, "refuse") && length(out$invalid) && identical(on_invalid, "refuse")) {
      code <- "CONFIG_CONFLICT"
    }
    .vi_cfg_stop(code, paste(lines, collapse = " | "))
  }
  list(option = option, report = structure(out, class = c("vi_config_report", "list")))
}

#' Resolve a native ECharts option from layered configuration.
#'
#' Precedence, highest first: \code{clear}, the user option, series overrides,
#' the chart family, reusable fragments, the theme, then defaults. An absent
#' path can be filled by a lower layer. An explicit NULL is sent as JSON null
#' and is not filled. \code{vi_clear()} and \code{clear} remove a path. Two
#' reusable fragments, or two series overrides, that disagree on one path
#' conflict. Unknown schema keys and schema type mismatches follow
#' \code{on_invalid}. The resolved list is a native option for \code{vi_chart()}
#' and \code{vi_render()}. This function does not change the renderer.
#'
#' @param user Explicit native option. NULL inside a named list is explicit null.
#' @param series One \code{vi_series_override()} or a list of them.
#' @param family A family name or \code{vi_config_family()}.
#' @param reusable One \code{vi_config_reuse()} or a list of them, in order.
#' @param theme A \code{vi_config_theme()}, \code{vi_theme()}, or named option list.
#' @param defaults \code{NULL} uses \code{vi_presentation_defaults()}.
#'   \code{FALSE} applies no defaults.
#' @param clear Character paths to remove after the other layers. Indexes are
#'   0-based, as in \code{series[0].itemStyle.color}.
#' @param on_conflict,on_invalid \code{"refuse"} or \code{"report"}.
#' @param allow_unknown Keep keys the schema does not list and report them.
#'   Known fields still use their declared type.
#' @return A \code{vi_resolved_config} list with \code{option} and \code{report}.
vi_resolve_config <- function(user = list(),
                              series = NULL,
                              family = NULL,
                              reusable = NULL,
                              theme = NULL,
                              defaults = NULL,
                              clear = NULL,
                              on_conflict = c("refuse", "report"),
                              on_invalid = c("refuse", "report"),
                              allow_unknown = FALSE) {
  on_conflict <- match.arg(on_conflict)
  on_invalid <- match.arg(on_invalid)
  if (!is.logical(allow_unknown) || length(allow_unknown) != 1L || is.na(allow_unknown)) {
    .vi_cfg_stop("CONFIG_SCHEMA", "allow_unknown must be TRUE or FALSE")
  }
  if (is.null(user)) user <- list()
  vi_reject_foreign(user)
  .vi_cfg_check_object(user, "user option")
  user <- .vi_cfg_copy(user)
  defaults <- .vi_cfg_normalize_defaults(defaults)
  fragments <- .vi_cfg_box(reusable, "vi_config_reuse", "reusable")
  overrides <- .vi_cfg_box(series, "vi_series_override", "series")
  if (!is.null(clear)) {
    if (!is.character(clear) || !length(clear) || anyNA(clear) || any(!nzchar(clear))) {
      .vi_cfg_stop("CONFIG_PATH", "clear must be nonempty option paths")
    }
    clear <- unique(clear)
    lapply(clear, .vi_cfg_parse_path)
  } else {
    clear <- character()
  }
  report <- .vi_cfg_report_new()
  axis_report <- .vi_cfg_report_new()
  series_report <- .vi_cfg_report_new()
  roles <- list(
    axis = .vi_cfg_merge_into(list(), defaults$axis, "defaults", axis_report, ""),
    series = .vi_cfg_merge_into(list(), defaults$series, "defaults", series_report, "")
  )
  option <- .vi_cfg_merge_into(list(), defaults$option, "defaults", report, "")
  if (!is.null(theme)) {
    roles <- .vi_cfg_accumulate_roles(roles, theme, axis_report, series_report)
  }
  report$axis_seed <- if (length(roles$axis)) list(value = roles$axis, winners = as.list(axis_report$winners)) else NULL
  report$series_seed <- if (length(roles$series)) list(value = roles$series, winners = as.list(series_report$winners)) else NULL
  if (!is.null(theme)) option <- .vi_cfg_apply_theme_option(option, theme, report)
  for (fragment in fragments) {
    option <- .vi_cfg_merge_into(option, fragment$option, paste0("reusable:", fragment$id), report, "")
  }
  option <- .vi_cfg_apply_family(option, family, report)
  option <- .vi_cfg_merge_into(option, user, "user", report, "")
  option <- .vi_cfg_apply_series(option, overrides, report)
  if (length(clear)) option <- .vi_cfg_apply_clear(option, clear, report)
  # The chart preview reads theme tokens from a scratch merge. It is not the
  # option returned to the caller. The following resolve validates that option.
  # Direct vi_resolve_config() calls always validate.
  if (!isTRUE(.vi_cfg_env$preview_merge)) {
    .vi_cfg_validate_root(option, .vi_cfg_validation_schema(), report, allow_unknown)
  }
  if (!is.null(option[["dataset"]])) {
    option["dataset"] <- list(.vi_cfg_seal_datasets(option[["dataset"]]))
  }
  finished <- .vi_cfg_finish(report, option, on_conflict, on_invalid)
  structure(list(
    contract = "plotengine.config",
    version = "0.3.0",
    option = finished$option,
    report = finished$report
  ), class = c("vi_resolved_config", "list"))
}

print.vi_resolved_config <- function(x, ...) {
  cat(
    "vi_resolved_config 0.3.0\n",
    "conflicts: ", length(x$report$conflicts),
    "  invalid: ", length(x$report$invalid),
    "  cleared: ", length(x$report$cleared),
    "  explicit null: ", length(x$report$explicit_null),
    "\n",
    sep = ""
  )
  invisible(x)
}

print.vi_config_report <- function(x, ...) {
  cat(
    "vi_config_report\n",
    "conflicts: ", length(x$conflicts),
    "  invalid: ", length(x$invalid),
    "  unknown: ", length(x$unknown),
    "\n",
    sep = ""
  )
  invisible(x)
}
