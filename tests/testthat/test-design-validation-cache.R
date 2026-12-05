test_that("registry reuse revalidates edited entries and rejects invalid values", {
  original <- vi_designs()
  expect_identical(vi_designs(), original)
  changed <- original
  first <- names(changed$entries)[1L]
  changed$entries[[first]]$settings$bad <- Inf
  expect_error(vi_design_inspect(changed, first), "finite")
  changed <- original
  changed$entries[[first]]$name <- "mismatch"
  expect_error(vi_design_inspect(changed, first), "Malformed design entry")
  expect_identical(vi_design_inspect(original, first), original$entries[[first]])
})
