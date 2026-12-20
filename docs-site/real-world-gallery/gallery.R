# Real-world gallery. Public PlotEngine API only.
# The same charts as gallery.py, from the snapshots in data/.
# Display choices are documented in SOURCES.md. Measurements are not rewritten.

root <- local({
  args <- commandArgs(trailingOnly = FALSE)
  file <- grep("^--file=", args, value = TRUE)
  if (length(file)) dirname(normalizePath(sub("^--file=", "", file[[1]]))) else getwd()
})
data_dir <- file.path(root, "data")
html_dir <- file.path(root, "r-html")
map_path <- file.path(root, "..", "..", "inst", "examples", "plotengine", "domains", "ne_110m_admin_0_countries.geojson")

suppressPackageStartupMessages(library(PlotEngine))
suppressPackageStartupMessages(library(data.table))

tenors <- c("1 month", "3 month", "6 month", "1 year", "2 year", "3 year", "5 year", "7 year", "10 year", "20 year", "30 year")
months <- c("Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec")
sources <- c("Coal", "Oil", "Gas", "Nuclear", "Hydropower", "Bioenergy", "Other renewables", "Wind", "Solar")
source_color <- c(
  Coal = "#6b7280", Oil = "#ea580c", Gas = "#eab308", Nuclear = "#a78bfa",
  Hydropower = "#38bdf8", Bioenergy = "#84cc16", `Other renewables` = "#2dd4bf",
  Wind = "#22d3ee", Solar = "#facc15"
)
region_color <- c(
  `East Asia & Pacific` = "#38bdf8",
  `South Asia` = "#fbbf24",
  `Europe & Central Asia` = "#a78bfa",
  `Sub-Saharan Africa` = "#34d399",
  `Latin America & Caribbean` = "#fb7185",
  `Middle East, North Africa, Afghanistan & Pakistan` = "#fb923c",
  `North America` = "#67e8f9"
)

load_dt <- function(name) fread(file.path(data_dir, name), encoding = "UTF-8")

world <- function() {
  MapDefinition("Natural Earth 1:110m countries", jsonlite::fromJSON(map_path, simplifyVector = FALSE))
}

series_target <- function(series) {
  identity <- series$id
  if (is.null(identity) || !is.character(identity) || !length(identity) || !nzchar(identity[[1]])) series$name else identity
}

paint <- function(chart, colors, area = FALSE, scatter = FALSE) {
  pieces <- lapply(PlotOption(chart)$series, function(series) {
    name <- strsplit(series$name, " / ", fixed = TRUE)[[1]][[1]]
    color <- unname(colors[[name]])
    if (isTRUE(area)) {
      SeriesParams(
        target = series_target(series),
        ItemStyleParams = ItemStyleParams(color = color),
        LineStyleParams = LineStyleParams(color = color, width = 1.6),
        AreaStyleParams = AreaStyleParams(color = color, opacity = 0.92)
      )
    } else if (isTRUE(scatter)) {
      SeriesParams(target = series_target(series),
                   ItemStyleParams = ItemStyleParams(color = color, opacity = 0.9))
    } else {
      SeriesParams(
        target = series_target(series),
        ItemStyleParams = ItemStyleParams(color = color),
        LineStyleParams = LineStyleParams(color = color, width = 1.6)
      )
    }
  })
  Update(chart, SeriesParams = SeriesParams(ComponentsParams = ComponentsParams(items = pieces)))
}

earthquakes <- function(atlas) {
  raw <- load_dt("earthquakes.csv")
  raw[, event := sprintf("%s · M%s · %s km", place, mag, depth)]
  GeoBubbles(
    raw, longitude = "longitude", latitude = "latitude", value = "mag", color_value = "depth",
    name = "event", map = atlas, symbolSize = c(5, 36), theme = "nocturne", height = 780,
    TitleParams = TitleParams(
      text = "Earthquakes of magnitude 5 and larger",
      subtext = "USGS, 1 Nov 2025 through 31 Oct 2026. Diameter follows magnitude. Color follows depth, shallow to deep.",
      left = 18, top = 10, width = "78%", itemGap = 6,
      TextStyleParams = TextStyleParams(fontSize = 20, fontWeight = "bold"),
      SubtextStyleParams = SubtextStyleParams(fontSize = 13, lineHeight = 18)
    ),
    SeriesParams = SeriesParams(LabelParams = LabelParams(show = FALSE)),
    LegendParams = LegendParams(show = FALSE),
    TooltipParams = TooltipParams(formatter = "{b}"),
    VisualMapParams = VisualMapParams(
      text = c("Deep", "Shallow"), precision = 0,
      InRangeParams = InRangeParams(color = c("#fb923c", "#fde047", "#38bdf8", "#1e3a8a"))
    )
  )
}

storms <- function(atlas) {
  GeoRoutes(
    load_dt("storms.csv"),
    from_longitude = "from_longitude", from_latitude = "from_latitude",
    to_longitude = "to_longitude", to_latitude = "to_latitude",
    name = "segment", group = "storm", map = atlas, theme = "nocturne", height = 780,
    TitleParams = TitleParams(
      text = "North Atlantic named storms, 2025",
      subtext = "IBTrACS. Six-hour segments joined when the gap is 12 hours or less. Color identifies the storm. Wind in the hover is USA wind, knots.",
      left = 18, top = 10, width = "78%", itemGap = 6,
      TextStyleParams = TextStyleParams(fontSize = 20, fontWeight = "bold"),
      SubtextStyleParams = SubtextStyleParams(fontSize = 13, lineHeight = 18)
    ),
    GeoParams = GeoParams(center = c(-45, 28), zoom = 3.2, layoutCenter = NULL, layoutSize = NULL, roam = TRUE),
    SeriesParams = SeriesParams(symbol = c("none", "none"), LineStyleParams = LineStyleParams(curveness = 0, width = 1.8, opacity = 0.92)),
    LegendParams = LegendParams(show = TRUE, type = "scroll", orient = "vertical", right = 12, top = 96, left = "auto"),
    TooltipParams = TooltipParams(formatter = "{b}")
  )
}

yields <- function() {
  ladder <- load_dt("yields.csv")
  ladder[, month_label := substr(month, 1, 7)]
  ladder[, maturity := factor(as.character(maturity), levels = tenors)]
  setorder(ladder, month_label)
  low <- min(ladder$yield_percent)
  high <- max(ladder$yield_percent)
  Heatmap(
    ladder, x = "month_label", y = "maturity", value = "yield_percent", theme = "nocturne", height = 720,
    TitleParams = TitleParams(
      text = "US Treasury yields, month by month",
      subtext = "FRED constant maturity, percent. Each cell is the last published business day of that month, January 1990 through October 2026. Short maturities that begin later are left blank.",
      left = 18, top = 10, width = "78%", itemGap = 6,
      TextStyleParams = TextStyleParams(fontSize = 20, fontWeight = "bold"),
      SubtextStyleParams = SubtextStyleParams(fontSize = 13, lineHeight = 18)
    ),
    XAxisParams = XAxisParams(name = "Month", AxisLabelParams = AxisLabelParams(hideOverlap = TRUE)),
    YAxisParams = YAxisParams(name = "Maturity", inverse = TRUE),
    GridParams = GridParams(top = 118, bottom = 72, left = 108, right = 78, containLabel = TRUE),
    SeriesParams = SeriesParams(ItemStyleParams = ItemStyleParams(borderWidth = 0)),
    DataZoomParams = DataZoomParams(
      InsideZoomParams = InsideZoomParams(
        xAxisIndex = 0, start = 0, end = 100, filterMode = "none"
      ),
      SliderZoomParams = SliderZoomParams(
        xAxisIndex = 0, start = 0, end = 100, filterMode = "none", show = TRUE, height = 18, bottom = 12
      )
    ),
    LegendParams = LegendParams(show = FALSE),
    VisualMapParams = VisualMapParams(
      min = low, max = high, precision = 2, calculable = TRUE, orient = "vertical",
      left = NULL, bottom = NULL, right = 16, top = "middle", itemWidth = 14, itemHeight = 220,
      text = c(sprintf("%.2f%%", high), sprintf("%.2f%%", low)),
      InRangeParams = InRangeParams(color = c("#0f2744", "#1d4e89", "#3ec6e0", "#f4e04d", "#f97316", "#dc2626"))
    )
  )
}

temperature <- function() {
  record <- load_dt("gistemp.csv")
  record[, year := as.character(year)]
  record[, month := factor(as.character(month), levels = months)]
  setorder(record, year, month_number)
  Heatmap(
    record, x = "month", y = "year", value = "anomaly_c", domain = c(-1.48, 1.48),
    theme = "nocturne", height = 860,
    TitleParams = TitleParams(
      text = "Global temperature anomaly, month by month",
      subtext = "NASA GISTEMP, land-ocean, degrees Celsius relative to 1951-1980. January 1880 through the published months of 2026. Blank cells are unpublished. The scale is symmetric about zero at 1.48 C.",
      left = 18, top = 10, width = "78%", itemGap = 6,
      TextStyleParams = TextStyleParams(fontSize = 20, fontWeight = "bold"),
      SubtextStyleParams = SubtextStyleParams(fontSize = 13, lineHeight = 18)
    ),
    XAxisParams = XAxisParams(name = "Month", AxisLabelParams = AxisLabelParams(interval = 0)),
    YAxisParams = YAxisParams(name = "Year", AxisLabelParams = AxisLabelParams(hideOverlap = TRUE)),
    GridParams = GridParams(top = 124, bottom = 78, left = 72, right = 36, containLabel = TRUE),
    SeriesParams = SeriesParams(ItemStyleParams = ItemStyleParams(borderWidth = 0)),
    DataZoomParams = DataZoomParams(
      InsideZoomParams = InsideZoomParams(
        yAxisIndex = 0, start = 0, end = 100, filterMode = "none"
      ),
      SliderZoomParams = SliderZoomParams(
        yAxisIndex = 0, start = 0, end = 100, filterMode = "none", show = TRUE, width = 16, right = 8
      )
    ),
    LegendParams = LegendParams(show = FALSE),
    VisualMapParams = VisualMapParams(
      min = -1.48, max = 1.48, precision = 2, calculable = TRUE, orient = "horizontal",
      left = "center", bottom = 18, itemWidth = 14, itemHeight = 200,
      text = c("+1.48 C", "-1.48 C"),
      InRangeParams = InRangeParams(color = c("#1d4e89", "#67a9d8", "#f4f1ea", "#e07a5f", "#9b2226"))
    )
  )
}

carbon <- function() {
  series <- load_dt("co2.csv")
  setnames(series, c("monthly_average", "deseasonalized"), c("Monthly average", "Deseasonalized trend"))
  chart <- Lines(
    series, x = "decimal_date", y = c("Monthly average", "Deseasonalized trend"),
    theme = "observatory", height = 680,
    TitleParams = TitleParams(
      text = "Mauna Loa carbon dioxide",
      subtext = "NOAA monthly average and the published deseasonalized trend, parts per million. March 1958 through September 2026. The vertical scale is fit to the measured range. The dashed line marks 400 ppm.",
      left = 18, top = 10, width = "78%", itemGap = 6,
      TextStyleParams = TextStyleParams(fontSize = 20, fontWeight = "bold"),
      SubtextStyleParams = SubtextStyleParams(fontSize = 13, lineHeight = 18)
    ),
    XAxisParams = XAxisParams(name = "Decimal year", nameLocation = "middle", nameGap = 36, scale = TRUE),
    YAxisParams = YAxisParams(name = "ppm", scale = TRUE, nameLocation = "middle", nameGap = 48),
    EndLabelParams = EndLabelParams(show = FALSE),
    GridParams = GridParams(top = 124, bottom = 86, left = 72, right = 128, containLabel = TRUE),
    LegendParams = LegendParams(show = TRUE, top = 58, left = "center"),
    DataZoomParams = DataZoomParams(
      InsideZoomParams = InsideZoomParams(
        xAxisIndex = 0, start = 0, end = 100, filterMode = "none"
      ),
      SliderZoomParams = SliderZoomParams(
        xAxisIndex = 0, start = 0, end = 100, filterMode = "none", show = TRUE, height = 18, bottom = 12
      )
    )
  )
  chart <- paint(chart, c(`Monthly average` = "#38bdf8", `Deseasonalized trend` = "#fbbf24"))
  trend <- Filter(function(s) startsWith(s$name, "Deseasonalized"), PlotOption(chart)$series)[[1]]
  Update(
    chart,
    SeriesParams = SeriesParams(
      target = series_target(trend),
      MarkLineParams = MarkLineParams(
        symbol = "none",
        DataParams = DataParams(ComponentsParams=ComponentsParams(DataParams(yAxis = 400, name = "400 ppm"))),
        LineStyleParams = LineStyleParams(type = "dashed", color = "#94a3b8", width = 1),
        LabelParams = LabelParams(formatter = "400 ppm")
      )
    )
  )
}

electricity <- function() {
  ordered <- load_dt("electricity.csv")
  ordered[, source := factor(as.character(source), levels = sources)]
  setorder(ordered, source, Year)
  ordered[, Year := as.character(Year)]
  chart <- Areas(
    ordered, x = "Year", y = "generation_twh", group = "source", stacked = TRUE, smooth = FALSE,
    theme = "nocturne", height = 720,
    TitleParams = TitleParams(
      text = "World electricity by source",
      subtext = "Our World in Data and Ember, terawatt-hours, 1900-2025. Published zeros stay zero. Bands connect the annual totals. Coal sits at the bottom of the stack.",
      left = 18, top = 10, width = "78%", itemGap = 6,
      TextStyleParams = TextStyleParams(fontSize = 20, fontWeight = "bold"),
      SubtextStyleParams = SubtextStyleParams(fontSize = 13, lineHeight = 18)
    ),
    XAxisParams = XAxisParams(name = "Year", nameLocation = "middle", nameGap = 32, AxisLabelParams = AxisLabelParams(hideOverlap = TRUE)),
    YAxisParams = YAxisParams(name = "Terawatt-hours", min = 0, nameLocation = "middle", nameGap = 56),
    GridParams = GridParams(top = 132, bottom = 86, left = 78, right = 28, containLabel = TRUE),
    LegendParams = LegendParams(show = TRUE, type = "scroll", top = 62, left = "center"),
    DataZoomParams = DataZoomParams(
      InsideZoomParams = InsideZoomParams(
        xAxisIndex = 0, start = 0, end = 100, filterMode = "none"
      ),
      SliderZoomParams = SliderZoomParams(
        xAxisIndex = 0, start = 0, end = 100, filterMode = "none", show = TRUE, height = 18, bottom = 12
      )
    )
  )
  paint(chart, source_color, area = TRUE)
}

planets <- function() {
  catalog <- load_dt("exoplanets.csv")[, .(period_days, radius_earth, year, planet, method, distance_parsec)]
  Points(
    catalog, x = "period_days", y = "radius_earth", theme = "observatory", height = 740,
    TitleParams = TitleParams(
      text = "Confirmed planets",
      subtext = "NASA Exoplanet Archive. Period and radius use logarithmic scales. Color is the year the planet was reported. The window opens on 0.3 to 1,000 days; the slider still reaches the longest published period.",
      left = 18, top = 10, width = "78%", itemGap = 6,
      TextStyleParams = TextStyleParams(fontSize = 20, fontWeight = "bold"),
      SubtextStyleParams = SubtextStyleParams(fontSize = 13, lineHeight = 18)
    ),
    XAxisParams = XAxisParams(type = "log", name = "Orbital period (days)", nameLocation = "middle", nameGap = 36, min = 0.1),
    YAxisParams = YAxisParams(type = "log", name = "Radius (Earth radii)", nameLocation = "middle", nameGap = 48, scale = TRUE),
    GridParams = GridParams(top = 124, bottom = 86, left = 72, right = 88, containLabel = TRUE),
    SeriesParams = SeriesParams(ItemStyleParams = ItemStyleParams(opacity = 0.55)),
    LegendParams = LegendParams(show = FALSE),
    DataZoomParams = DataZoomParams(
      InsideZoomParams = InsideZoomParams(
        xAxisIndex = 0, startValue = 0.3, endValue = 1000, filterMode = "none"
      ),
      SliderZoomParams = SliderZoomParams(
        xAxisIndex = 0, startValue = 0.3, endValue = 1000, filterMode = "none", show = TRUE, height = 18, bottom = 12
      )
    ),
    TooltipParams = TooltipParams(formatter = "{@planet}<br/>{@method}<br/>Reported {@year}<br/>{@period_days} days<br/>{@radius_earth} Earth radii"),
    VisualMapParams = VisualMapParams(
      dimension = 2, min = 1992, max = 2026, precision = 0, calculable = TRUE,
      orient = "vertical", right = 8, top = "middle", text = c("2026", "1992"),
      InRangeParams = InRangeParams(color = c("#64748b", "#38bdf8", "#fbbf24", "#f97316"))
    )
  )
}

wellbeing <- function() {
  view <- load_dt("wellbeing.csv")
  view[, diameter := sqrt(population)]
  view <- view[, .(gdp_per_capita, life_expectancy, diameter, population, country, region)]
  low <- min(view$diameter)
  high <- max(view$diameter)
  regions <- unique(view$region)
  maps <- lapply(seq_along(regions), function(index) {
    color <- unname(region_color[[regions[[index]]]])
    VisualMapParams(
      show = FALSE, dimension = 2, seriesIndex = index - 1L, min = low, max = high,
      InRangeParams = InRangeParams(symbolSize = c(6, 64), color = c(color, color))
    )
  })
  chart <- Points(
    view, x = "gdp_per_capita", y = "life_expectancy", group = "region", theme = "editorial", height = 740,
    TitleParams = TitleParams(
      text = "Income and length of life, 2023",
      subtext = "World Bank. Income is GDP per capita, PPP, constant international dollars. Diameter is a display scale of the square root of population, from 6 to 64 pixels. The hover shows the population count.",
      left = 18, top = 10, width = "78%", itemGap = 6,
      TextStyleParams = TextStyleParams(fontSize = 20, fontWeight = "bold"),
      SubtextStyleParams = SubtextStyleParams(fontSize = 13, lineHeight = 18)
    ),
    XAxisParams = XAxisParams(type = "log", name = "GDP per capita", nameLocation = "middle", nameGap = 36),
    YAxisParams = YAxisParams(scale = TRUE, name = "Life expectancy (years)", nameLocation = "middle", nameGap = 48),
    GridParams = GridParams(top = 128, bottom = 78, left = 72, right = 250, containLabel = TRUE),
    LegendParams = LegendParams(show = TRUE, type = "scroll", orient = "vertical", right = 12, top = 108, left = "auto"),
    TooltipParams = TooltipParams(formatter = "{@country}<br/>{@region}<br/>{@life_expectancy} years<br/>{@gdp_per_capita} international dollars<br/>{@population} people"),
    VisualMapParams = VisualMapParams(ComponentsParams = ComponentsParams(items = maps))
  )
  paint(chart, region_color, scatter = TRUE)
}

longevity <- function(atlas) {
  measured <- load_dt("life_expectancy.csv")
  Choropleth(
    measured, region = "region_name", value = "life_expectancy", map = atlas,
    theme = "nocturne", height = 760,
    TitleParams = TitleParams(
      text = "Life expectancy, 2023",
      subtext = "World Bank, years. Countries without a published 2023 value, or without a matching name on this map, stay unshaded. The scale runs from the shortest to the longest life in the matched table.",
      left = 18, top = 10, width = "78%", itemGap = 6,
      TextStyleParams = TextStyleParams(fontSize = 20, fontWeight = "bold"),
      SubtextStyleParams = SubtextStyleParams(fontSize = 13, lineHeight = 18)
    ),
    TooltipParams = TooltipParams(formatter = "{b}: {c} years"),
    LegendParams = LegendParams(show = FALSE),
    SeriesParams = SeriesParams(ItemStyleParams = ItemStyleParams(areaColor = "#1c2e3d", borderColor = "#9ec3d6", borderWidth = 0.6)),
    VisualMapParams = VisualMapParams(
      min = min(measured$life_expectancy), max = max(measured$life_expectancy), precision = 1,
      text = c("Longer", "Shorter"),
      InRangeParams = InRangeParams(color = c("#1e3a5f", "#0f766e", "#34d399", "#fde68a"))
    )
  )
}

population <- function() {
  nodes <- load_dt("population.csv")
  nodes[parent == "", parent := NA_character_]
  root_row <- nodes[id == "WLD"]
  regions <- nodes[parent == "WLD"][order(-value)]
  countries <- rbindlist(lapply(regions$id, function(region) nodes[parent == region][order(-value)]))
  ordered <- rbindlist(list(root_row, regions, countries), use.names = TRUE)
  Sunburst(
    ordered, roots = "WLD", label = "label", theme = "nocturne", height = 820,
    TitleParams = TitleParams(
      text = "Where the world's people lived, 2023",
      subtext = "World Bank population. The center is the sum of the countries in this chart, 8,039,550,134. Click a region to open it. Supplied additive values. Sibling order is the input order.",
      left = 18, top = 10, width = "78%", itemGap = 6,
      TextStyleParams = TextStyleParams(fontSize = 20, fontWeight = "bold"),
      SubtextStyleParams = SubtextStyleParams(fontSize = 13, lineHeight = 18)
    ),
    TooltipParams = TooltipParams(formatter = "{b}: {c}"),
    SeriesParams = SeriesParams(radius = c("0%", "78%"), center = c("50%", "56%"), minAngle = 0, LabelParams = LabelParams(fontSize = 12))
  )
}

export_one <- function(slug, chart) {
  dest <- file.path(html_dir, slug)
  if (dir.exists(dest)) unlink(dest, recursive = TRUE)
  dir.create(html_dir, recursive = TRUE, showWarnings = FALSE)
  Export(chart, dest)
  option <- PlotOption(chart)
  cat(slug, "series", length(option$series), "zoom", length(option$dataZoom), "\n")
}

main <- function() {
  atlas <- world()
  builders <- list(
    earthquakes = function() earthquakes(atlas),
    storms = function() storms(atlas),
    yields = yields,
    temperature = temperature,
    carbon = carbon,
    electricity = electricity,
    planets = planets,
    wellbeing = wellbeing,
    longevity = function() longevity(atlas),
    population = population
  )
  status <- list()
  for (slug in names(builders)) {
    status[[slug]] <- tryCatch({
      export_one(slug, builders[[slug]]())
      "ok"
    }, error = function(e) paste0(conditionMessage(e)))
    if (!identical(status[[slug]], "ok")) cat("FAIL", slug, status[[slug]], "\n")
  }
  print(unlist(status))
}

main()
