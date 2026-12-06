test_that("publication preserves the reference JSON and callback paths across edits", {
  make <- function(y, title) Lines(data.table::data.table(day = seq_along(y), units = y),
    x = "day", y = "units", TitleParams = TitleParams(text = title), LabelParams = LabelParams(show = FALSE))
  for (chart in list(make(c(1 + 2^-52, 2, NA, 4), "first"),
                     make(c(4, 5, 6, 7), "next </script>"))) {
    widget <- vi_widget(chart)
    for (edited in c(FALSE, TRUE)) {
      if (edited) {
        widget$x$option$title$text <- "edited"
        widget$x$option$tooltip$formatter <- htmlwidgets::JS("function(){return 'changed';}")
      }
      reference <- widget
      reference$preRenderHook <- NULL
      expected <- htmlwidgets:::createPayload(reference)
      actual <- htmlwidgets:::createPayload(widget)
      expect_identical(actual$evals, expected$evals)
      if (edited) expect_true(length(actual$evals) > 0)
      expect_identical(as.character(htmlwidgets:::toJSON(actual)),
                       as.character(htmlwidgets:::toJSON(expected)))
    }
  }
})

test_that("changing observations still go through publication validation", {
  option <- list(series = list(list(type = "line", encode = list(x = "day", y = "units"))),
                 dataset = list(source = list(day = 1:2, units = c(2, 3))))
  controls <- vi_controls_for_widget(vi_controls())
  expect_identical(.vi_widget_wire(option, controls),
                   .vi_prepare_widget_wire(list(option = option, controls = controls)))
  option$dataset$source$units[2] <- Inf
  expect_error(.vi_widget_wire(option, controls), "Inf")
})

test_that("transport planning follows changes in mappings, labels and callbacks", {
  data <- data.table::data.table(day = 1:3, a = 2:4, b = 3:5)
  chart <- Lines(data, x = "day", y = "a")
  chart$specification$configuration$native$visualMap <- NULL
  chart$specification$controls <- vi_controls()
  option <- list(series = list(list(type = "line", encode = list(x = "day", y = "a"))))
  expect_identical(.vi_payload_plan(chart, option, "auto")$columns, c("day", "a"))
  option$series[[1]]$label <- list(formatter = "{@b}")
  expect_identical(.vi_payload_plan(chart, option, "auto")$columns, c("day", "a", "b"))
  option$tooltip <- list(formatter = htmlwidgets::JS("function(p){return p.name}"))
  expect_true(.vi_payload_plan(chart, option, "auto")$rows)
  expect_false(.vi_payload_plan(chart, option, "columns")$rows)
})
