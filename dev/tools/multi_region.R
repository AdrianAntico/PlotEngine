# Run from an empty output directory with all four packages installed.
library(PlotEngine)
library(DiagramEngine)

data <- data.table::data.table(
  Region = c("North", "South", "West", "South", "North", "West", "South"),
  Store = c("Lake", "Port", "Hill", "Park", "Bay", "Cove", "Vale"),
  Orders = c(12, 18, 23, 9, 10, 15, 14)
)
totals <- data[, list(Orders = sum(Orders)), by = Region]
chart <- PlotEngine::Bars(totals, x = "Region", y = "Orders")
detail <- PlotEngine::Bars(totals, x = "Region", y = "Orders", TitleParams = PlotEngine::TitleParams(text = "Matching orders"))
tbl <- TableEngine::Table(data[.N:1], ColumnStyleParams = TableEngine::ColumnStyleParams("Orders", align = "right"))
note <- TextEngine::Text(
  TextEngine::Heading("{{sum:Orders}} orders to dispatch", level = 2),
  TextEngine::Paragraph(paste("Stores: {{count}}. Regions: {{keys}}.",
                              "The first chart always shows the full region totals.")),
  TextEngine::Paragraph("Click North and South for five stores. Click North again to keep South alone."),
  ThemeParams = TextEngine::ThemeParams(mode = "ink"),
  TypographyParams = TextEngine::TypographyParams(font_family = "sans-serif")
)
nodes <- Map(function(key, label, pos) {
  Node(key, label, NodeParams = NodeParams(x = pos, y = 100, width = 140, height = 72))
}, letters[1:3], c("Pack {{sum:Orders}}", "Load vans", "Stops: {{count}}"), c(20, 200, 380), USE.NAMES = FALSE)
route <- Diagram(nodes, list(Edge("ab", "a", "b"), Edge("bc", "b", "c")),
                 title = "Dispatch {{sum:Orders}} orders", ThemeParams = DiagramEngine::ThemeParams(mode = "ink"))

for (layout in c("board", "tabs", "sections")) {
  display <- PlotEngine::Display(list(chart, tbl, detail, note, route), kind = layout, columns = 2, link_by = "Region", link_aggregate = "sum", link_selection = "multiple",
                                titles = c("Select regions · click to toggle", "Store detail", "Filtered volume", "Selected stores", "Dispatch plan"))
  stopifnot(length(PlotEngine::Mount(display)$charts) == 2L)
  path <- paste0("r", layout, ".rds")
  PlotEngine::Save(display, path)
  PlotEngine::Export(PlotEngine::Open(path), paste0("r", layout))
}
