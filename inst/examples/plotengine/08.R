library(PlotEngine)
library(data.table)

data <- data.table(
  Month = c("Jan", "Feb", "Mar"),
  Revenue = c(100, 125, 140),
  Forecast = c(110, 130, 150),
  Volume = c(10, 12, 14)
)
print(data)

chart <- Lines(
  data,
  x = "Month",
  y = c("Revenue", "Forecast")
)
chart
library(shiny)

ui <- fluidPage(
  Output("plot", height = "460px"),
  actionButton("change", "Thicker Forecast"),
  verbatimTextOutput("status")
)
server <- function(input, output, session) {
  output$plot <- Render(chart)
  live <- Live("plot", session, chart = chart)
  observeEvent(input$change, {
    Update(
      live,
      SeriesParams = SeriesParams(target= "Forecast",
        LineStyleParams = LineStyleParams(width = 5)
      )
    )
  })
  output$status <- renderPrint(State(live))
}
shinyApp(ui, server)
