# Supplied holding times and display-only change marks for an existing player.
# A holding is one caller-supplied dwell per state. It is never the difference
# of timestamps. A change mark compares supplied rows with the previous state
# in the same scenario. It is not a measurement or a transition probability.

.vi_frame_holdings <- function(frames, holding) {
  if(is.null(holding)) return(NULL)
  if(!is.character(holding)||length(holding)!=1L||is.na(holding)||!nzchar(holding))
    stop("VI_HOLDING: name one supplied duration column", call.=FALSE)
  f <- .vi_frame_source(frames)
  d <- f$prepared$data
  if(!holding %in% names(d)) stop("VI_HOLDING: the named duration column is not in the supplied table", call.=FALSE)
  v <- d[[holding]]
  if(!.vi_plain_numeric(v)) stop("VI_HOLDING: the duration column must be plain numeric milliseconds", call.=FALSE)
  n <- nrow(f$frame_keys)
  out <- numeric(n)
  for(i in seq_len(n)) {
    rows <- f$rows[[i]]
    if(!length(rows)) stop("VI_HOLDING: an empty supplied state has no holding value", call.=FALSE)
    piece <- v[rows]
    if(any(!is.finite(piece))) stop("VI_HOLDING: each supplied holding must be finite", call.=FALSE)
    if(length(unique(piece))!=1L) stop("VI_HOLDING: one holding per supplied state; rows in a state disagree", call.=FALSE)
    if(piece[[1L]]<16) stop("VI_HOLDING: supplied holding must be at least 16 ms; the player does not shorten it", call.=FALSE)
    out[[i]] <- piece[[1L]]
  }
  out
}

.vi_same_supplied <- function(a, b) {
  if(is.numeric(a)||is.numeric(b)) {
    an <- is.na(a); bn <- is.na(b)
    return((an & bn & (is.nan(a)==is.nan(b))) | (!an & !bn & a==b))
  }
  (is.na(a) & is.na(b)) | (!is.na(a) & !is.na(b) & a==b)
}

.vi_key_label <- function(dt, cols) {
  if(!nrow(dt)||!length(cols)) return(character())
  out <- as.character(dt[[cols[[1L]]]])
  if(length(cols)==1L) return(out)
  for(k in cols[-1L]) out <- paste(out, as.character(dt[[k]]), sep=" | ")
  out
}

.vi_frame_changes <- function(frames, holding) {
  f <- .vi_frame_source(frames)
  if(!inherits(f,"vi_supplied_frames")) return(NULL)
  d <- f$prepared$data
  n <- nrow(f$frame_keys)
  nav <- .vi_frame_navigation(frames, "auto", "time")
  previous <- rep(NA_integer_, n)
  for(q in nav$positions) {
    idx <- unlist(q, use.names=FALSE)
    if(length(idx)>=2L) previous[idx[-1L]] <- idx[-length(idx)]
  }
  key_cols <- f$keys
  skip <- unique(c(f$frame, f$scenario, key_cols, if(is.character(holding)) holding else NULL))
  comparable <- names(d)[vapply(names(d), function(nm) {
    if(nm %in% skip) return(FALSE)
    v <- d[[nm]]
    if(.vi_plain_numeric(v)) return(TRUE)
    (is.character(v)||is.factor(v)) && is.null(dim(v))
  }, logical(1))]
  records <- vector("list", n)
  for(i in seq_len(n)) {
    rows <- f$rows[[i]]
    cur <- if(length(rows)) data.table::copy(data.table::as.data.table(d[rows])) else data.table::data.table()
    # A repeated key has no supplied pairing. Refuse rather than invent one.
    if(length(key_cols)&&nrow(cur)&&anyDuplicated(cur, by=key_cols))
      stop("VI_EMPHASIS: an entity key repeats inside a supplied state; no row pairing is inferred", call.=FALSE)
    if(nrow(cur)) cur[, .vi_here := seq_len(.N)]
    prev_i <- previous[[i]]
    record <- list(meaning="Display comparison with the previous supplied state in this scenario. Not a measurement, forecast, or transition probability.",
      previous=if(is.na(prev_i)) NULL else as.integer(prev_i), changed=character(), appeared=character(), departed=character(),
      changed_rows=integer(), appeared_rows=integer())
    if(is.na(prev_i)||!length(key_cols)) { records[[i]] <- record; next }
    prows <- f$rows[[prev_i]]
    prev <- if(length(prows)) data.table::copy(data.table::as.data.table(d[prows])) else data.table::data.table()
    if(!nrow(cur)&&!nrow(prev)) { records[[i]] <- record; next }
    if(!nrow(prev)) {
      record$appeared <- .vi_key_label(cur, key_cols)
      record$appeared_rows <- seq_len(nrow(cur))
      records[[i]] <- record
      next
    }
    if(!nrow(cur)) {
      record$departed <- .vi_key_label(prev, key_cols)
      records[[i]] <- record
      next
    }
    if(length(key_cols)&&anyDuplicated(prev, by=key_cols))
      stop("VI_EMPHASIS: an entity key repeats inside a supplied state; no row pairing is inferred", call.=FALSE)
    prev[, .vi_there := seq_len(.N)]
    joined <- merge(cur, prev, by=key_cols, all=TRUE, suffixes=c("", ".prev"), sort=FALSE)
    here <- joined$.vi_here
    there <- joined$.vi_there
    appeared <- !is.na(here) & is.na(there)
    departed <- is.na(here) & !is.na(there)
    both <- !is.na(here) & !is.na(there)
    changed <- rep(FALSE, nrow(joined))
    if(any(both)&&length(comparable)) {
      for(nm in comparable) {
        left <- joined[[nm]]; right <- joined[[paste0(nm, ".prev")]]
        if(is.null(left)||is.null(right)) next
        changed <- changed | (both & !.vi_same_supplied(left, right))
      }
    }
    lab <- .vi_key_label(joined, key_cols)
    record$changed <- unname(lab[changed])
    record$appeared <- unname(lab[appeared])
    record$departed <- unname(lab[departed])
    record$changed_rows <- as.integer(here[changed])
    record$appeared_rows <- as.integer(here[appeared])
    records[[i]] <- record
  }
  records
}

.vi_change_public <- function(record) {
  list(meaning=record$meaning, previous=record$previous, changed=as.list(record$changed),
       appeared=as.list(record$appeared), departed=as.list(record$departed))
}

.vi_attach_change <- function(chart, record) {
  public <- .vi_change_public(record)
  if(inherits(chart,"vi_visualization")) chart$prepared$metadata$display_change <- public
  else if(is.list(chart$metadata)) chart$metadata$display_change <- public
  chart
}

.vi_option_add_series <- function(option, series) {
  if(is.null(series)||is.null(option)) return(option)
  existing <- option$series
  if(is.null(existing)) option$series <- list(series)
  else if(is.list(existing)&&!is.null(existing$type)) option$series <- list(existing, series)
  else option$series <- c(existing, list(series))
  option
}

.vi_change_series <- function(chart, record, option) {
  if(!inherits(chart,"vi_visualization")||is.null(record)) return(NULL)
  s <- chart$specification
  if(is.null(s$x)||!length(s$y)) return(NULL)
  d <- chart$prepared$data
  if(!s$x %in% names(d)||!all(s$y %in% names(d))) return(NULL)
  idx <- unique(c(record$changed_rows, record$appeared_rows))
  idx <- idx[!is.na(idx)]
  if(!length(idx)) return(NULL)
  horizontal <- isTRUE(s$orientation=="horizontal") || isTRUE(s$configuration$orientation=="horizontal")
  pts <- list()
  for(i in idx) for(y in s$y) {
    xv <- d[[s$x]][i]; yv <- d[[y]][i]
    if(is.numeric(yv)&&!is.finite(yv)) next
    if(is.numeric(xv)&&!is.finite(xv)) next
    if(is.na(xv)||is.na(yv)) next
    pts[[length(pts)+1L]] <- if(horizontal) list(yv, xv) else list(xv, yv)
  }
  if(!length(pts)) return(NULL)
  ink <- option$color
  if(is.list(ink)) ink <- unlist(ink, use.names=FALSE)
  if(!is.character(ink)||!length(ink)||is.na(ink[[1L]])||!nzchar(ink[[1L]])) ink <- "#b45309"
  list(id="vi:change", name="Changed since previous state", type="scatter", symbol="circle", symbolSize=18, z=10,
    itemStyle=list(color="transparent", borderWidth=2, borderColor=ink[[1L]]), data=pts,
    tooltip=list(formatter="Changed since the previous supplied state in this scenario. Display mark only; the supplied value is unchanged."),
    emphasis=list(focus="self"))
}
