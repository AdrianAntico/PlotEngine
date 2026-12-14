# Run from an empty output directory with all four packages installed.
library(PlotEngine)
library(DiagramEngine)

data <- data.table::data.table(
  Station = c("North", "South", "East", "West", "Central", "Airport"),
  Orders = c(22, 41, 35, 17, 33, 24)
)
chart <- PlotEngine::Bars(data, x = "Station", y = "Orders")
tbl <- TableEngine::Table(data, ColumnStyleParams = TableEngine::ColumnStyleParams("Orders", align = "right"))
note <- TextEngine::Text(
  TextEngine::Heading("South leads with 41 orders", level = 2),
  TextEngine::Paragraph(paste("South, East and Central exceed the 30-order capacity of one van.",
                              "Together they need space for 19 more orders.")),
  TextEngine::Paragraph("Try filtering the table to South. Its 11 extra orders account for more than half the overflow."),
  ThemeParams = TextEngine::ThemeParams(mode = "ink"),
  TypographyParams = TextEngine::TypographyParams(font_family = "sans-serif")
)
nodes <- Map(function(key, label, pos) {
  Node(key, label, NodeParams = NodeParams(x = pos, y = 100, width = 140, height = 72))
}, letters[1:3], c("Pack 41", "Load 30", "Route 11"), c(20, 200, 380), USE.NAMES = FALSE)
route <- Diagram(nodes, list(Edge("ab", "a", "b"), Edge("bc", "b", "c")),
                 title = "One van leaves 11 orders to reroute", ThemeParams = DiagramEngine::ThemeParams(mode = "ink"))

for (layout in c("board", "tabs", "sections")) {
  display <- PlotEngine::Display(list(chart, tbl, note, route), kind = layout, columns = 2,
                                titles = c("Dispatch volume", "Station totals", "Extra capacity", "South dispatch"))
  stopifnot(length(PlotEngine::Mount(display)$charts) == 1L)
  path <- paste0("r", layout, ".rds")
  PlotEngine::Save(display, path)
  PlotEngine::Export(PlotEngine::Open(path), paste0("r", layout))
}
