# Run from an empty output directory with all four packages installed.
library(PlotEngine)
library(DiagramEngine)

data <- data.table::data.table(
  Minutes = c(3, 6, 15, 4, 8, 12, 11), Region = c("North", "South", "West", "South", "North", "West", "South"),
  Store = c("Lake", "Port", "Hill", "Park", "Bay", "Cove", "Vale"),
  Orders = c(12, 18, 23, 9, 10, 15, 14)
)
chart <- PlotEngine::Points(data, x = "Minutes", y = "Orders", keys = "Store")
detail <- PlotEngine::Bars(data, x = "Store", y = "Orders", TitleParams = PlotEngine::TitleParams(text = "Matching orders"))
tbl <- TableEngine::Table(data[.N:1], ColumnStyleParams = TableEngine::ColumnStyleParams("Orders", align = "right"))
note <- TextEngine::Text(
  TextEngine::Heading("{{sum:Orders}} orders to dispatch", level = 2),
  TextEngine::Paragraph(paste("Stores: {{count}}. Locations: {{keys}}.",
                              "The first chart keeps every store available.")),
  TextEngine::Paragraph("Use the rectangle brush to select stores by wait time and order volume."),
  ThemeParams = TextEngine::ThemeParams(mode = "ink"),
  TypographyParams = TextEngine::TypographyParams(font_family = "sans-serif")
)
nodes <- Map(function(key, label, pos) {
  Node(key, label, NodeParams = NodeParams(x = pos, y = 100, width = 140, height = 72))
}, letters[1:3], c("Pack {{sum:Orders}}", "Load vans", "Stops: {{count}}"), c(20, 200, 380), USE.NAMES = FALSE)
route <- Diagram(nodes, list(Edge("ab", "a", "b"), Edge("bc", "b", "c")),
                 title = "Dispatch {{sum:Orders}} orders", ThemeParams = DiagramEngine::ThemeParams(mode = "ink"))

for (layout in c("board", "tabs", "sections")) {
  display <- PlotEngine::Display(list(chart, tbl, detail, note, route), kind = layout, columns = 2, link_by = "Store", link_selection = "multiple",
                                titles = c("Brush stores", "Store detail", "Filtered volume", "Selected stores", "Dispatch plan"))
  stopifnot(length(PlotEngine::Mount(display)$charts) == 2L)
  path <- paste0("r", layout, ".rds")
  PlotEngine::Save(display, path)
  PlotEngine::Export(PlotEngine::Open(path), paste0("r", layout))
}
