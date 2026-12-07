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

test_that("materialized defaults keep null, deletion and replacement semantics", {
  ns <- asNamespace("PlotEngine")
  options <- list(list(title=list(text="Title",subtext=NULL),t=vi_clear()),
                  list(title=list(text="Title",subtext=NULL),t=vi_replace(list(1L,2L))),
                  list(a=vi_clear(),b=vi_clear()),list(a=list(vi_null(),3L)),
                  list(a=1,b=vi_null(),c=vi_replace(NULL)))
  WithOptionCache({
    for (option in c(options,rev(options))) {
      expect_identical(ns$.vi_publication_defaults(option,ns$.vi_cfg_env$publication_cache),
                       ns$.vi_basis_materialize(option))
    }
  })
})

test_that("sparse typed calls retain argument order, defaults and explicit clears", {
  ns <- asNamespace("PlotEngine")
  probe <- function(first=ns$.pe_missing, second=NULL, third=ns$.pe_missing) {
    original <- as.list(environment())
    original <- original[!vapply(original,identical,logical(1),ns$.pe_missing)]
    result <- ns$.pe_supplied_values(environment(),match.call(),"second")
    expect_identical(result,original)
    result
  }
  expect_setequal(names(probe(third=NULL,first=7)),c("first","second","third"))
  expect_identical(probe(),list(second=NULL))
  expect_error(GridParams(containLabel="no"))
  expect_error(SeriesParams(type="line",barWidth=10))
})

test_that("leaf-only mounts retain the wire option for both parent themes", {
  d <- data.table::data.table(x=1:4, y=c(3.5, 1, 9, 2))
  for (build in list(Lines, Points)) for (parent in c("journal", "nocturne")) {
    chart <- Update(build(d, x="x", y="y"), theme=Theme(name="publication", extends=parent))
    expect_identical(Mount(chart, options_only=TRUE)[[1L]], Mount(chart)$charts[[1L]]$value$option)
  }
})

test_that("publication validation retains every native refusal", {
  n <- asNamespace("PlotEngine")
  for (option in list(list(series=list(type="line",xAxisIndex="bad")),
                      list(tooltip=list(trigger="other")), list(unregistered=TRUE))) {
    full <- vi_config_diagnose(option)
    brief <- n$.vi_config_diagnose(option, TRUE, invalid_only=TRUE)
    expect_identical(brief[brief$status=="invalid",], full[full$status=="invalid",])
  }
})

test_that("retained mounts and mounted widgets expose identical records", {
  d <- data.table::data.table(day=1:6,units=c(2,1,3,4,2,7))
  for (build in list(Lines, Points)) {
    chart <- build(d,x="day",y="units",TitleParams=TitleParams(text="Full record"))
    chart$display <- list(width=700L,height=400L,fixed_size=c("width","height"))
    expect_identical(Mount(chart),Mount(vi_widget(chart)))
  }
})

test_that("fixed defaults can be edited by reference without changing later resolves", {
  n <- asNamespace("PlotEngine")
  expected <- vi_presentation_defaults()
  layers <- n$.vi_builtin_layers()
  data.table::setattr(layers$option$title,"test_attribute",TRUE)
  fresh <- n$.vi_builtin_layers()
  expect_identical(fresh$option,n$.vi_basis_materialize(expected$option))
  expect_identical(fresh$series,n$.vi_basis_materialize(expected$series))
})

test_that("combined wire traversal retains callback paths and data attributes", {
  n <- asNamespace("PlotEngine")
  x <- list(panel=list(list(handler=n$.vi_js("function(){return 1}"),values=as.Date("2025-03-01")),
                       list(NULL,TRUE)), legend=list(label="record"))
  admitted <- n$.vi_admit_javascript(x)
  expected <- list(data=n$.vi_publish_javascript(admitted),callbacks=n$.vi_message_callbacks(admitted))
  expect_identical(n$.vi_prepare_widget_wire(x),expected)
})

test_that("last default branch differentiates signed zero and survives returned edits", {
  n <- asNamespace("PlotEngine")
  WithOptionCache({
    compile <- function(value) n$.vi_publication_defaults(list(axis=list(offset=value)),n$.vi_cfg_env$publication_cache)
    plus <- compile(0)
    data.table::setattr(plus$axis,"edited",TRUE)
    negative <- compile(-0.0)
    expect_identical(1/negative$axis$offset,-Inf)
    expect_identical(1/compile(0)$axis$offset,Inf)
    expect_null(attr(compile(0)$axis,"edited"))
  })
})
