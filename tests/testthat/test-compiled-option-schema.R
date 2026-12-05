test_that("the installed R schema image is identical to the pinned declarations", {
  path <- system.file("schema", "echarts-option-6.1.0.json", package = "PlotEngine")
  expect_identical(getFromNamespace(".pe_compiled_schema_md5", "PlotEngine"),
                   unname(tools::md5sum(path)))
  expect_identical(getFromNamespace(".vi_cfg_schema", "PlotEngine")(),
                   jsonlite::fromJSON(path, simplifyVector = FALSE))
})

test_that("the installed validation tables reproduce the authoritative CSVs", {
  rebuilt <- PlotEngine:::.vi_basis_build(PlotEngine:::.vi_basis_root())
  image <- getFromNamespace(".pe_compiled_basis", "PlotEngine")
  expect_identical(names(image), names(rebuilt))
  expect_identical(image$version, rebuilt$version)
  for (field in setdiff(names(rebuilt), "version")) {
    expect_identical(as.data.frame(image[[field]]), as.data.frame(rebuilt[[field]]))
    expect_identical(data.table::key(image[[field]]), data.table::key(rebuilt[[field]]))
  }
})
