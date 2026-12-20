# Run Rscript docs-site/counter.R from a checkout with PlotEngine installed.
library(PlotEngine)
library(data.table)

sales <- data.table(
  month = month.abb,
  prior = c(36, 48, 54, 63, 59, 52, 46, 43, 47, 62, 68, 58),
  current = c(42, 39, 48, 55, 61, 68, 74, 71, 63, 58, 52, 70)
)
sales[, change := current - prior]
best <- sales[order(-change)][1:2]
gain <- sum(sales$change)
mint <- "#55f4bf"
coral <- "#ff708f"

heading <- function(title, subtitle, y, x = "5%", size = 28, color = "#f2f7ff") {
  TitleParams(text = title, subtext = subtitle, top = y, left = x, itemGap = 9,
    TextStyleParams = TextStyleParams(fontSize = size, color = color,
      fontWeight = "bold", textShadowBlur = 0),
    SubtextStyleParams = SubtextStyleParams(fontSize = 16, color = "#bdcee8"))
}
track <- function(values, title, color) {
  SeriesParams(type = "line", name = title, data = values,
    symbol = "circle", symbolSize = 9, smooth = 0.28,
    ItemStyleParams = ItemStyleParams(color = color, borderWidth = 2, borderColor = "#081327"),
    LineStyleParams = LineStyleParams(color = color, width = 3.5,
      shadowBlur = 9, shadowColor = paste0(color, "62")),
    AreaStyleParams = AreaStyleParams(color = color, opacity = 0.04))
}
bars <- lapply(sales$change, function(v) {
  color <- if (v >= 0) mint else coral
  list(value = v,
       itemStyle = list(color = color, borderRadius = if (v >= 0) c(5,5,0,0) else c(0,0,5,5)),
       label = list(position = if (v >= 0) "top" else "bottom",
                    formatter = sprintf("%+d", v), color = color))
})
chart <- NativeChart(
  height = 590, backgroundColor = "#061328", animation = FALSE,
  TitleParams = TitleParams(ComponentsParams=ComponentsParams(
    heading("Counter takings", sprintf("%s added %d of the %d extra units",
      paste(best$month, collapse = " and "), sum(best$change), gain), 12),
    heading(sprintf("%d → %d", sum(sales$prior), sum(sales$current)),
      sprintf("%+d for the year   /   %+.1f%%", gain, 100*gain/sum(sales$prior)), 12, "64%", 27, mint),
    heading("Monthly change  /  units above or below last year", "", 544, size = 16, color = "#b7cde8"))),
  LegendParams = LegendParams(top = 90, left = "5%", data = c("This year", "Last year"),
    TextStyleParams = TextStyleParams(color = "#ecf6ff", fontSize = 16, fontWeight = "bold")),
  ToolboxParams = ToolboxParams(show = FALSE),
  TooltipParams = TooltipParams(trigger = "axis"),
  GridParams = GridParams(top = 133, height = 394, left = "7%", right = "4%", containLabel = FALSE),
  XAxisParams = XAxisParams(type = "category", data = sales$month,
    SplitLineParams = SplitLineParams(show = FALSE),
    AxisTickParams = AxisTickParams(show = FALSE), AxisLineParams = AxisLineParams(show = FALSE),
    AxisLabelParams = AxisLabelParams(margin = 13, fontSize = 15, fontWeight = "bold", color = "#c8dbf6")),
  YAxisParams = YAxisParams(type = "value", min = -40, max = 80, interval = 20,
    AxisLabelParams = AxisLabelParams(fontSize = 14, color = "#adc5e6"),
    SplitLineParams = SplitLineParams(LineStyleParams = LineStyleParams(color = "#263b59"))),
  SeriesParams = SeriesParams(ComponentsParams=ComponentsParams(
    track(sales$current, "This year", "#54e7ff"),
    track(sales$prior, "Last year", "#bc9aff"),
    SeriesParams(type = "bar", name = "Change", data = bars, barWidth = "57%",
      LabelParams = LabelParams(show = TRUE, fontSize = 16, fontWeight = "bold"))))
)
Export(chart, "counter-comparison-r")
