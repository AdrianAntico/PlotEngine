test_that("long group labels remain in partition headers", {
  label <- "Northwest planning desk \u2014 primary series"
  d <- data.table::data.table(Date = 1:4, Revenue = c(1, 2, 3, 4), Desk = label)
  board <- .pe_family_engines$Lines(d, "Date", "Revenue", group = "Desk", display = "grid")
  html <- paste(as.character(vi_board_html(board)), collapse = "\n")
  expect_match(html, label, fixed = TRUE)
  expect_match(html, "vi-partition-header", fixed = TRUE)
  expect_match(html, "overflow-wrap:anywhere", fixed = TRUE)
  expect_false(grepl("vi-partition-header{display:none", html, fixed = TRUE))
})
