library(PlotEngine)
library(DiagramEngine)
library(data.table)
args <- commandArgs(TRUE)
out <- args[1]
kind <- args[2]
n <- as.integer(args[3])
dir.create(out,recursive=TRUE,showWarnings=FALSE)
clock <- proc.time()[[3]]
times <- list()
tick <- function(stage) {
  now <- proc.time()[[3]]
  times[[stage]] <<- round(1000*(now-clock),2)
  clock <<- now
  cat(stage,times[[stage]],"\n")
}
bar <- function(data) PlotEngine::Bars(data,"Region","Orders",animation=FALSE,
                                      ToolboxParams=PlotEngine::ToolboxParams(show=FALSE))
labels <- c("North","South","East","West")
if (kind=="charts") {
  tick("prepare")
  f <- file(file.path(out,"charts.json"),"wb")
  cat("[",file=f)
  for (j in seq_len(n)) {
    if (j>1L) cat(",",file=f)
    cat(PlotEngine::Mount(bar(data.table(Region=labels,Orders=0:3+j)))$json,file=f)
  }
  cat("]",file=f)
  close(f)
  tick("charts")
  n <- 10000L
}
data <- data.table(Region=rep(labels,n/4),Orders=(seq_len(n)-1L)%%100L+1L)
tick("data")
chart <- bar(data[,.(Orders=sum(Orders)),by=Region])
tick("plot")
tbl <- TableEngine::Table(data)
tick("table")
note <- TextEngine::Text(TextEngine::Paragraph("Orders {{sum:Orders}} on {{count}} rows"))
tick("text")
diagram <- Diagram(list(Node("a","Pack {{count}}"),Node("b","Ship",NodeParams=NodeParams(x=240,y=100))),
                   list(Edge("ab","a","b")),title="Fulfillment")
tick("diagram")
board <- PlotEngine::Display(list(chart,tbl,note,diagram),kind="board",columns=2,link_by="Region",
                             link_aggregate="sum",titles=c("Orders","Records","Volume","Dispatch"))
tick("compose")
template <- paste(readLines(args[4]),collapse="\n")
PlotEngine::ExportApplication(board,file.path(out,"index.html"),template,overwrite=TRUE)
tick("export")
jsonlite::write_json(times,file.path(out,"publish.json"),auto_unbox=TRUE)
