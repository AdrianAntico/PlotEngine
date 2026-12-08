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

test_that("accepted style fields preserve native diagnostics after edits and cross-field changes", {
  diagnose <- function(x) .vi_config_diagnose(x, TRUE, TRUE)
  option <- list(title=list(text="Original"), xAxis=list(min=1, max=4),
                 legend=list(show=TRUE), customNative="shared")
  changed <- option
  changed$xAxis$max <- 0
  style <- option
  style$legend$show <- function() TRUE
  collision <- option
  collision[["xAxis.max"]] <- -1
  series <- list(series=list(list(type="line",data=c(1,2)),list(type="scatter",data=c(3,4))))
  inputs <- list(option,option,changed,style,collision,series,series,option)
  expected <- lapply(inputs,diagnose)
  actual <- WithOptionCache(lapply(inputs,diagnose))
  expect_identical(actual,expected)
  expect_true(any(expected[[3]]$status=="invalid"))
  expect_true(any(expected[[4]]$status=="invalid"))
  expect_true(any(expected[[4]]$path=="customNative"))
  WithOptionCache({
    expect_equal(nrow(diagnose(option)),0L)
    mutated <- data.table::copy(option)
    mutated$legend$show <- factor("invalid")
    expect_true(any(diagnose(mutated)$status=="invalid"))
    expect_equal(nrow(diagnose(option)),0L)
  })
})

test_that("changing a nested parent property checks the exact edited path", {
  diagnose <- function(option) .vi_config_diagnose(option,allow_unknown=TRUE,invalid_only=TRUE)
  base <- list(legend=list(show=TRUE,textStyle=list(color="#abcdef",fontSize=15)),
               series=list(list(type="line",data=list(1,2)),
                           list(type="scatter",symbolSize=7)),
               customNative="retained")
  recolor <- base
  recolor$legend$textStyle$color <- "#334455"
  bad_nested <- recolor
  bad_nested$legend$textStyle$fontSize <- Inf
  bad_array <- recolor
  bad_array$series[[2]]$symbolSize <- function() 4
  resized <- base
  resized$series <- rev(resized$series)
  resized$series[[3]] <- list(type="bar", data=list(c(1,2),c(2,3)))
  inputs <- list(base,recolor,bad_nested,bad_array,resized,base)
  full <- lapply(inputs,diagnose)
  expect_identical(WithOptionCache(lapply(inputs,diagnose)),full)
  expect_true("legend.textStyle.fontSize" %in% full[[3]]$path)
  expect_true("series[1].symbolSize" %in% full[[4]]$path)
})

test_that("a publication reads one curated registry and later exports see replacements", {
  catalog <- getFromNamespace("vi_designs", "PlotEngine")
  original <- environment(catalog)
  isolated <- list2env(as.list(original), parent=parent.env(original))
  environment(catalog) <- isolated
  path <- tempfile(fileext=".json")
  on.exit(unlink(path))
  isolated$path <- path
  first <- vi_design_registry()
  second <- vi_design_register(first, "planner", settings=list(mode="dark"))
  writeLines(vi_design_export(first), path)
  WithOptionCache({
    expect_identical(catalog(), first)
    writeLines(vi_design_export(second), path)
    expect_identical(catalog(), first)
  })
  expect_identical(WithOptionCache(catalog()), second)
})

test_that("an empty typed theme contributes no role or parent settings", {
  option <- list(series=list(list(type="line")), xAxis=list(type="category"))
  resolve <- function(theme) .vi_basis_resolve(user=option, theme=theme)
  WithOptionCache({
    expect_identical(resolve(vi_config_theme()), resolve(NULL))
    inherited <- vi_config_theme(extends=vi_config_theme(option=list(backgroundColor="#123456")))
    expect_identical(resolve(inherited)$option$backgroundColor,"#123456")
  })
})

test_that("portable design validation preserves exact nested refusals", {
  valid <- list(axis=list(show=TRUE, breaks=c(0, 1)), notes=c("a", "b"), unset=NULL)
  expect_true(.vi_portable(valid))
  bad <- list(NA_character_, NA, NA_integer_, NaN, Inf, -Inf, matrix(1),
              structure("callback", class="JS_EVAL"), function() TRUE, new.env(),
              as.raw(1), quote(x), structure(1, names="x"),
              structure(list(1, 2), names=c("same", "same")))
  for (value in bad) {
    expect_false(.Call(C_pe_portable_design,list(data=value)))
    expect_error(.vi_portable(list(data=value)), "definition/1")
  }
})
