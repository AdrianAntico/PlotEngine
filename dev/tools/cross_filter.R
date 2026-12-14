# Run from an empty output directory with all four packages installed.
library(PlotEngine)
library(DiagramEngine)

data <- data.table::data.table(
  Region = c("North", "South", "West", "South", "North", "West", "South"),
  Product = c("Books", "Books", "Games", "Games", "Games", "Music", "Music"),
  Orders = c(12, 18, 23, 9, 10, 15, 14)
)
totals <- data[, list(Orders = sum(Orders)), by = Region]
chart <- PlotEngine::Bars(totals, x = "Region", y = "Orders")
by_product <- data[, list(Orders = sum(Orders)), by = Product]
products <- PlotEngine::Bars(by_product, x = "Product", y = "Orders")
detail <- PlotEngine::Bars(totals, x = "Region", y = "Orders", TitleParams = PlotEngine::TitleParams(text = "Matching orders"))
tbl <- TableEngine::Table(data[.N:1], ColumnStyleParams = TableEngine::ColumnStyleParams("Orders", align = "right"))
note <- TextEngine::Text(
  TextEngine::Heading("{{sum:Orders}} orders to dispatch", level = 2),
  TextEngine::Paragraph(paste("Records: {{count}}. Regions: {{keys:Region}}.",
                              "Products: {{keys:Product}}.")),
  TextEngine::Paragraph("Choose North and South above, then Books and Games. Each selector reflects the other. Click a label to include a zero."),
  ThemeParams = TextEngine::ThemeParams(mode = "ink"),
  TypographyParams = TextEngine::TypographyParams(font_family = "sans-serif")
)
nodes <- Map(function(key, label, pos) {
  Node(key, label, NodeParams = NodeParams(x = pos, y = 100, width = 140, height = 72))
}, letters[1:3], c("Pack {{sum:Orders}}", "Load vans", "Batches: {{count}}"), c(20, 200, 380), USE.NAMES = FALSE)
route <- Diagram(nodes, list(Edge("ab", "a", "b"), Edge("bc", "b", "c")),
                 title = "Dispatch {{sum:Orders}} orders", ThemeParams = DiagramEngine::ThemeParams(mode = "ink"))

for (layout in c("board", "tabs", "sections")) {
  display <- PlotEngine::Display(list(chart, products, tbl, detail, note, route), kind = layout, columns = 2, link_by = c("Region", "Product"), link_aggregate = "sum", link_selection = "multiple",
                                titles = c("Select regions", "Select products", "Matching records", "Filtered volume", "Selected orders", "Dispatch plan"))
  stopifnot(length(PlotEngine::Mount(display)$charts) == 3L)
  path <- paste0("r", layout, ".rds")
  PlotEngine::Save(display, path)
  PlotEngine::Export(PlotEngine::Open(path), paste0("r", layout))
}
