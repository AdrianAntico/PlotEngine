# Multiple supplied intervals, using the existing uncertainty painter unchanged.
# Codex-approved adapter seam; no quantiles, distributions or interval inference.
vi_interval_fan <- function(data,x,y,intervals,x_type=c("value","time"),
                            title=NULL,palette=c("#64748b","#2563eb","#0e7490"),
                            line_color="#172554",line_width=2,connect=TRUE,
                            native=list(),controls=NULL,metadata=list()) {
  if(inherits(data,"vi_prepared_data")) {
    if(length(metadata)).vi_data_stop("METADATA_REPLACEMENT","metadata","prepared input retains its metadata")
  } else data <- vi_data_snapshot(data,metadata)
  .vi_chart_structure(data)
  x_type <- match.arg(x_type)
  if(!is.character(intervals)||!length(intervals)||anyNA(intervals)||
     any(!nzchar(intervals))||anyDuplicated(intervals))
    .vi_data_stop("FAN_INTERVALS","intervals","select unique supplied interval ids in back-to-front display order")
  if(!is.character(palette)||!length(palette)||anyNA(palette)||any(!nzchar(palette)))
    .vi_data_stop("FAN_PALETTE","palette","supply at least one display color")
  if(!.vi_scalar_text(line_color)||!is.numeric(line_width)||length(line_width)!=1L||
     is.na(line_width)||!is.finite(line_width)||line_width<0)
    .vi_data_stop("FAN_STYLE","line_color/line_width","supply a color and finite nonnegative line width")
  records <- data$metadata$uncertainty
  ids <- vapply(records,function(u)u$id,character(1))
  selected <- match(intervals,ids)
  if(anyNA(selected)||anyDuplicated(ids))
    .vi_data_stop("FAN_INTERVALS","intervals","each id must identify exactly one supplied uncertainty record")
  series <- list();labels <- character(length(intervals));option <- NULL
  # Only the small metadata list is varied. The caller's table is read without
  # copying or rewriting it; the renderer receives independent scalar records.
  for(i in seq_along(selected)) {
    view <- data;u <- records[[selected[i]]];view$metadata$uncertainty <- list(u)
    s <- list(x=x,y=y,interval=u$id,x_type=x_type,connect=connect,group=NULL,
              title=title,options=list(),controls=controls)
    glyph <- .vi_uncertainty_option(view,s)
    if(is.null(option))option <- glyph
    label <- paste0(u$id," (",u$kind,if(is.null(u$level))"; level unspecified" else paste0("; ",format(100*u$level,trim=TRUE),"%"),")")
    labels[i] <- label
    additions <- glyph$series[seq_len(length(glyph$series)-1L)]
    for(j in seq_along(additions)) {
      additions[[j]]$id <- paste0("fan-",i,"-",j)
      additions[[j]]$name <- label
      additions[[j]]$itemStyle <- list(color=palette[(i-1L)%%length(palette)+1L])
      additions[[j]]$z <- i
    }
    series <- c(series,additions)
  }
  estimate <- option$series[[length(option$series)]]
  estimate$id <- "fan-estimate";estimate$name <- y
  estimate$encode <- list(x=0L,y=1L)
  estimate$data <- lapply(seq_len(nrow(data$data)),function(i)list(data$data[[x]][i],data$data[[y]][i]))
  estimate$lineStyle <- list(color=line_color,width=line_width)
  estimate$itemStyle <- list(color=line_color);estimate$z <- length(intervals)+1L
  option$series <- c(series,list(estimate));option$animation <- FALSE
  option$legend <- list(data=as.list(c(labels,y)),top=64,type="scroll")
  option$title$subtext <- paste(.vi_plot_caption(data),
    if(connect)"Supplied intervals; straight adjacent-row bands; no quantile estimation" else "Supplied intervals; separate endpoints; no interpolation",sep="\n")
  option$grid <- list(left=35,right=28,top=112,bottom=55,containLabel=TRUE)
  m <- data$metadata
  m$fan <- list(x=x,y=y,displayed_intervals=intervals,
    not_displayed_intervals=ids[!ids%in%intervals],input_rows=seq_len(nrow(data$data)),
    draw_order="supplied interval order, back to front; no nesting inferred",
    connection=if(connect)"straight adjacent supplied rows; missing endpoints or estimate break bands" else "none",
    meaning="upstream interval kind, level, endpoints and target retained; no estimation")
  .vi_scientific_finish(option,native,controls,m)
}
