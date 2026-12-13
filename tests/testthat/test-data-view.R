test_that("Data View is typed and uses a single shared TableEngine runtime", {
  d <- data.table::data.table(month = c("May", "Jun"), store = c("A", "B"),
                              sales = c(8, 13), orders = c(4, 7))
  plots <- list(Lines(d, x = "month", y = "sales"), Bars(d, x = "month", y = "sales"),
                Points(d, x = "orders", y = "sales"),
                Heatmap(d, x = "month", y = "store", value = "sales"))
  for (chart in plots) {
    view <- PlotOption(chart)$toolbox$feature$dataView
    expect_true(view$show)
    expect_true(view$readOnly)
  }
  off <- Lines(d, x = "month", y = "sales", ToolboxParams = ToolboxParams(
    FeatureParams = FeatureParams(DataViewParams = DataViewParams(show = FALSE))))
  expect_false(PlotOption(off)$toolbox$feature$dataView$show)
  expect_equal(sum(Assets()$scripts == "vi-table.js"), 1)
  expect_true(file.exists(Assets()$sources[["vi-table.js"]]))
})

test_that("Data View validates the same layout choices as Python", {
  data <- data.table::data.table(month=c("Jan","Feb"),sales=c(8,9),plan=c(9,9))
  for (layout in c("wide","long")) {
    chart <- Lines(data, x="month", y=c("sales","plan"),
                   ToolboxParams=ToolboxParams(FeatureParams=FeatureParams(
                     DataViewParams=DataViewParams(layout=layout))))
    expect_identical(PlotOption(chart)$toolbox$feature$dataView$layout,layout)
  }
  expect_error(DataViewParams(layout="diagonal"),"layout")
})
