# Public installed-package benchmark: 200 full replacements, three rows.
# Run with Rscript dev/tools/benchmark_plotengine_replacements.R [port] [output-prefix].
# Open the printed loopback URL in Chrome and click Rapid, then Ping.
# A native finished observer must independently verify the final title and values.
library(PlotEngine)
library(shiny)
library(data.table)
args <- commandArgs(trailingOnly = TRUE)
port <- if (length(args)) as.integer(args[[1L]]) else 61112L
prefix <- if (length(args) > 1L) args[[2L]] else file.path(tempdir(), 'plotengine-200')
make_chart <- function(n) Bars(
  data = data.table(x = c('a', 'b', 'c'), y = c(n, n + 0.5, n + 1/3)),
  x = 'x',
  y = 'y',
  TitleParams = TitleParams(text = paste('rev', n))
)
ui <- fluidPage(
  actionButton('rapid', 'Rapid'),
  actionButton('ping', 'Ping'),
  Output('a', height = '300px')
)
server <- function(input, output, session) {
  chart <- make_chart(1)
  output$a <- Render(chart)
  live <- Live('a', session, chart = chart)
  observeEvent(input$rapid, {
    start <- Sys.time()
    construction <- 0
    update <- 0
    Rprof(paste0(prefix, '-profile.out'), interval = 0.02)
    for (i in seq_len(200L)) {
      tick <- proc.time()[[3L]]
      replacement <- make_chart(1000 + i)
      construction <- construction + proc.time()[[3L]] - tick
      tick <- proc.time()[[3L]]
      Update(live, replacement = replacement)
      update <- update + proc.time()[[3L]] - tick
    }
    Rprof(NULL)
    result <- list(
      elapsed = as.numeric(Sys.time() - start, units = 'secs'),
      construction = construction,
      update_dispatch_serialization_transport_queue = update,
      full_replacements = 200L,
      rows_per_replacement = 3L
    )
    jsonlite::write_json(result, paste0(prefix, '-engine.json'), pretty = TRUE, auto_unbox = TRUE)
    session$sendCustomMessage('rapid_done', result)
  })
  observeEvent(input$ping, session$sendCustomMessage('pong', list(ok = TRUE)))
}
runApp(shinyApp(ui, server), port = port, host = '127.0.0.1', launch.browser = FALSE)
