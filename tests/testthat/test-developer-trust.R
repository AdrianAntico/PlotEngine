test_that("trust is one session flag and is not stored on vi_config", {
  s1 <- new.env(parent = emptyenv())
  s2 <- new.env(parent = emptyenv())
  cfg <- vi_config(trust = TRUE, session = s1, title = "Kept")
  expect_false("trust" %in% names(cfg))
  expect_false("session" %in% names(cfg))
  expect_identical(cfg$title, "Kept")
  expect_true(isTRUE(s1$userData$visualizationintelligence_trust))
  expect_false(isTRUE(s2$userData$visualizationintelligence_trust))
  expect_true(isTRUE(VisualizationIntelligence:::.vi_trust_state$script))
  vi_config(title = "again")
  expect_true(isTRUE(s1$userData$visualizationintelligence_trust))
  expect_error(vi_config(trust = "yes"), "trust", class = "vi_parameter_error")
  expect_error(vi_config_update(cfg, session = s2), "session", class = "vi_parameter_error")
})

test_that("untrusted and trusted sessions enforce the same callback policy", {
  s_off <- new.env(parent = emptyenv())
  s_on <- new.env(parent = emptyenv())
  vi_config(trust = TRUE, session = s_on)
  d <- data.frame(x = c("A", "B"), y = c(1, 2))
  plain <- vi_chart(list(
    xAxis = list(type = "category", data = c("A", "B")),
    yAxis = list(type = "value"),
    series = list(list(type = "bar", data = c(1, 2)))
  ))
  effects <- data.frame(term = "A", effect = 1, lower = 0.5, upper = 1.5)
  VisualizationIntelligence:::.vi_with_session(s_off, {
    expect_false(VisualizationIntelligence:::.vi_trust_enabled())
    expect_error(vi_on("click", "function(p){return p.value;}"), "VI_CALLBACK")
    expect_error(vi_chart(list(
      tooltip = list(formatter = htmlwidgets::JS("function(p){return p.value;}")),
      xAxis = list(type = "category", data = c("A")),
      yAxis = list(type = "value"),
      series = list(list(type = "bar", data = c(1)))
    )), "VI_CALLBACK")
    expect_error(
      vi_controls(register_series = list(name = "box", render = htmlwidgets::JS("function(){return null;}"))),
      "custom executable renderers"
    )
    expect_s3_class(vi_render(plain), "htmlwidget")
    expect_s3_class(vi_render(Forest(effects, label = "term", estimate = "effect", lower = "lower", upper = "upper")), "htmlwidget")
    forged <- vi_spec("native", native = list(tooltip = list(formatter = list(javascript = "function(p){return p.value;}", trust = TRUE))))
    expect_error(vi_spec_render(forged), "SPEC_CALLBACK")
    expect_error(vi_spec_render(vi_spec("Bars", "d", list(XVar = "x", YVar = "y"), args = list(on_click = "function(p){return p.value;}")), list(d = d)), "SPEC_CALLBACK")
  })
  box <- new.env(parent = emptyenv())
  VisualizationIntelligence:::.vi_with_session(s_on, {
    expect_true(VisualizationIntelligence:::.vi_trust_enabled())
    box$authorized <- vi_chart(
      list(
        title = list(text = "Trusted"),
        xAxis = list(type = "category", data = c("A", "B")),
        yAxis = list(type = "value"),
        series = list(list(type = "bar", data = c(1, 2))),
        tooltip = list(formatter = htmlwidgets::JS("function(p){return 'VALUE-'+p.value;}"))
      ),
      vi_controls(on = list(vi_on("click", "function(p){window.viSpecClicked=p.value;}")))
    )
    expect_true(isTRUE(attr(box$authorized$option$tooltip$formatter, "vi_authorized")))
    expect_true(isTRUE(attr(box$authorized$controls$on[[1]]$handler, "vi_authorized")))
    promoted <- vi_spec_render(vi_spec("native", native = list(tooltip = list(formatter = list(javascript = "function(p){return p.value;}", trust = TRUE)))), render = FALSE)
    expect_true(isTRUE(attr(promoted$option$tooltip$formatter, "vi_authorized")))
    vi_config(title = "unchanged")
    expect_true(isTRUE(s_on$userData$visualizationintelligence_trust))
  })
  held <- box$authorized
  VisualizationIntelligence:::.vi_with_session(s_off, {
    widget <- vi_render(box$authorized)
    expect_s3_class(widget, "htmlwidget")
    wire <- as.character(htmlwidgets:::toJSON(widget$x))
    expect_false(grepl("vi_authorized", wire, fixed = TRUE))
    expect_false(grepl("vi_library", wire, fixed = TRUE))
    expect_true(grepl("VALUE-", wire, fixed = TRUE))
    modified <- vi_spec_modify(vi_spec("Bars", "d", list(XVar = "x", YVar = "y")), args = list(on_click = "function(p){return p.value;}"))
    expect_error(vi_spec_render(modified, list(d = d)), "SPEC_CALLBACK")
  })
  expect_identical(box$authorized$option$tooltip$formatter, held$option$tooltip$formatter)
  expect_true(isTRUE(VisualizationIntelligence:::.vi_trust_state$script))
  empty <- new.env(parent = emptyenv())
  VisualizationIntelligence:::.vi_with_session(empty, {
    expect_false(VisualizationIntelligence:::.vi_trust_enabled())
  })
  expect_false(isTRUE(s_off$userData$visualizationintelligence_trust))
})

test_that("one Shiny session does not authorize another", {
  skip_if_not_installed("shiny")
  s_a <- shiny::MockShinySession$new()
  s_b <- shiny::MockShinySession$new()
  shiny::withReactiveDomain(s_a, {
    vi_config(trust = TRUE)
    expect_true(VisualizationIntelligence:::.vi_trust_enabled())
    expect_s3_class(vi_on("click", "function(){return 1;}")$handler, "JS_EVAL")
  })
  shiny::withReactiveDomain(s_b, {
    expect_false(VisualizationIntelligence:::.vi_trust_enabled())
    expect_error(vi_on("click", "function(){return 1;}"), "VI_CALLBACK")
  })
  expect_true(isTRUE(s_a$userData$visualizationintelligence_trust))
  expect_false(isTRUE(s_b$userData$visualizationintelligence_trust))
  expect_true(isTRUE(VisualizationIntelligence:::.vi_trust_state$script))
})
