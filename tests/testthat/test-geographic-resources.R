test_that("bundled Natural Earth geography keeps supplied coordinates", {
  path <- system.file(
    "examples/plotengine/domains/ne_110m_admin_0_countries.geojson",
    package = "PlotEngine"
  )
  expect_true(nzchar(path))
  world <- jsonlite::fromJSON(path, simplifyVector = FALSE)
  resource <- MapDefinition("Natural Earth 110m countries", world)
  expect_identical(resource, MapDefinition("Natural Earth 110m countries", world))
  names <- vapply(resource$geoJSON$features, function(f) f$properties$name, "")
  expect_length(unique(names), 177)
  expect_true("United States of America" %in% names)
  expect_true("Antarctica" %in% names)
  cities <- data.table::fread(file.path(dirname(path), "cities.csv"))
  chart <- GeoPoints(cities, "longitude", "latitude", map = resource, name = "city")
  london <- chart$option$series[[1]]$data[[1]]
  expect_identical(london$name, "London")
  expect_equal(unlist(london$value, use.names = FALSE), c(cities$longitude[[1]], cities$latitude[[1]]))
  expect_equal(chart$option$geo$top, 75)
  expect_true(isTRUE(chart$option$geo$roam))
  expect_identical(chart$option$geo$map, resource$id)
  index <- data.table::fread(file.path(dirname(path), "country-display-index.csv"), encoding = "UTF-8")
  regions <- Choropleth(index, "region", "value", map = resource)
  fiji <- Filter(function(item) identical(item$name, "Fiji"), regions$option$series[[1]]$data)[[1]]
  expect_equal(fiji$value, index[region == "Fiji", value])
  expect_false(isTRUE(regions$option$series[[1]]$label$show))
  expect_identical(
    regions$option$series[[1]]$label$backgroundColor,
    regions$option$backgroundColor
  )
})
