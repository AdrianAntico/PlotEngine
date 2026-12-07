test_that("targeted schema lookups retain the complete authority's findings", {
  n <- asNamespace("PlotEngine")
  full <- n$.vi_cfg_schema()
  examples <- list(list(xAxis=list(type="category"),series=list(list(type="bar",data=c(1,3)))),
                   list(series=list(list(type="line",xAxisIndex="bad"))),
                   list(tooltip=list(trigger="other"), private=list(supplied=1)))
  findings <- function(option,schema,allow) {
    report <- n$.vi_cfg_report_new()
    n$.vi_cfg_validate_root(option,schema,report,allow)
    n$.vi_cfg_report_list(report)
  }
  for (allow in c(FALSE,TRUE)) for (option in examples)
    expect_identical(findings(option,n$.vi_cfg_validation_schema(),allow),findings(option,full,allow))
})

test_that("a derived registry still checks modified entries and duplicate names", {
  n <- asNamespace("PlotEngine")
  registry <- vi_designs()
  registry$entries[[1L]]$native$bad <- function() FALSE
  expect_error(n$.vi_registry_check(registry),"portable")
  registry <- vi_designs()
  names(registry$entries)[2L] <- names(registry$entries)[1L]
  expect_error(n$.vi_registry_check(registry),"unique")
})

test_that("published option reuse isolates edits and ends with the export", {
  n <- asNamespace("PlotEngine")
  chart <- Lines(data.table::data.table(x=1:4,y=c(3,5,1,9)),x="x",y="y")
  WithOptionCache({
    revision <- n$.vi_option_stamp(chart)
    expected <- n$.vi_plot_option_compute(chart)
    first <- n$.vi_publication_option(chart,revision)
    expect_identical(first,expected)
    data.table::setattr(first,"test-marker",TRUE)
    expect_identical(n$.vi_publication_option(chart,revision),expected)
    edited <- Update(chart,TitleParams=TitleParams(text="Updated"))
    expect_false(identical(n$.vi_option_stamp(edited),revision))
    expect_identical(n$.vi_publication_option(edited,n$.vi_option_stamp(edited)),n$.vi_plot_option_compute(edited))
  })
  expect_null(n$.vi_cfg_env$publication_cache)
})

test_that("option-only resolution preserves options and leaves diagnostics available", {
  n <- asNamespace("PlotEngine")
  WithOptionCache({
    for (option in list(list(), list(xAxis=list(type="category"), yAxis=list(type="value")),
                        list(series=list(list(type="line",data=c(2,4,8)))))) {
      preview <- n$.vi_basis_resolve(user=option, validate=FALSE, option_only=TRUE)
      inspected <- n$.vi_basis_resolve(user=option, validate=FALSE)
      expect_identical(names(preview), "option")
      expect_identical(preview$option, inspected$option)
      expect_s3_class(inspected$report, "vi_config_report")
    }
  })
})

test_that("cached field classification retains paths, changes and refusals", {
  valid <- list(xAxis=list(type="category"), legend=list(show=TRUE))
  invalid <- list(xAxis=list(type="category"), legend=list(show="invalid"))
  alternate <- list(yAxis=list(type="category"), legend=list(show=TRUE))
  inputs <- list(valid, invalid, alternate, valid)
  reference <- lapply(inputs,vi_config_diagnose)
  expect_identical(WithOptionCache(lapply(inputs,vi_config_diagnose)),reference)
  expect_true(any(nzchar(reference[[2]]$reason)))
})

test_that("cached native theme fields retain separate parents and caller edits", {
  build <- function(parent, color) Theme(name="controlled",extends=parent,
    AxisParams=AxisParams(axis=c("x","y"),AxisLabelParams=AxisLabelParams(color=color)))
  resolve <- function() list(build("journal","#123456"),build("nocturne","#123456"),
                             build("journal","#654321"),build("journal","#123456"))
  expect_identical(WithOptionCache(resolve()),resolve())
})
