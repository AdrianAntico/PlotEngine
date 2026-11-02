test_that("readme R examples execute and appear in the README", {
  root <- normalizePath(testthat::test_path("../.."), winslash = "/", mustWork = TRUE)
  library(data.table)
  source(file.path(root, "inst/examples/readme/examples.R"), local = TRUE)
  eval(parse(text = readme_r_fixtures))
  readme <- paste(readLines(file.path(root, "README.md"), warn = FALSE, encoding = "UTF-8"), collapse = "\n")
  expect_true(length(readme_r_examples) >= 40)
  for (id in names(readme_r_examples)) {
    code <- readme_r_examples[[id]]
    expect_true(grepl(code, readme, fixed = TRUE), info = id)
    eval(parse(text = code))
  }
  expect_true(file.exists(file.path(root, "man/figures/readme-m6/lines-single-minimal-r.png")))
})
