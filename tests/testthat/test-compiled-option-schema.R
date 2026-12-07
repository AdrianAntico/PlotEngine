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

test_that("constructor lookup, validation rules and curated designs match their full sources", {
  schema <- .vi_cfg_schema()
  groups <- list(nodes = schema$nodes, parameters = schema$public_api$constructors,
                 operations = schema$public_api$interface$operations,
                 constructors = schema$public_api$interface$constructors)
  for (group in names(groups)) {
    keys <- names(groups[[group]])
    for (key in unique(keys[c(1L, ceiling(length(keys)/2), length(keys))])) {
      expect_identical(.vi_cfg_record(group, key), groups[[group]][[key]])
    }
    expect_null(.vi_cfg_record(group, "absent-declaration"))
  }
  expect_equal(.pe_validation_basis, .vi_validation_basis(.vi_basis_load()))
  registry <- vi_designs()
  expect_identical(registry, jsonlite::fromJSON(paste(.pe_curated_content, collapse = "\n"), simplifyVector = FALSE))
  expect_silent(.vi_validate_registry(registry))
})

test_that("the Theme property index preserves every series shape in the native schema", {
  schema <- .vi_cfg_schema()
  shapes <- lapply(.pe_series_shapes, function(x) unserialize(memDecompress(x, "gzip")))
  for (type in names(schema$series_types)) {
    properties <- schema$nodes[[schema$series_types[[type]]]]$keys
    indices <- .pe_series_properties[[type]]
    expect_identical(names(indices), names(properties))
    matches <- vapply(names(properties), function(key) {
      expected <- properties[[key]]$accepted_shapes
      index <- indices[[key]]
      if (!length(expected)) return(identical(index, 0L))
      index > 0L && identical(shapes[[index]], expected)
    }, logical(1))
    expect_true(all(matches), info=type)
  }
})
