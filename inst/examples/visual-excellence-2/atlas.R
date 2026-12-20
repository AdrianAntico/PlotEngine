# Areas and heatmaps on the current public API. CSVs are display fixtures.
# The missing alpha at step 47 stays missing. Stacked charts use complete
# beta and gamma only. Card figures 100, 98.44 and -1.56% are supplied.
library(PlotEngine)
library(data.table)
args <- commandArgs(trailingOnly = TRUE)
out <- args[[1]]
here <- args[[2]]
dir.create(out, recursive = TRUE, showWarnings = FALSE)
d <- fread(file.path(here, "area.csv"))
m <- fread(file.path(here, "heatmap.csv"))
stopifnot(sum(is.na(d$alpha)) == 1L, sum(is.na(m$intensity)) == 2L)

plots <- list(
  area_gradient = Areas(
    data = d, x = "step", y = "alpha", theme = "nocturne",
    TitleParams = TitleParams(text = "A luminous supplied signal"),
    YAxisParams = YAxisParams(name = "Supplied display units"),
    AreaStyleParams = AreaStyleParams(
      opacity = 0.9,
      ColorParams = ColorParams(
        type = "linear", x = 0, y = 0, x2 = 0, y2 = 1,
        ColorStopsParams = ColorStopsParams(ComponentsParams=ComponentsParams(
          ColorStopsParams(offset = 0, color = "#7DD3FC"),
          ColorStopsParams(offset = 1, color = "#0B1B2B")
        ))
      )
    )
  ),
  area_overlap = Areas(
    data = d, x = "step", y = c("alpha", "beta", "gamma"), theme = "aurora",
    TitleParams = TitleParams(text = "Three supplied signals"),
    AreaStyleParams = AreaStyleParams(opacity = 0.55),
    LegendParams = LegendParams(show = TRUE)
  ),
  area_stack = Areas(
    data = d, x = "step", y = c("beta", "gamma"), stacked = TRUE, theme = "copper",
    TitleParams = TitleParams(text = "Supplied composition"),
    AreaStyleParams = AreaStyleParams(opacity = 0.8),
    LegendParams = LegendParams(show = TRUE)
  ),
  area_share = Areas(
    data = d, x = "step", y = c("share_a", "share_b", "share_c"), stacked = TRUE, theme = "editorial",
    TitleParams = TitleParams(text = "Supplied composition (%)"),
    YAxisParams = YAxisParams(name = "Supplied share", min = 0, max = 100),
    AreaStyleParams = AreaStyleParams(opacity = 0.85),
    LegendParams = LegendParams(show = TRUE, top = 56, left = "center"),
    GridParams = GridParams(top = 108, bottom = 48),
    DataZoomParams = DataZoomParams(SliderZoomParams = SliderZoomParams(show = FALSE))
  ),
  area_signed = Areas(
    data = d, x = "step", y = "net", theme = "studio",
    TitleParams = TitleParams(text = "Values on both sides of zero"),
    MarkLineParams = MarkLineParams(
      silent = TRUE,
      symbol = "none",
      DataParams = DataParams(ComponentsParams=ComponentsParams(DataParams(yAxis = 0, name = "Zero"))),
      LineStyleParams = LineStyleParams(type = "dashed", color = "#7D8794", width = 1),
      LabelParams = LabelParams(show = FALSE)
    )
  ),
  area_mixed = Areas(
    data = d, x = "step", y = "alpha", theme = "nocturne",
    TitleParams = TitleParams(text = "A supplied reference, not a forecast"),
    layers = list(LineLayer(
      "reference",
      name = "Supplied reference",
      LineStyleParams = LineStyleParams(type = "dashed", color = "#FFB454")
    ))
  ),
  heat_intensity = Heatmap(
    data = m, x = "period", y = "feature", value = "intensity", domain = c(-1, 1),
    theme = "nocturne", height = 540,
    TitleParams = TitleParams(text = "Supplied temporal matrix"),
    LegendParams = LegendParams(show = FALSE)
  ),
  heat_editorial = Heatmap(
    data = m, x = "period", y = "feature", value = "intensity", domain = c(-1, 1),
    theme = "editorial", height = 540,
    TitleParams = TitleParams(text = "Supplied temporal matrix"),
    LegendParams = LegendParams(show = FALSE)
  ),
  heat_copper = Heatmap(
    data = m, x = "period", y = "feature", value = "intensity", domain = c(-1, 1),
    theme = "copper", height = 540,
    TitleParams = TitleParams(text = "Supplied temporal matrix"),
    LegendParams = LegendParams(show = FALSE)
  ),
  heat_diverging = Heatmap(
    data = m, x = "period", y = "feature", value = "intensity", domain = c(-1, 1),
    theme = "nocturne", height = 540,
    TitleParams = TitleParams(text = "Signed supplied values"),
    VisualMapParams = VisualMapParams(
      min = -1, max = 1, orient = "horizontal", left = "center", bottom = 8,
      InRangeParams = InRangeParams(color = list("#3182bd", "#F8FAFC", "#ef6a55"))
    ),
    ItemStyleParams = ItemStyleParams(borderWidth = 1, borderColor = "#18283D"),
    LabelParams = LabelParams(show = FALSE),
    LegendParams = LegendParams(show = FALSE)
  ),
  heat_order = Heatmap(
    data = m[order(feature, decreasing = TRUE)],
    x = "period", y = "feature", value = "intensity", domain = c(-1, 1),
    theme = "aurora", height = 540,
    TitleParams = TitleParams(text = "Explicit supplied row order"),
    LabelParams = LabelParams(show = FALSE),
    LegendParams = LegendParams(show = FALSE)
  ),
  heat_annotated = Heatmap(
    data = m[period %in% c("Jan", "Feb", "Mar", "Apr")],
    x = "period", y = "feature", value = "intensity", domain = c(-1, 1),
    theme = "editorial", height = 540,
    TitleParams = TitleParams(text = "Readable supplied cell values"),
    VisualMapParams = VisualMapParams(
      min = -1, max = 1, orient = "horizontal", left = "center", bottom = 8,
      InRangeParams = InRangeParams(color = list("#3182bd", "#F8FAFC", "#ef6a55"))
    ),
    LabelParams = LabelParams(show = TRUE),
    LegendParams = LegendParams(show = FALSE)
  )
)
card <- data.table(step = 0:11, value = c(100, 100.4, 100.1, 99.8, 100.2, 99.9, 99.6, 99.8, 99.2, 99, 98.7, 98.44))
plots$area_compact_card <- Areas(
  data = card, x = "step", y = "value", theme = "nocturne", height = 250,
  color = "#E65C70", backgroundColor = "#191D22",
  TitleParams = TitleParams(text = "Illustrative asset", subtext = "98.44 • supplied display value"),
  SeriesParams = SeriesParams(showSymbol = FALSE),
  AreaStyleParams = AreaStyleParams(opacity = 0.35),
  LegendParams = LegendParams(show = FALSE),
  ToolboxParams = ToolboxParams(show = FALSE),
  DataZoomParams = DataZoomParams(),
  XAxisParams = XAxisParams(show = FALSE, SplitLineParams = SplitLineParams(show = FALSE)),
  YAxisParams = YAxisParams(show = FALSE, min = 97, max = 102, SplitLineParams = SplitLineParams(show = FALSE)),
  GridParams = GridParams(top = 90, bottom = 18, left = 16, right = 16),
  MarkLineParams = MarkLineParams(
    silent = TRUE,
    symbol = "none",
    DataParams = DataParams(ComponentsParams=ComponentsParams(DataParams(yAxis = 100, name = NULL))),
    LineStyleParams = LineStyleParams(type = "dashed", color = "#7D8794", width = 1),
    LabelParams = LabelParams(show = FALSE)
  ),
  GraphicParams = GraphicParams(
    type = "text", right = 22, top = 22,
    StyleParams = StyleParams(text = "\u22121.56%", fill = "#E65C70", font = "600 18px sans-serif")
  )
)
share <- PlotOption(plots$area_share)$yAxis
if (is.null(names(share))) share <- share[[1]]
stopifnot(identical(share$min, 0), identical(share$max, 100))
stopifnot(is.na(plots$area_gradient$supplied_data$alpha[plots$area_gradient$supplied_data$step == 47]))
for (name in names(plots)) {
  chart <- plots[[name]]
  folder <- file.path(out, name)
  if (dir.exists(folder)) unlink(folder, recursive = TRUE)
  Export(chart, folder)
  archive <- file.path(out, paste0(name, ".rds"))
  if (file.exists(archive)) unlink(archive)
  Save(chart, archive)
  opened <- Open(archive)
  stopifnot(isTRUE(all.equal(PlotOption(chart), PlotOption(opened), tolerance = 0)))
}
cat("Public R charts", length(plots), "save/open equal; fixtures not measured or estimated\n")
