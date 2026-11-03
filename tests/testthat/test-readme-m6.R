test_that("readme R examples execute alone and appear in the README", {
  root <- normalizePath(testthat::test_path("../.."), winslash = "/", mustWork = TRUE)
  source(file.path(root, "inst/examples/readme/examples.R"), local = TRUE)
  readme <- paste(readLines(file.path(root, "README.md"), warn = FALSE, encoding = "UTF-8"), collapse = "\n")
  expect_true(length(readme_r_examples) >= 40)
  for (id in names(readme_r_examples)) {
    code <- readme_r_examples[[id]]
    expect_true(grepl(code, readme, fixed = TRUE), info = id)
    env <- new.env(parent = globalenv())
    eval(parse(text = code), envir = env)
  }
  expect_true(file.exists(file.path(root, "man/figures/readme-m6/lines-single-minimal-r.png")))
  expect_true(file.exists(file.path(root, "man/figures/readme-m6/theme-studio.png")))
  expect_true(file.exists(file.path(root, "man/figures/readme-m6/theme-orchid.png")))
})
