test_that("declared intents resolve deterministically without invented matches", {
  a <- vi_discover("compare supplied effect intervals")
  expect_identical(a[[1]]$id,"analytical.effect_intervals")
  expect_identical(a,vi_discover("compare supplied effect intervals"))
  expect_length(vi_discover("zxqvunknown"),0L)
  expect_error(vi_discover("x",limit=0),"positive integer")
  expect_error(vi_discover("x",include_unavailable=NA),"TRUE or FALSE")
  expect_true(all(vapply(vi_discover("forecast",include_unavailable=FALSE),
    function(x)startsWith(x$status,"IMPLEMENTED"),logical(1))))
})
test_that("catalog templates use the shared compiler and real public arguments", {
  catalog <- vi_capability_catalog()
  for(r in catalog$capabilities) for(con in r$discovery$constructors) {
    expect_true(exists(con$name,asNamespace("PlotEngine"),inherits=FALSE))
    expect_true(vi_spec_validate(con$minimal_spec))
    compiler<-if(con$name%in%names(.pe_family_engines)).pe_family_engines[[con$name]] else get(con$name,asNamespace('PlotEngine'))
    expect_true(all(names(con$minimal_spec$mapping)%in%names(formals(compiler))))
  }
  expect_identical(vi_discover("joint posterior")[[1]]$id,"analytical.joint_geometry")
})
test_that("every discovered workflow reference is installed and all sixteen scientific workflows are covered", {
  workflows <- unlist(lapply(vi_capability_catalog()$capabilities,function(r)r$discovery$workflows),recursive=FALSE)
  ids <- unique(vapply(workflows,`[[`,"","id"))
  expected <- c("surface-views","uncertainty-fan","event-time-views","rectangle-regions",
   "supplied-forest","phase-explorer","operating-points","response-surface","supplied-density",
   "supplied-diagnostics","analytical-lineage","supplied-compositions","joint-posterior",
   "transport-3d","staged-flows","hierarchy-intervals")
  expect_true(all(expected%in%ids))
  for(w in workflows) {
    paths <- c(w$entry, w$app, w$receipt, unlist(w$renders, use.names = FALSE))
    paths <- paths[nzchar(paths)]
    for(path in paths) expect_true(nzchar(system.file(path, package = "PlotEngine")), info = path)
  }
})

test_that("discovery is a fresh catalog read and templates render supplied values", {
 a<-vi_discover("compare supplied effect intervals")
 original<-a[[1]]$constructors[[1]]$minimal_spec
 a[[1]]$constructors[[1]]$minimal_spec$mapping$estimate<-"changed"
 expect_identical(vi_discover("compare supplied effect intervals")[[1]]$constructors[[1]]$minimal_spec,original)
 d<-data.table::data.table(term=c("A","B"),effect=c(.8,1.3),lower=c(.6,1.1),upper=c(1,1.6))
 before<-data.table::copy(d)
 chart<-vi_spec_render(original,list(supplied=d),render=FALSE)
 expect_s3_class(chart,"vi_chart");expect_identical(d,before)
 expect_error(vi_spec_render(original,list(supplied=d[,!"effect"]),render=FALSE),"unknown columns")
 expect_error(vi_spec_render(original,list(),render=FALSE),"missing dataset|named external")
 expect_true(vi_spec_validate(within(original,{family<-"analytical.effect_intervals"})))
})
