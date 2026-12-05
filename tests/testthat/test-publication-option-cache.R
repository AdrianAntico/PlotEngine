test_that("scoped native resolutions are independent and track the full input", {
  resolve <- getFromNamespace(".vi_basis_resolve","PlotEngine")
  state <- getFromNamespace(".vi_cfg_env","PlotEngine")
  user <- list(title=list(text="Store A"))
  expected <- resolve(user=user)
  WithOptionCache({
    first <- resolve(user=user)
    expect_identical(first, expected)
    expect_gt(length(ls(state$publication_cache$entries)), 0L)
    first$option$title$text <- "locally edited"
    expect_identical(WithOptionCache(resolve(user=user)), expected)
    user$title$text <- "Store B"
    expect_false(identical(resolve(user=user), expected))
  })
  expect_null(state$publication_cache)
  expect_error(WithOptionCache(stop("interrupt export")),"interrupt export")
  expect_null(state$publication_cache)
})
