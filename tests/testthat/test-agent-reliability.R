test_that("external template references filter without column inference", {
  full <- vi_discover("ranking package returns", compact=TRUE, executable=TRUE, limit=20)
  one <- Filter(function(x)x$id=="experience.ranking",full)[[1]]
  refs <- VisualizationIntelligence:::.vi_discovery_references(one$constructors[[1]]$minimal_spec)
  matching <- vi_discover("ranking package returns",compact=TRUE,executable=TRUE,data_refs=refs,limit=20)
  expect_true("experience.ranking"%in%vapply(matching,`[[`,"","id"))
  missing <- vi_discover("ranking package returns",compact=TRUE,executable=TRUE,data_refs="not_a_dataset",limit=20)
  expect_false("experience.ranking"%in%vapply(missing,`[[`,"","id"))
  expect_error(vi_discover(data_refs="x"),"explicit intent")
  expect_error(vi_discover("scatter",data_refs=NA_character_),"data_refs")
  expect_length(vi_discover("scatter",data_refs=character(),executable=TRUE),0L)
})

test_that("compact bindings distinguish numeric coordinates from supplied categories", {
  hit<-vi_discover("returned network diffusion summaries",compact=TRUE,executable=TRUE,limit=30)
  net<-Filter(function(x)x$id=="experience.network",hit)[[1]]
  bindings<-net$constructors[[1]]$bindings
  counts<-Filter(function(x)identical(x$data_ref,"counts"),bindings)[[1]]
  expect_identical(counts$columns$y,"nodes")
  expect_identical(counts$column_kinds$y,"plain numeric supplied column")
  expect_match(net$field_contract$mapping,"categorical states",fixed=TRUE)
  expect_match(net$field_contract$frames,"column references",fixed=TRUE)
  expect_match(net$field_contract$design,"Registered NAME",fixed=TRUE)
})

test_that("reference inspection covers shared nested objects but leaves native data untouched", {
  s<-list(contract="visualizationintelligence.spec",family="board",children=list(
    list(contract="visualizationintelligence.spec",family="vi_contour_geometry",data="contours",
      mapping=list(x="x",y="y"),args=list(points=list(data_ref="draws")),
      frames=list(data_ref="states",time="t",keys="id"),
      native=list(custom=list(data_ref="literal_native_value")))))
  expect_setequal(VisualizationIntelligence:::.vi_discovery_references(s),c("contours","draws","states"))
  b<-VisualizationIntelligence:::.vi_discovery_bindings(s,list())
  expect_true(any(vapply(b,function(x)identical(x$data_ref,"draws"),logical(1))))
  expect_false(any(vapply(b,function(x)identical(x$data_ref,"literal_native_value"),logical(1))))
})

test_that("inspection keeps authored specs and native values caller-owned", {
  spec<-vi_spec("vi_scatter",data="supplied",mapping=list(x="a",y="b"))
  original<-spec
  VisualizationIntelligence:::.vi_discovery_bindings(spec,list())
  expect_identical(spec,original)
})
