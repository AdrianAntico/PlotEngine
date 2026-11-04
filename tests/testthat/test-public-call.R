# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
test_that("short names match the long constructors and survive save and reopen", {
  stages <- data.frame(stage=c("Seen","Kept"), n=c(8,3))
  named <- .pe_family_engines$Funnel(data=stages, label="stage", value="n", title="Pipeline")
  positional <- .pe_family_engines$Funnel(stages, "stage", "n", title="Pipeline")
  expect_equal(vi_plot_option(named)$series[[1]]$data, vi_plot_option(positional)$series[[1]]$data)
  edited <- vi_customize(named, title="Revised pipeline")
  path <- tempfile(fileext=".rds")
  vi_save(edited, path)
  expect_equal(vi_plot_option(vi_open(path)), vi_plot_option(edited))
  expect_error(.pe_family_engines$Funnel(stages, "stage", "n", label="stage"), "supply label once")
  expect_error(.pe_family_engines$Funnel(label="stage", value="n"), "supply data")

  slices <- data.frame(name=c("A","B"), n=c(1,2))
  expect_equal(.pe_family_engines$Pie(data=slices, label="name", value="n")$option$series[[1]]$data,
               .pe_family_engines$Pie(slices, "name", "n")$option$series[[1]]$data)
  bins <- data.frame(lo=c(0,1), hi=c(1,2), n=c(4,1))
  expect_equal(.pe_family_engines$Histogram(data=bins, lower="lo", upper="hi", count="n")$option$series[[1]]$data,
               .pe_family_engines$Histogram(bins, "lo", "hi", "n")$option$series[[1]]$data)
  boxes <- data.frame(item="A", lo=0, q1=1, mid=2, q3=3, hi=4)
  expect_equal(.pe_family_engines$Boxes(data=boxes, label="item", lower="lo", q1="q1", median="mid", q3="q3", upper="hi")$option$series[[1]]$data,
               .pe_family_engines$Boxes(boxes, "item", "lo", "q1", "mid", "q3", "hi")$option$series[[1]]$data)
})

test_that("evolution, gauge, and discovery use the public roles", {
  states <- data.frame(t=c(0,1), id=c("a","a"), x=c(1,1), y=c(2,5))
  named <- Evolution(data=states, x="x", y="y", time="t", keys="id")
  positional <- Evolution(states, "x", "y", "t", "id")
  expect_equal(named$x$option$series[[1]]$encode, positional$x$option$series[[1]]$encode)
  gauge <- data.frame(name="Yield", value=62.5)
  expect_equal(vi_plot_option(.pe_family_engines$Gauge(data=gauge, value="value", min=0, max=100, label="name"))$series[[1]]$data,
               vi_plot_option(.pe_family_engines$Gauge(gauge, "value", 0, 100, "name"))$series[[1]]$data)
  expect_error(.pe_family_engines$Gauge(data=gauge, value="value"), "supply min and max")
  cards <- vi_discover("pie", compact=TRUE, executable=TRUE, limit=8)
  pie <- Filter(function(card) identical(card$id, "echarts.pie"), cards)[[1]]
  expect_identical(pie$construction_status, "PUBLIC_CALLABLE")
  expect_identical(pie$constructors[[1]]$call, "Pie(data, label, value)")
  expect_true("label" %in% unlist(pie$constructors[[1]]$argument_names))
  expect_true("data" %in% unlist(pie$constructors[[1]]$argument_names))

  pts <- data.frame(when=c("a","b"), amount=c(1,2))
  expect_equal(vi_plot_option(.pe_family_engines$Lines(data=pts, x="when", y="amount"))$series[[1]]$data,
               vi_plot_option(.pe_family_engines$Lines(pts, "when", "amount"))$series[[1]]$data)
  flows <- data.frame(src="a", dst="b", n=3)
  expect_equal(vi_plot_option(.pe_family_engines$Sankey(data=flows, source="src", target="dst", value="n"))$series[[1]]$links,
               vi_plot_option(.pe_family_engines$Sankey(flows, "src", "dst", "n"))$series[[1]]$links)
  expect_error(.pe_family_engines$Sankey(flows, data=flows), "supply data once")
})
