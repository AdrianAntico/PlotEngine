bar_option <- function(title) {
  list(
    title = list(text = title),
    xAxis = list(type = "category", data = list("Jan", "Feb")),
    yAxis = list(type = "value"),
    series = list(list(type = "bar", data = c(1, 2)))
  )
}

test_that("tabs keep one panel visible, link a copy, and leave the caller unchanged", {
  chart <- vi_render(bar_option("Intake"), width = 640, height = 400, elementId = "stay-intake")
  owned <- vi_render(
    vi_chart(bar_option("Owned"), vi_controls(group = "owned")),
    elementId = "stay-owned"
  )
  tabs <- vi_tabs(
    list(Intake = chart, Report = bar_option("Report"), Owned = owned),
    selected = 2L,
    height = "320px",
    link = NULL
  )
  expect_s3_class(tabs, "vi_tabs")
  expect_identical(tabs$contract, "visualizationintelligence.tabs")
  expect_identical(tabs$version, "0.3.0")
  expect_identical(tabs$titles, c("Intake", "Report", "Owned"))
  expect_identical(tabs$selected, 2L)
  expect_identical(tabs$height, "320px")
  expect_null(tabs$link)
  expect_null(chart$x$controls$group)
  expect_identical(chart$width, 640)
  expect_identical(chart$elementId, "stay-intake")
  expect_identical(owned$x$controls$group, "owned")
  expect_false(owned$x$controls$connect)
  expect_identical(tabs$widgets[[3]]$x$controls$group, "owned")
  expect_identical(tabs$widgets[[1]]$width, "100%")
  expect_identical(tabs$widgets[[1]]$elementId, "stay-intake")

  linked <- vi_tabs(
    list(chart, bar_option("Report")),
    titles = c("Intake", "Report"),
    link = "shared"
  )
  expect_null(chart$x$controls$group)
  expect_false(chart$x$controls$connect)
  expect_identical(linked$widgets[[1]]$x$controls$group, "shared")
  expect_true(linked$widgets[[1]]$x$controls$connect)
  expect_true(linked$widgets[[2]]$x$controls$connect)
  expect_error(
    vi_tabs(list(owned, bar_option("Other")), link = "shared"),
    "owned"
  )
  expect_identical(owned$x$controls$group, "owned")

  html <- as.character(vi_tabs_html(tabs))
  panels <- regmatches(html, gregexpr("<div class=\"vi-tab-panel\"[^>]*>", html))[[1]]
  expect_length(panels, 3L)
  expect_match(panels[[1]], "hidden", fixed = TRUE)
  expect_no_match(panels[[2]], "hidden", fixed = TRUE)
  expect_match(panels[[3]], "hidden", fixed = TRUE)
  expect_match(html, "is-selected", fixed = TRUE)
  expect_match(html, "aria-selected=\"true\"", fixed = TRUE)
  expect_match(html, ">Intake</button>", fixed = TRUE)
  expect_match(html, ">Report</button>", fixed = TRUE)
  expect_match(html, "data-vi-tabs=\"0.3.0\"", fixed = TRUE)
  expect_match(html, "data-vi-tabs-link=\"\"", fixed = TRUE)
  expect_match(html, "void panels[index].offsetWidth", fixed = TRUE)
  expect_match(html, "dispatchEvent(new Event('resize'))", fixed = TRUE)
  expect_match(html, "height:320px", fixed = TRUE)
  expect_no_match(html, "eval(", fixed = TRUE)
  expect_no_match(html, "d3.", fixed = TRUE)
  expect_no_match(html, "echarts-gl", fixed = TRUE)

  tags <- htmltools::as.tags(tabs)
  expect_s3_class(tags, "shiny.tag.list")
  expect_match(as.character(tags), "vi-tab-list", fixed = TRUE)
  if (requireNamespace("knitr", quietly = TRUE)) {
    printed <- knitr::knit_print(tabs)
    expect_s3_class(printed, "knit_asis")
  }

  expect_error(vi_tabs(list(bar_option("A")), selected = 2L), "selected")
  expect_error(vi_tabs(list(bar_option("A")), selected = 0), "positive integer")
  expect_error(vi_tabs(data.frame(x = 1)), "nonempty list")
  expect_s3_class(vi_tabs(list(vi_board(list(bar_option("A"))))), "vi_tabs")
  expect_error(vi_tabs(list(bar_option("A"), bar_option("B")), titles = "Only"), "titles")
  expect_error(vi_tabs(list(bar_option("A")), link = ""), "link")
  expect_error(vi_tabs(list(bar_option("A")), height = "400"), "height")
})

test_that("sections nest boards, open the requested details, and share a link", {
  left <- vi_render(bar_option("Left"), elementId = "section-left")
  sections <- vi_sections(
    list(
      Flow = list(left, bar_option("Right")),
      Detail = bar_option("Detail")
    ),
    columns = 2L,
    link = "report",
    open = c(TRUE, FALSE),
    section_gap = "24px",
    height = "280px"
  )
  expect_s3_class(sections, "vi_sections")
  expect_identical(sections$contract, "visualizationintelligence.sections")
  expect_identical(sections$version, "0.3.0")
  expect_identical(sections$titles, c("Flow", "Detail"))
  expect_length(sections$boards, 2L)
  expect_identical(sections$boards[[1]]$columns, 2L)
  expect_identical(sections$boards[[1]]$mode, "auto")
  expect_length(sections$boards[[1]]$panels, 2L)
  expect_length(sections$boards[[2]]$panels, 1L)
  expect_identical(sections$boards[[1]]$link, "report")
  expect_identical(sections$boards[[1]]$panels[[1]]$widget$x$controls$group, "report")
  expect_true(sections$boards[[1]]$panels[[1]]$widget$x$controls$connect)
  expect_null(left$x$controls$group)
  expect_identical(left$elementId, "section-left")
  expect_identical(sections$open, c(TRUE, FALSE))

  html <- as.character(vi_sections_html(sections))
  expect_match(html, "<details class=\"vi-section\" open>", fixed = TRUE)
  expect_match(html, "<details class=\"vi-section\">", fixed = TRUE)
  expect_match(html, "<summary>Flow</summary>", fixed = TRUE)
  expect_match(html, "<summary>Detail</summary>", fixed = TRUE)
  expect_match(html, "vi-board-counted", fixed = TRUE)
  expect_match(html, "--vi-board-columns:2", fixed = TRUE)
  expect_match(html, "data-vi-sections=\"0.3.0\"", fixed = TRUE)
  expect_match(html, "data-vi-sections-link=\"report\"", fixed = TRUE)
  expect_match(html, "gap:24px", fixed = TRUE)
  expect_match(html, "height:280px", fixed = TRUE)
  expect_match(html, "@container vi-board (max-width:720px)", fixed = TRUE)
  expect_match(html, "void this.offsetWidth", fixed = TRUE)
  expect_match(html, "dispatchEvent(new Event('resize'))", fixed = TRUE)
  expect_no_match(html, "eval(", fixed = TRUE)

  plain <- vi_sections(list(bar_option("Only")), collapsible = FALSE, titles = "Only")
  plain_html <- as.character(vi_sections_html(plain))
  expect_no_match(plain_html, "<details", fixed = TRUE)
  expect_match(plain_html, "<h2>Only</h2>", fixed = TRUE)
  expect_match(plain_html, "vi-board-auto", fixed = TRUE)

  solo <- vi_sections(list(vi_chart(bar_option("Solo"))))
  expect_length(solo$boards[[1]]$panels, 1L)
  expect_identical(solo$titles, "Section 1")

  tags <- htmltools::as.tags(sections)
  expect_s3_class(tags, "shiny.tag.list")
  expect_match(as.character(tags), "vi-section", fixed = TRUE)
  if (requireNamespace("knitr", quietly = TRUE)) {
    printed <- knitr::knit_print(plain)
    expect_s3_class(printed, "knit_asis")
  }

  expect_error(vi_sections(data.frame(x = 1)), "nonempty list")
  expect_error(vi_sections(list(bar_option("A")), collapsible = "yes"), "collapsible")
  expect_error(
    vi_sections(list(bar_option("A"), bar_option("B")), open = c(TRUE, TRUE, FALSE)),
    "open"
  )
  expect_error(vi_sections(list(bar_option("A")), section_gap = "wide"), "section_gap")
  expect_error(vi_sections(list(vi_board(list(bar_option("A"))))), "list of charts")
})
