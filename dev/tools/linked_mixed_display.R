# Run from an empty output directory with all four packages installed.
library(PlotEngine)
library(DiagramEngine)

data <- data.table::data.table(
  Station = c("North", "South", "East", "West", "Central", "Airport"),
  Orders = c(22, 41, 35, 17, 33, 24)
)
chart <- PlotEngine::Bars(data, x = "Station", y = "Orders")
tbl <- TableEngine::Table(data[.N:1], ColumnStyleParams = TableEngine::ColumnStyleParams("Orders", align = "right"))
note <- TextEngine::Text(
  TextEngine::Heading("{{sum:Orders}} orders to dispatch", level = 2),
  TextEngine::Paragraph(paste("Stations ({{count}}): {{keys}}.",
                              "Each station has capacity for 30 orders per van.")),
  TextEngine::Paragraph("Click a bar or filter Station in the table. Click the same bar again to clear the station filter."),
  ThemeParams = TextEngine::ThemeParams(mode = "ink"),
  TypographyParams = TextEngine::TypographyParams(font_family = "sans-serif")
)
nodes <- Map(function(key, label, pos) {
  Node(key, label, NodeParams = NodeParams(x = pos, y = 100, width = 140, height = 72))
}, letters[1:3], c("Pack {{sum:Orders}}", "Load vans", "Stops: {{count}}"), c(20, 200, 380), USE.NAMES = FALSE)
route <- Diagram(nodes, list(Edge("ab", "a", "b"), Edge("bc", "b", "c")),
                 title = "Dispatch {{sum:Orders}} orders", ThemeParams = DiagramEngine::ThemeParams(mode = "ink"))

for (layout in c("board", "tabs", "sections")) {
  display <- PlotEngine::Display(list(chart, tbl, note, route), kind = layout, columns = 2, link_by = "Station",
                                titles = c("Dispatch volume", "Station totals", "Selected stations", "Dispatch plan"))
  stopifnot(length(PlotEngine::Mount(display)$charts) == 1L)
  path <- paste0("r", layout, ".rds")
  PlotEngine::Save(display, path)
  PlotEngine::Export(PlotEngine::Open(path), paste0("r", layout))
}
