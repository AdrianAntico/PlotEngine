# Real-world gallery

Ten interactive charts use published measurements. [Data sources and display choices](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/real-world-gallery/SOURCES.md).

## Earthquake magnitude and depth

=== "R"

    <iframe src="../docs-site/real-world-gallery/r-html/earthquakes/index.html" title="Earthquake magnitude and depth in R" loading="lazy" width="100%" height="490"></iframe>

    [Open full size](../docs-site/real-world-gallery/r-html/earthquakes/index.html) · [Gallery program](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/real-world-gallery/gallery.R)

    ```r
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
    ```

=== "Python"

    <iframe src="../docs-site/real-world-gallery/html/earthquakes/index.html" title="Earthquake magnitude and depth in Python" loading="lazy" width="100%" height="490"></iframe>

    [Open full size](../docs-site/real-world-gallery/html/earthquakes/index.html) · [Gallery program](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/real-world-gallery/gallery.py)

    ```python
    def earthquakes(atlas):
        raw = load("earthquakes.csv")
        labeled = raw.with_columns(
            pl.format("{} · M{} · {} km", "place", "mag", "depth").alias("event")
        )
        return pe.GeoBubbles(
            labeled,
            longitude="longitude",
            latitude="latitude",
            value="mag",
            color_value="depth",
            name="event",
            map=atlas,
            symbolSize=(5, 36),
            theme="nocturne",
            height=780,
            TitleParams=pe.TitleParams(
                text="Earthquakes of magnitude 5 and larger",
                subtext="USGS, 1 Nov 2025 through 31 Oct 2026. Diameter follows magnitude. Color follows depth, shallow to deep.",
                left=18, top=10, width="78%", itemGap=6,
                TextStyleParams=pe.TextStyleParams(fontSize=20, fontWeight="bold"),
                SubtextStyleParams=pe.SubtextStyleParams(fontSize=13, lineHeight=18),
            ),
            SeriesParams=pe.SeriesParams(LabelParams=pe.LabelParams(show=False)),
            LegendParams=pe.LegendParams(show=False),
            TooltipParams=pe.TooltipParams(formatter="{b}"),
            VisualMapParams=pe.VisualMapParams(
                text=["Deep", "Shallow"],
                precision=0,
                InRangeParams=pe.InRangeParams(color=["#fb923c", "#fde047", "#38bdf8", "#1e3a8a"]),
            ),
        )
    ```

## North Atlantic storm tracks

=== "R"

    <iframe src="../docs-site/real-world-gallery/r-html/storms/index.html" title="North Atlantic storm tracks in R" loading="lazy" width="100%" height="490"></iframe>

    [Open full size](../docs-site/real-world-gallery/r-html/storms/index.html) · [Gallery program](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/real-world-gallery/gallery.R)

    ```r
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
    ```

=== "Python"

    <iframe src="../docs-site/real-world-gallery/html/storms/index.html" title="North Atlantic storm tracks in Python" loading="lazy" width="100%" height="490"></iframe>

    [Open full size](../docs-site/real-world-gallery/html/storms/index.html) · [Gallery program](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/real-world-gallery/gallery.py)

    ```python
    def storms(atlas):
        tracks = load("storms.csv")
        return pe.GeoRoutes(
            tracks,
            from_longitude="from_longitude",
            from_latitude="from_latitude",
            to_longitude="to_longitude",
            to_latitude="to_latitude",
            name="segment",
            group="storm",
            map=atlas,
            theme="nocturne",
            height=780,
            TitleParams=pe.TitleParams(
                text="North Atlantic named storms, 2025",
                subtext="IBTrACS. Six-hour segments joined when the gap is 12 hours or less. Color identifies the storm. Wind in the hover is USA wind, knots.",
                left=18, top=10, width="78%", itemGap=6,
                TextStyleParams=pe.TextStyleParams(fontSize=20, fontWeight="bold"),
                SubtextStyleParams=pe.SubtextStyleParams(fontSize=13, lineHeight=18),
            ),
            GeoParams=pe.GeoParams(center=[-45, 28], zoom=3.2, layoutCenter=None, layoutSize=None, roam=True),
            SeriesParams=pe.SeriesParams(
                symbol=["none", "none"],
                LineStyleParams=pe.LineStyleParams(curveness=0, width=1.8, opacity=0.92),
            ),
            LegendParams=pe.LegendParams(show=True, type="scroll", orient="vertical", right=12, top=96, left="auto"),
            TooltipParams=pe.TooltipParams(formatter="{b}"),
        )
    ```

## Treasury yields by maturity

=== "R"

    <iframe src="../docs-site/real-world-gallery/r-html/yields/index.html" title="Treasury yields by maturity in R" loading="lazy" width="100%" height="490"></iframe>

    [Open full size](../docs-site/real-world-gallery/r-html/yields/index.html) · [Gallery program](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/real-world-gallery/gallery.R)

    ```r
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
    ```

=== "Python"

    <iframe src="../docs-site/real-world-gallery/html/yields/index.html" title="Treasury yields by maturity in Python" loading="lazy" width="100%" height="490"></iframe>

    [Open full size](../docs-site/real-world-gallery/html/yields/index.html) · [Gallery program](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/real-world-gallery/gallery.py)

    ```python
    def yields():
        ladder = (
            load("yields.csv")
            .with_columns(
                pl.col("month").str.slice(0, 7).alias("month_label"),
                pl.col("maturity").cast(pl.Enum(TENORS)),
            )
            .sort("month_label")
        )
        low = float(ladder["yield_percent"].min())
        high = float(ladder["yield_percent"].max())
        return pe.Heatmap(
            ladder,
            x="month_label",
            y="maturity",
            value="yield_percent",
            theme="nocturne",
            height=720,
            TitleParams=pe.TitleParams(
                text="US Treasury yields, month by month",
                subtext="FRED constant maturity, percent. Each cell is the last published business day of that month, January 1990 through October 2026. Short maturities that begin later are left blank.",
                left=18, top=10, width="78%", itemGap=6,
                TextStyleParams=pe.TextStyleParams(fontSize=20, fontWeight="bold"),
                SubtextStyleParams=pe.SubtextStyleParams(fontSize=13, lineHeight=18),
            ),
            XAxisParams=pe.XAxisParams(
                name="Month",
                AxisLabelParams=pe.AxisLabelParams(hideOverlap=True),
            ),
            YAxisParams=pe.YAxisParams(name="Maturity", inverse=True),
            GridParams=pe.GridParams(top=118, bottom=72, left=108, right=78, containLabel=True),
            SeriesParams=pe.SeriesParams(ItemStyleParams=pe.ItemStyleParams(borderWidth=0)),
            DataZoomParams=pe.DataZoomParams(
                InsideZoomParams=pe.InsideZoomParams(
                    xAxisIndex=0, start=0, end=100, filterMode="none"
                ),
                SliderZoomParams=pe.SliderZoomParams(
                    xAxisIndex=0, start=0, end=100, filterMode="none", show=True, height=18, bottom=12
                ),
            ),
            LegendParams=pe.LegendParams(show=False),
            VisualMapParams=pe.VisualMapParams(
                min=low,
                max=high,
                precision=2,
                calculable=True,
                orient="vertical",
                left=None,
                bottom=None,
                right=16,
                top="middle",
                itemWidth=14,
                itemHeight=220,
                text=[f"{high:.2f}%", f"{low:.2f}%"],
                InRangeParams=pe.InRangeParams(color=["#0f2744", "#1d4e89", "#3ec6e0", "#f4e04d", "#f97316", "#dc2626"]),
            ),
        )
    ```

## Monthly temperature anomalies

=== "R"

    <iframe src="../docs-site/real-world-gallery/r-html/temperature/index.html" title="Monthly temperature anomalies in R" loading="lazy" width="100%" height="490"></iframe>

    [Open full size](../docs-site/real-world-gallery/r-html/temperature/index.html) · [Gallery program](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/real-world-gallery/gallery.R)

    ```r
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
    ```

=== "Python"

    <iframe src="../docs-site/real-world-gallery/html/temperature/index.html" title="Monthly temperature anomalies in Python" loading="lazy" width="100%" height="490"></iframe>

    [Open full size](../docs-site/real-world-gallery/html/temperature/index.html) · [Gallery program](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/real-world-gallery/gallery.py)

    ```python
    def temperature():
        record = (
            load("gistemp.csv")
            .with_columns(
                pl.col("year").cast(pl.Utf8),
                pl.col("month").cast(pl.Enum(MONTHS)),
            )
            .sort(["year", "month_number"])
        )
        return pe.Heatmap(
            record,
            x="month",
            y="year",
            value="anomaly_c",
            domain=(-1.48, 1.48),
            theme="nocturne",
            height=860,
            TitleParams=pe.TitleParams(
                text="Global temperature anomaly, month by month",
                subtext="NASA GISTEMP, land-ocean, degrees Celsius relative to 1951–1980. January 1880 through the published months of 2026. Blank cells are unpublished. The scale is symmetric about zero at 1.48 °C.",
                left=18, top=10, width="78%", itemGap=6,
                TextStyleParams=pe.TextStyleParams(fontSize=20, fontWeight="bold"),
                SubtextStyleParams=pe.SubtextStyleParams(fontSize=13, lineHeight=18),
            ),
            XAxisParams=pe.XAxisParams(name="Month", AxisLabelParams=pe.AxisLabelParams(interval=0)),
            YAxisParams=pe.YAxisParams(name="Year", AxisLabelParams=pe.AxisLabelParams(hideOverlap=True)),
            GridParams=pe.GridParams(top=124, bottom=78, left=72, right=36, containLabel=True),
            SeriesParams=pe.SeriesParams(ItemStyleParams=pe.ItemStyleParams(borderWidth=0)),
            DataZoomParams=pe.DataZoomParams(
                InsideZoomParams=pe.InsideZoomParams(
                    yAxisIndex=0, start=0, end=100, filterMode="none"
                ),
                SliderZoomParams=pe.SliderZoomParams(
                    yAxisIndex=0, start=0, end=100, filterMode="none", show=True, width=16, right=8
                ),
            ),
            LegendParams=pe.LegendParams(show=False),
            VisualMapParams=pe.VisualMapParams(
                min=-1.48,
                max=1.48,
                precision=2,
                calculable=True,
                orient="horizontal",
                left="center",
                bottom=18,
                itemWidth=14,
                itemHeight=200,
                text=["+1.48 °C", "−1.48 °C"],
                InRangeParams=pe.InRangeParams(color=["#1d4e89", "#67a9d8", "#f4f1ea", "#e07a5f", "#9b2226"]),
            ),
        )
    ```

## Atmospheric carbon dioxide

=== "R"

    <iframe src="../docs-site/real-world-gallery/r-html/carbon/index.html" title="Atmospheric carbon dioxide in R" loading="lazy" width="100%" height="490"></iframe>

    [Open full size](../docs-site/real-world-gallery/r-html/carbon/index.html) · [Gallery program](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/real-world-gallery/gallery.R)

    ```r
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
    ```

=== "Python"

    <iframe src="../docs-site/real-world-gallery/html/carbon/index.html" title="Atmospheric carbon dioxide in Python" loading="lazy" width="100%" height="490"></iframe>

    [Open full size](../docs-site/real-world-gallery/html/carbon/index.html) · [Gallery program](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/real-world-gallery/gallery.py)

    ```python
    def carbon():
        series = load("co2.csv").select(
            "decimal_date",
            pl.col("monthly_average").alias("Monthly average"),
            pl.col("deseasonalized").alias("Deseasonalized trend"),
        )
        chart = pe.Lines(
            series,
            x="decimal_date",
            y=["Monthly average", "Deseasonalized trend"],
            theme="observatory",
            height=680,
            color=["#38bdf8", "#fbbf24"],
            TitleParams=pe.TitleParams(
                text="Mauna Loa carbon dioxide",
                subtext="NOAA monthly average and the published deseasonalized trend, parts per million. March 1958 through September 2026. The vertical scale is fit to the measured range. The dashed line marks 400 ppm.",
                left=18, top=10, width="78%", itemGap=6,
                TextStyleParams=pe.TextStyleParams(fontSize=20, fontWeight="bold"),
                SubtextStyleParams=pe.SubtextStyleParams(fontSize=13, lineHeight=18),
            ),
            XAxisParams=pe.XAxisParams(name="Decimal year", nameLocation="middle", nameGap=36, scale=True),
            YAxisParams=pe.YAxisParams(name="ppm", scale=True, nameLocation="middle", nameGap=48),
            EndLabelParams=pe.EndLabelParams(show=False),
            GridParams=pe.GridParams(top=124, bottom=86, left=72, right=128, containLabel=True),
            LegendParams=pe.LegendParams(show=True, top=58, left="center"),
            DataZoomParams=pe.DataZoomParams(
                InsideZoomParams=pe.InsideZoomParams(
                    xAxisIndex=0, start=0, end=100, filterMode="none"
                ),
                SliderZoomParams=pe.SliderZoomParams(
                    xAxisIndex=0, start=0, end=100, filterMode="none", show=True, height=18, bottom=12
                ),
            ),
        )
        chart = paint(chart, {"Monthly average": "#38bdf8", "Deseasonalized trend": "#fbbf24"})
        trend = next(s for s in pe.PlotOption(chart)["series"] if s["name"].startswith("Deseasonalized"))
        return pe.Update(
            chart,
            SeriesParams=pe.SeriesParams(
                target=trend["id"],
                MarkLineParams=pe.MarkLineParams(
                    symbol="none",
                    DataParams=pe.DataParams(ComponentsParams=pe.ComponentsParams(pe.DataParams(yAxis=400, name="400 ppm"))),
                    LineStyleParams=pe.LineStyleParams(type="dashed", color="#94a3b8", width=1),
                    LabelParams=pe.LabelParams(formatter="400 ppm"),
                ),
            ),
        )
    ```

## Electricity generation by source

=== "R"

    <iframe src="../docs-site/real-world-gallery/r-html/electricity/index.html" title="Electricity generation by source in R" loading="lazy" width="100%" height="490"></iframe>

    [Open full size](../docs-site/real-world-gallery/r-html/electricity/index.html) · [Gallery program](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/real-world-gallery/gallery.R)

    ```r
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
    ```

=== "Python"

    <iframe src="../docs-site/real-world-gallery/html/electricity/index.html" title="Electricity generation by source in Python" loading="lazy" width="100%" height="490"></iframe>

    [Open full size](../docs-site/real-world-gallery/html/electricity/index.html) · [Gallery program](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/real-world-gallery/gallery.py)

    ```python
    def electricity():
        ordered = (
            load("electricity.csv")
            .with_columns(pl.col("source").cast(pl.Enum(SOURCES)))
            .sort(["source", "Year"])
            .with_columns(pl.col("Year").cast(pl.Utf8))
        )
        chart = pe.Areas(
            ordered,
            x="Year",
            y="generation_twh",
            group="source",
            stacked=True,
            smooth=False,
            theme="nocturne",
            height=720,
            TitleParams=pe.TitleParams(
                text="World electricity by source",
                subtext="Our World in Data and Ember, terawatt-hours, 1900–2025. Published zeros stay zero. Bands connect the annual totals. Coal sits at the bottom of the stack.",
                left=18, top=10, width="78%", itemGap=6,
                TextStyleParams=pe.TextStyleParams(fontSize=20, fontWeight="bold"),
                SubtextStyleParams=pe.SubtextStyleParams(fontSize=13, lineHeight=18),
            ),
            XAxisParams=pe.XAxisParams(name="Year", nameLocation="middle", nameGap=32, AxisLabelParams=pe.AxisLabelParams(hideOverlap=True)),
            YAxisParams=pe.YAxisParams(name="Terawatt-hours", min=0, nameLocation="middle", nameGap=56),
            GridParams=pe.GridParams(top=132, bottom=86, left=78, right=28, containLabel=True),
            LegendParams=pe.LegendParams(show=True, type="scroll", top=62, left="center"),
            DataZoomParams=pe.DataZoomParams(
                InsideZoomParams=pe.InsideZoomParams(
                    xAxisIndex=0, start=0, end=100, filterMode="none"
                ),
                SliderZoomParams=pe.SliderZoomParams(
                    xAxisIndex=0, start=0, end=100, filterMode="none", show=True, height=18, bottom=12
                ),
            ),
        )
        return paint(chart, SOURCE_COLOR, area=True)
    ```

## Exoplanet periods

=== "R"

    <iframe src="../docs-site/real-world-gallery/r-html/planets/index.html" title="Exoplanet periods in R" loading="lazy" width="100%" height="490"></iframe>

    [Open full size](../docs-site/real-world-gallery/r-html/planets/index.html) · [Gallery program](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/real-world-gallery/gallery.R)

    ```r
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
    ```

=== "Python"

    <iframe src="../docs-site/real-world-gallery/html/planets/index.html" title="Exoplanet periods in Python" loading="lazy" width="100%" height="490"></iframe>

    [Open full size](../docs-site/real-world-gallery/html/planets/index.html) · [Gallery program](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/real-world-gallery/gallery.py)

    ```python
    def planets():
        catalog = load("exoplanets.csv").select(
            "period_days", "radius_earth", "year", "planet", "method", "distance_parsec"
        )
        return pe.Points(
            catalog,
            x="period_days",
            y="radius_earth",
            theme="observatory",
            height=740,
            TitleParams=pe.TitleParams(
                text="Confirmed planets",
                subtext="NASA Exoplanet Archive. Period and radius use logarithmic scales. Color is the year the planet was reported. The window opens on 0.3 to 1,000 days; the slider still reaches the longest published period.",
                left=18, top=10, width="78%", itemGap=6,
                TextStyleParams=pe.TextStyleParams(fontSize=20, fontWeight="bold"),
                SubtextStyleParams=pe.SubtextStyleParams(fontSize=13, lineHeight=18),
            ),
            XAxisParams=pe.XAxisParams(type="log", name="Orbital period (days)", nameLocation="middle", nameGap=36, min=0.1),
            YAxisParams=pe.YAxisParams(type="log", name="Radius (Earth radii)", nameLocation="middle", nameGap=48, scale=True),
            GridParams=pe.GridParams(top=124, bottom=86, left=72, right=88, containLabel=True),
            SeriesParams=pe.SeriesParams(ItemStyleParams=pe.ItemStyleParams(opacity=0.55)),
            LegendParams=pe.LegendParams(show=False),
            DataZoomParams=pe.DataZoomParams(
                InsideZoomParams=pe.InsideZoomParams(
                    xAxisIndex=0, startValue=0.3, endValue=1000, filterMode="none"
                ),
                SliderZoomParams=pe.SliderZoomParams(
                    xAxisIndex=0, startValue=0.3, endValue=1000, filterMode="none", show=True, height=18, bottom=12
                ),
            ),
            TooltipParams=pe.TooltipParams(
                formatter="{@planet}<br/>{@method}<br/>Reported {@year}<br/>{@period_days} days<br/>{@radius_earth} Earth radii",
            ),
            VisualMapParams=pe.VisualMapParams(
                dimension=2,
                min=1992,
                max=2026,
                precision=0,
                calculable=True,
                orient="vertical",
                right=8,
                top="middle",
                text=["2026", "1992"],
                InRangeParams=pe.InRangeParams(color=["#64748b", "#38bdf8", "#fbbf24", "#f97316"]),
            ),
        )
    ```

## Income and well-being

=== "R"

    <iframe src="../docs-site/real-world-gallery/r-html/wellbeing/index.html" title="Income and well-being in R" loading="lazy" width="100%" height="490"></iframe>

    [Open full size](../docs-site/real-world-gallery/r-html/wellbeing/index.html) · [Gallery program](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/real-world-gallery/gallery.R)

    ```r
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
    ```

=== "Python"

    <iframe src="../docs-site/real-world-gallery/html/wellbeing/index.html" title="Income and well-being in Python" loading="lazy" width="100%" height="490"></iframe>

    [Open full size](../docs-site/real-world-gallery/html/wellbeing/index.html) · [Gallery program](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/real-world-gallery/gallery.py)

    ```python
    def wellbeing():
        raw = load("wellbeing.csv")
        view = raw.with_columns(pl.col("population").sqrt().alias("diameter")).select(
            "gdp_per_capita", "life_expectancy", "diameter", "population", "country", "region"
        )
        low = float(view["diameter"].min())
        high = float(view["diameter"].max())
        # The size scale has to be present at construction. A numeric visualMap
        # dimension is what keeps population, country, and diameter in the dataset.
        regions = list(dict.fromkeys(view["region"].to_list()))
        maps = [
            pe.VisualMapParams(
                show=False,
                dimension=2,
                seriesIndex=index,
                min=low,
                max=high,
                InRangeParams=pe.InRangeParams(symbolSize=[6, 64], color=[REGION_COLOR[name], REGION_COLOR[name]]),
            )
            for index, name in enumerate(regions)
        ]
        chart = pe.Points(
            view,
            x="gdp_per_capita",
            y="life_expectancy",
            group="region",
            theme="editorial",
            height=740,
            TitleParams=pe.TitleParams(
                text="Income and length of life, 2023",
                subtext="World Bank. Income is GDP per capita, PPP, constant international dollars. Diameter is a display scale of the square root of population, from 6 to 64 pixels. The hover shows the population count.",
                left=18, top=10, width="78%", itemGap=6,
                TextStyleParams=pe.TextStyleParams(fontSize=20, fontWeight="bold"),
                SubtextStyleParams=pe.SubtextStyleParams(fontSize=13, lineHeight=18),
            ),
            XAxisParams=pe.XAxisParams(type="log", name="GDP per capita", nameLocation="middle", nameGap=36),
            YAxisParams=pe.YAxisParams(scale=True, name="Life expectancy (years)", nameLocation="middle", nameGap=48),
            GridParams=pe.GridParams(top=128, bottom=78, left=72, right=250, containLabel=True),
            LegendParams=pe.LegendParams(show=True, type="scroll", orient="vertical", right=12, top=108, left="auto"),
            TooltipParams=pe.TooltipParams(
                formatter="{@country}<br/>{@region}<br/>{@life_expectancy} years<br/>{@gdp_per_capita} international dollars<br/>{@population} people",
            ),
            VisualMapParams=pe.VisualMapParams(ComponentsParams=pe.ComponentsParams(items=maps)),
        )
        # Legend swatches read the series color. The hidden size scale uses the same color.
        return paint(chart, REGION_COLOR, scatter=True)
    ```

## Life expectancy by country

=== "R"

    <iframe src="../docs-site/real-world-gallery/r-html/longevity/index.html" title="Life expectancy by country in R" loading="lazy" width="100%" height="490"></iframe>

    [Open full size](../docs-site/real-world-gallery/r-html/longevity/index.html) · [Gallery program](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/real-world-gallery/gallery.R)

    ```r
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
    ```

=== "Python"

    <iframe src="../docs-site/real-world-gallery/html/longevity/index.html" title="Life expectancy by country in Python" loading="lazy" width="100%" height="490"></iframe>

    [Open full size](../docs-site/real-world-gallery/html/longevity/index.html) · [Gallery program](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/real-world-gallery/gallery.py)

    ```python
    def longevity(atlas):
        measured = load("life_expectancy.csv")
        low = float(measured["life_expectancy"].min())
        high = float(measured["life_expectancy"].max())
        return pe.Choropleth(
            measured,
            region="region_name",
            value="life_expectancy",
            map=atlas,
            theme="nocturne",
            height=760,
            TitleParams=pe.TitleParams(
                text="Life expectancy, 2023",
                subtext="World Bank, years. Countries without a published 2023 value, or without a matching name on this map, stay unshaded. The scale runs from the shortest to the longest life in the matched table.",
                left=18, top=10, width="78%", itemGap=6,
                TextStyleParams=pe.TextStyleParams(fontSize=20, fontWeight="bold"),
                SubtextStyleParams=pe.SubtextStyleParams(fontSize=13, lineHeight=18),
            ),
            TooltipParams=pe.TooltipParams(formatter="{b}: {c} years"),
            LegendParams=pe.LegendParams(show=False),
            SeriesParams=pe.SeriesParams(ItemStyleParams=pe.ItemStyleParams(areaColor="#1c2e3d", borderColor="#9ec3d6", borderWidth=0.6)),
            VisualMapParams=pe.VisualMapParams(
                min=low,
                max=high,
                precision=1,
                text=["Longer", "Shorter"],
                InRangeParams=pe.InRangeParams(color=["#1e3a5f", "#0f766e", "#34d399", "#fde68a"]),
            ),
        )
    ```

## World population by region

=== "R"

    <iframe src="../docs-site/real-world-gallery/r-html/population/index.html" title="World population by region in R" loading="lazy" width="100%" height="490"></iframe>

    [Open full size](../docs-site/real-world-gallery/r-html/population/index.html) · [Gallery program](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/real-world-gallery/gallery.R)

    ```r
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
    ```

=== "Python"

    <iframe src="../docs-site/real-world-gallery/html/population/index.html" title="World population by region in Python" loading="lazy" width="100%" height="490"></iframe>

    [Open full size](../docs-site/real-world-gallery/html/population/index.html) · [Gallery program](https://github.com/AdrianAntico/PlotEngine/blob/main/docs-site/real-world-gallery/gallery.py)

    ```python
    def population():
        nodes = load("population.csv")
        root = nodes.filter(pl.col("id") == "WLD")
        regions = nodes.filter(pl.col("parent") == "WLD").sort("value", descending=True)
        countries = pl.concat([
            nodes.filter(pl.col("parent") == region).sort("value", descending=True)
            for region in regions["id"].to_list()
        ])
        ordered = pl.concat([root, regions, countries])
        return pe.Sunburst(
            ordered,
            roots=["WLD"],
            label="label",
            theme="nocturne",
            height=820,
            TitleParams=pe.TitleParams(
                text="Where the world's people lived, 2023",
                subtext="World Bank population. The center is the sum of the countries in this chart, 8,039,550,134. Click a region to open it. Supplied additive values. Sibling order is the input order.",
                left=18, top=10, width="78%", itemGap=6,
                TextStyleParams=pe.TextStyleParams(fontSize=20, fontWeight="bold"),
                SubtextStyleParams=pe.SubtextStyleParams(fontSize=13, lineHeight=18),
            ),
            TooltipParams=pe.TooltipParams(formatter="{b}: {c}"),
            SeriesParams=pe.SeriesParams(
                radius=["0%", "78%"],
                center=["50%", "56%"],
                # Series minAngle inflates small slices. Zero keeps the published shares.
                # Level labels still hide a slice under 14 degrees. Hover names the rest.
                minAngle=0,
                LabelParams=pe.LabelParams(fontSize=12),
            ),
        )
    ```
