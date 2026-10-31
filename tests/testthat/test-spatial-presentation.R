# First-call 3D presentation. Coordinates, order, and magnitudes stay supplied.
themes <- c("studio", "nocturne", "editorial", "aurora", "copper", "ink")

scale_of <- function(option) {
  vm <- option$visualMap
  if(is.null(vm)) return(NULL)
  if(is.null(names(vm))) vm[[1L]] else vm
}

test_that("point, path, and vector defaults follow the theme without moving coordinates", {
  neg <- 1 / -Inf
  pts <- data.table::data.table(id = c("a", "b"), x = c(neg, 2), y = c(0, 1), z = c(3, 4))
  minimal <- vi_points_3d(pts, "x", "y", "z")
  expect_equal(minimal$option$series[[1]]$symbolSize, 16)
  expect_identical(minimal$option$series[[1]]$itemStyle$color, "#2458A6")
  held <- minimal$option$series[[1]]$data[1, 1]
  expect_true(held == 0 && is.infinite(1 / held) && 1 / held < 0)
  expect_equal(vi_points_3d(pts, "x", "y", "z", point_size = 10)$option$series[[1]]$symbolSize, 10)
  expect_false(minimal$option$animation)
  expect_false(minimal$option$toolbox$show)
  expect_identical(minimal$metadata$geometry$display$projection, "perspective")
  expect_equal(minimal$option$grid3D$viewControl$alpha, 24)
  expect_equal(minimal$option$grid3D$viewControl$distance, 180)
  expect_identical(minimal$metadata$geometry$display$rule, "display box and camera only; supplied coordinates are not rescaled, interpolated, or normalized")
  studio <- vi_points_3d(pts, "x", "y", "z", design = "studio")
  expect_identical(studio$option$series[[1]]$data, minimal$option$series[[1]]$data)
  night <- vi_points_3d(pts, "x", "y", "z", design = "nocturne")
  expect_identical(night$option$series[[1]]$data, minimal$option$series[[1]]$data)
  expect_false(identical(night$option$grid3D$environment, minimal$option$grid3D$environment))
  for(theme in themes) {
    themed <- vi_points_3d(pts, "x", "y", "z", design = theme)
    expect_identical(themed$option$series[[1]]$data, minimal$option$series[[1]]$data)
    expect_false(is.null(themed$option$grid3D$environment))
  }

  path <- data.table::data.table(path = c("a", "a", "a"), x = c(0, 1, 2), y = c(0, 0, 0), z = c(0, 1, 0))
  drawn <- vi_path_3d(path, "x", "y", "z", "path")
  expect_identical(drawn$option$series[[1]]$data[1, ], c(0, 0, 0))
  expect_identical(drawn$option$series[[1]]$data[3, ], c(2, 0, 0))
  expect_identical(drawn$option$series[[2]]$id, "supplied-path-starts")
  expect_identical(drawn$option$series[[2]]$data[[1]]$value, list(0, 0, 0))
  expect_identical(drawn$option$series[[3]]$id, "supplied-path-ends")
  expect_identical(drawn$option$series[[3]]$data[[1]]$value, list(2, 0, 0))
  expect_equal(drawn$option$series[[1]]$lineStyle$width, 3.4)
  authored <- vi_path_3d(path, "x", "y", "z", "path", colors = "#aa0000", width = 4, design = "ink")
  expect_identical(authored$option$series[[1]]$lineStyle$color, "#aa0000")
  expect_equal(authored$option$series[[1]]$lineStyle$width, 4)
  expect_identical(authored$option$series[[1]]$data, drawn$option$series[[1]]$data)
  for(theme in themes) {
    themed <- vi_path_3d(path, "x", "y", "z", "path", design = theme)
    expect_identical(themed$option$series[[1]]$data, drawn$option$series[[1]]$data)
    expect_identical(themed$option$series[[2]]$data[[1]]$value, list(0, 0, 0))
    expect_identical(themed$option$series[[3]]$data[[1]]$value, list(2, 0, 0))
  }

  vectors <- data.table::data.table(x = 0, y = 0, z = 0, xe = 10, ye = 0, ze = 0)
  shaft <- vi_vectors_3d(vectors, "x", "y", "z", "xe", "ye", "ze")
  expect_identical(shaft$option$series[[1]]$data[1, ], c(0, 0, 0))
  expect_identical(shaft$option$series[[1]]$data[2, ], c(10, 0, 0))
  expect_identical(shaft$option$series[[2]]$id, "supplied-vector-ends")
  expect_identical(shaft$option$series[[2]]$data[1, ], c(10, 0, 0))
  expect_identical(shaft$option$series[[3]]$id, "supplied-vector-origins")
  expect_identical(shaft$option$series[[3]]$data[1, ], c(0, 0, 0))
  expect_identical(shaft$metadata$geometry$magnitude, "supplied endpoint difference; not normalized")
  expect_equal(shaft$option$series[[1]]$lineStyle$width, 2.4)
  held_color <- vi_vectors_3d(vectors, "x", "y", "z", "xe", "ye", "ze", color = "#aa0000", width = 5, design = "aurora")
  expect_identical(held_color$option$series[[1]]$lineStyle$color, "#aa0000")
  expect_identical(held_color$option$series[[2]]$itemStyle$color, "#aa0000")
  expect_identical(held_color$option$series[[3]]$itemStyle$color, "#aa0000")
  expect_equal(held_color$option$series[[1]]$lineStyle$width, 5)
  expect_identical(held_color$option$series[[1]]$data, shaft$option$series[[1]]$data)
  for(theme in themes) {
    themed <- vi_vectors_3d(vectors, "x", "y", "z", "xe", "ye", "ze", design = theme)
    expect_identical(themed$option$series[[1]]$data, shaft$option$series[[1]]$data)
    expect_identical(themed$option$series[[2]]$data, shaft$option$series[[2]]$data)
    expect_identical(themed$option$series[[3]]$data, shaft$option$series[[3]]$data)
  }
})

test_that("a surface theme and an explicit camera leave the supplied grid alone", {
  d <- data.table::data.table(x = c(0, 1, 0, 1), y = c(0, 0, 1, 1), z = c(0, 0.25, 0.5, 1))
  plain <- Surface3D(d, "x", "y", "z")
  expect_equal(plain$option$grid3D$viewControl$distance, 180)
  expect_equal(plain$option$grid3D$viewControl$alpha, 24)
  expect_false(plain$option$animation)
  expect_false(plain$option$toolbox$show)
  expect_identical(plain$option$series[[1]]$shading, "lambert")
  base_scale <- scale_of(plain$option)
  expect_equal(base_scale$min, 0)
  expect_equal(base_scale$max, 1)
  expect_false(is.null(plain$option$grid3D$environment))
  for(theme in themes) {
    themed <- Surface3D(d, "x", "y", "z", design = theme)
    expect_identical(themed$option$series[[1]]$data, plain$option$series[[1]]$data)
    expect_equal(themed$option$grid3D$viewControl$distance, 180)
    expect_equal(themed$option$grid3D$viewControl$alpha, 24)
    themed_scale <- scale_of(themed$option)
    expect_equal(themed_scale$min, base_scale$min)
    expect_equal(themed_scale$max, base_scale$max)
  }
  night <- Surface3D(d, "x", "y", "z", design = "nocturne")
  expect_false(identical(night$option$grid3D$environment, plain$option$grid3D$environment))
  custom <- Surface3D(d, "x", "y", "z", camera_distance = 280, native = list(grid3D = list(viewControl = list(alpha = 12, beta = 18, distance = 300))))
  expect_equal(custom$option$grid3D$viewControl$alpha, 12)
  expect_equal(custom$option$grid3D$viewControl$beta, 18)
  expect_equal(custom$option$grid3D$viewControl$distance, 300)
  expect_identical(custom$option$series[[1]]$data, plain$option$series[[1]]$data)

  quiet <- data.table::data.table(x = c(0, 1, 0, 1), y = c(0, 0, 1, 1), z = c(1, 1, 1, 1 + 1e-4))
  flat <- vi_surface_3d(quiet, "x", "y", "z")
  expect_equal(flat$option$grid3D$boxHeight, 48)
  expect_equal(sort(flat$option$series[[1]]$data[, 3]), sort(quiet$z))
  expect_identical(flat$option$backgroundColor, NULL)
  expect_equal(flat$option$grid3D$viewControl$distance, 180)
})
