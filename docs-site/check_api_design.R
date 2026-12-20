# Parse only. Do not evaluate example code or require installed packages.
args <- commandArgs(TRUE)
engine <- args[[2]]
limits <- switch(engine,
  DiagramEngine = c(Scene3D=0, Node=2, Edge=4),
  TextEngine = c(Metric=0, Reference=0, Disclosure=0, Citation=0,
                 Footnote=0, Image=0, Link=0, Code=0), numeric())
op <- function(x) {
  if (is.symbol(x)) return(as.character(x))
  if (is.call(x) && as.character(x[[1]])[1] %in% c("::", "$")) return(as.character(x[[3]]))
  ""
}
direct <- function(value, key) {
  if (is.null(value)) return(TRUE)
  if (!is.call(value)) return(FALSE)
  what <- op(value[[1]])
  if (what == "if") return(all(vapply(as.list(value)[-(1:2)], direct, logical(1), key)))
  what == key
}
walk <- function(x) {
  if (!is.call(x) && !is.pairlist(x)) return()
  what <- if (is.call(x)) op(x[[1]]) else ""
  fields <- as.list(x)
  if (is.call(x)) fields <- fields[-1]
  keys <- names(fields)
  if (is.null(keys)) keys <- rep("", length(fields))
  vector_roles <- c("SeriesParams","GraphicParams","DataParams","ColorStopsParams",
                    "VisualMapParams","LinksParams","EdgesParams")
  if (what %in% vector_roles && "ComponentsParams" %in% keys) {
    group <- fields[["ComponentsParams"]]
    if (is.call(group) && length(group) == 2L && is.call(group[[2]])) {
      child <- group[[2]]
      if (op(child[[1]]) == what || (op(child[[1]]) == "list" && length(child) == 2L))
        fail(paste("remove the single-item", what, "wrapper"))
    }
  }
  if (what %in% c("lapply","Map","sapply") && length(x) >= 3L) {
    fun <- if (what == "Map") x[[2]] else x[[3]]
    if (is.call(fun) && op(fun[[1]]) == "function") {
      body <- fun[[3]]
      if (is.call(body) && op(body[[1]]) == "{" && length(body) == 2L) body <- body[[2]]
      if (is.call(body) && op(body[[1]]) %in% vector_roles)
        fail(paste("vectorize repeated", op(body[[1]]), "fields"))
    }
  }
  limit <- if (what %in% names(limits)) limits[[what]] else Inf
  if (endsWith(what, "Params") && what != "ComponentsParams") limit <- 0
  if (is.finite(limit)) {
    omitted <- vapply(fields, function(f) identical(f, quote(expr=)) ||
                      identical(f, quote(...)), logical(1))
    if (sum(keys == "" & !omitted) > limit) fail(paste("name the arguments to", what))
  }
  for (i in seq_along(fields)) {
    key <- keys[i]
    if (is.call(x) && ((grepl("^[A-Z]", what) && endsWith(key, "_params")) ||
        (endsWith(key, "Params") && !grepl("^[A-Z][a-zA-Z0-9]*Params$", key))))
      fail(paste("use a PascalCase Params name instead of", key))
    if (is.call(x) && endsWith(key, "Params") && !direct(fields[[i]], key))
      fail(sprintf("use %s = %s(...) directly", key, key))
    walk(fields[[i]])
  }
}
bad <- FALSE
fail <- function(msg) {
  cat(sprintf("%s:%d: %s\n", header[1], line, msg))
  bad <<- TRUE
}
controls <- c(
  "rows <- lapply(xs, function(i) GraphicParams(x=i))" = FALSE,
  "SeriesParams(ComponentsParams=ComponentsParams(items=list(SeriesParams(type='line'))))" = FALSE,
  "SeriesParams(ComponentsParams=ComponentsParams(SeriesParams(type='line')))" = FALSE,
  "VisualMapParams(ComponentsParams=ComponentsParams(items=lapply(ids,function(i) VisualMapParams(min=i))))" = FALSE,
  "SeriesParams(type='line',data=perTarget(values=observations))" = TRUE,
  "Chart(GraphicParams=ComponentsParams(GraphicParams()))" = FALSE,
  "Chart(GraphicParams=do.call(ComponentsParams, marks))" = FALSE,
  "Chart(GraphicParams=GraphicParams(ComponentsParams=ComponentsParams(items=marks)))" = TRUE,
  "Chart(SeriesParams=SeriesParams(ComponentsParams=make_group()))" = FALSE,
  "Chart(TitleParams=heading('Title'))" = FALSE,
  "Table(InteractionParams=quiet)" = FALSE,
  "Table(interaction_params=quiet)" = FALSE,
  "rk_items(dist_params=data)" = TRUE,
  "Chart(GridParams=TitleParams(text='x'))" = FALSE,
  "Chart(GridParams=list(top=20))" = FALSE,
  "Chart(TitleParams=TitleParams('x'))" = FALSE,
  "Chart(DisplayParams=DisplayParams(breakpoints=DisplayBreakpointParams(700, layout)))" = FALSE,
  "Chart(data, TitleParams=PlotEngine::TitleParams(text='x'))" = TRUE,
  "Table(data, InteractionParams=InteractionParams(search=FALSE))" = TRUE
)
if (engine == "TextEngine") controls <- c(
  "rows <- lapply(xs, function(i) GraphicParams(x=i))" = FALSE,
  "SeriesParams(ComponentsParams=ComponentsParams(items=list(SeriesParams(type='line'))))" = FALSE,controls,
  "Metric('Rate','42')" = FALSE, "Metric(label='Rate',value='42')" = TRUE)
if (engine == "DiagramEngine") controls <- c(
  "rows <- lapply(xs, function(i) GraphicParams(x=i))" = FALSE,
  "SeriesParams(ComponentsParams=ComponentsParams(items=list(SeriesParams(type='line'))))" = FALSE,controls,
  "Node('id','label', NodeParams(x=1))" = FALSE,
  "Node('id','label', NodeParams=NodeParams(x=1))" = TRUE)
header <- "R regression control"
line <- 1L
for (code in names(controls)) {
  invisible(capture.output(walk(parse(text=code)[[1]])))
  if (bad == controls[[code]]) stop("R regression control failed: ", code)
  bad <- FALSE
}
input <- file(args[[1]], "rb")
repeat {
  raw <- readLines(input, n=1)
  if (!length(raw)) break
  header <- strsplit(raw, "\t", fixed=TRUE)[[1]]
  line <- as.integer(header[2])
  code <- readLines(input, n=as.integer(header[3]), encoding="UTF-8")
  expr <- tryCatch(parse(text=code, keep.source=TRUE), error=function(e) fail(conditionMessage(e)))
  for (i in seq_along(expr)) {
    line <- as.integer(header[2]) + attr(expr,"srcref")[[i]][1] - 1L
    walk(expr[[i]])
  }
}
close(input)
if (bad) quit(status=1)
