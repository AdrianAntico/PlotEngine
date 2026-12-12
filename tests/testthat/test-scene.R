scene_numbers <- function(value, n) {
  as.numeric(value[seq_len(n)])
}

scene_series <- function(chart, id) {
  series <- chart$option$series
  hit <- which(vapply(series, function(item) identical(item$id, id), logical(1)))
  expect_length(hit, 1L)
  series[[hit]]
}

scene_pair <- function(y2 = 10) {
  list(
    list(id = "A", x = 10, y = 10, width = 10, height = 6, group = "lane", fill = "#112233", stroke = "#445566"),
    list(id = "B", x = 30, y = y2, width = 10, height = 6, group = "lane")
  )
}

test_that("a supplied scene clips edges, pads groups, and keeps ids", {
  nodes <- scene_pair()
  snapshot <- nodes
  scene <- vi_scene(
    nodes,
    edges = list(list(id = "ab", source = "A", target = "B")),
    groups = list(list(id = "lane", label = "Lane", pad = 4)),
    annotations = list(list(id = "note", text = "Check", x = 20, y = 24, color = "#123456")),
    title = "Pipeline"
  )
  expect_identical(nodes, snapshot)
  expect_s3_class(scene, "vi_chart")
  expect_identical(scene$version, "0.1.1")
  expect_identical(scene$contract, "plotengine.chart")
  expect_identical(scene$controls$update, "reset")
  expect_identical(scene$controls$version, "0.1.1")
  expect_true(scene$option$animation)
  expect_identical(scene$option$title$text, "Pipeline")
  expect_identical(scene$option$grid$top, 48)
  expect_identical(
    vapply(scene$option$series, function(item) item$id, character(1)),
    c("vi-scene-groups", "vi-scene-edges", "vi-scene-nodes", "vi-scene-notes")
  )

  edge <- scene_series(scene, "vi-scene-edges")
  expect_equal(edge$data[[1]]$value, c(15, 10, 25, 10, 1.5))
  expect_identical(edge$data[[1]]$source, "A")
  expect_identical(edge$data[[1]]$target, "B")
  expect_identical(edge$data[[1]]$id, "ab")
  expect_identical(edge$renderItem, "vi.scene.edge")
  expect_false(inherits(edge$renderItem, "JS_EVAL"))
  expect_true(edge$universalTransition)
  expect_null(edge$progressive)
  expect_null(edge$large)

  group <- scene_series(scene, "vi-scene-groups")
  expect_equal(scene_numbers(group$data[[1]]$value, 4L), c(20, 10, 38, 14))
  expect_identical(group$data[[1]]$value[[5]], "Lane")
  expect_identical(group$data[[1]]$id, "lane")
  expect_identical(group$data[[1]]$viLabel, "Lane")
  expect_false(isTRUE(group$silent))
  expect_identical(group$z, 1)

  node <- scene_series(scene, "vi-scene-nodes")
  expect_identical(node$data[[1]]$itemStyle$color, "#112233")
  expect_identical(node$data[[1]]$itemStyle$borderColor, "#445566")
  expect_identical(node$data[[2]]$itemStyle$color, "#1f4e79")
  expect_identical(node$data[[1]]$id, "A")
  expect_identical(node$data[[1]]$value[[5]], "A")
  expect_identical(node$dimensions[[5]]$name, "label")
  expect_identical(node$dimensions[[5]]$type, "ordinal")
  expect_identical(node$z, 3)
  expect_identical(node$cursor, "pointer")

  note <- scene_series(scene, "vi-scene-notes")
  expect_identical(note$data[[1]]$name, "Check")
  expect_equal(scene_numbers(note$data[[1]]$value, 2L), c(20, 24))
  expect_identical(note$data[[1]]$value[[3]], "Check")
  expect_identical(note$data[[1]]$itemStyle$color, "#123456")
  expect_identical(note$z, 4)

  names <- vapply(scene$controls$register_series, function(item) item$name, character(1))
  expect_identical(names, c("vi.scene.node", "vi.scene.edge", "vi.scene.group", "vi.scene.note"))
  renders <- vapply(scene$controls$register_series, function(item) {
    expect_s3_class(item$render, "JS_EVAL")
    as.character(item$render)
  }, character(1))
  expect_true(all(startsWith(renders, "function(params, api)")))
  blob <- paste(renders, collapse = "\n")
  expect_no_match(blob, "eval(", fixed = TRUE)
  expect_no_match(blob, "d3.", fixed = TRUE)
  expect_match(renders[[2]], "getWidth()", fixed = TRUE)
  expect_match(renders[[2]], "overflow:'none'", fixed = TRUE)
  expect_no_match(blob, "echarts-gl", fixed = TRUE)
})

test_that("vertical edges, data frames, and a second scene keep supplied identity", {
  vertical <- vi_scene(
    list(
      list(id = "A", x = 10, y = 10, width = 10, height = 6),
      list(id = "B", x = 10, y = 30, width = 10, height = 6)
    ),
    edges = list(list(id = "down", source = "A", target = "B", width = 2))
  )
  expect_equal(scene_series(vertical, "vi-scene-edges")$data[[1]]$value, c(10, 13, 10, 27, 2))

  diagonal <- vi_scene(
    list(
      list(id = "A", x = 0, y = 0, width = 10, height = 10),
      list(id = "B", x = 30, y = 40, width = 10, height = 10)
    ),
    edges = list(list(id = "diag", source = "A", target = "B"))
  )
  expect_equal(
    scene_series(diagonal, "vi-scene-edges")$data[[1]]$value,
    c(3.75, 5, 26.25, 35, 1.5)
  )
  expect_true(scene_series(diagonal, "vi-scene-edges")$universalTransition)
  expect_false("vi-scene-groups" %in% vapply(diagonal$option$series, function(item) item$id, character(1)))

  frame <- data.frame(
    id = factor(c("A", "B")),
    x = c(10, 30),
    y = c(10, 10),
    width = c(10, 10),
    height = c(6, 6),
    group = c("lane", "lane")
  )
  from_frame <- vi_scene(
    frame,
    edges = data.frame(id = "ab", source = c("A"), target = c("B")),
    groups = data.frame(id = "lane", label = "Lane", pad = 4)
  )
  expect_equal(scene_series(from_frame, "vi-scene-edges")$data[[1]]$value, c(15, 10, 25, 10, 1.5))
  expect_equal(scene_numbers(scene_series(from_frame, "vi-scene-groups")$data[[1]]$value, 4L), c(20, 10, 38, 14))

  numbered <- vi_scene(list(
    list(id = 7, x = 1, y = 2),
    list(id = 8, x = 4, y = 2)
  ))
  expect_identical(scene_series(numbered, "vi-scene-nodes")$data[[1]]$id, "7")

  quiet <- vi_scene(scene_pair(), transition = FALSE)
  expect_false(quiet$option$animation)
  expect_null(scene_series(quiet, "vi-scene-nodes")$universalTransition)
  expect_identical(quiet$controls$update, "reset")

  ranged <- vi_scene(scene_pair(), x_range = c(0, 100), y_range = c(-5, 50))
  expect_identical(ranged$option$xAxis$min, 0)
  expect_identical(ranged$option$xAxis$max, 100)
  expect_identical(ranged$option$yAxis$min, -5)
  expect_identical(ranged$option$yAxis$max, 50)
  expect_identical(ranged$option$grid$top, 24)

  later <- vi_scene(list(list(id = "A", x = 12, y = 10, width = 10, height = 6)))
  expect_identical(scene_series(later, "vi-scene-nodes")$data[[1]]$id, "A")
  expect_length(scene_series(later, "vi-scene-nodes")$data, 1L)

  implicit <- vi_scene(list(
    list(id = "A", x = 1, y = 1, group = "implicit"),
    list(id = "B", x = 4, y = 1, group = "implicit")
  ))
  expect_equal(scene_numbers(scene_series(implicit, "vi-scene-groups")$data[[1]]$value, 4L), c(2.5, 1, 12.95, 18))
  expect_identical(scene_series(implicit, "vi-scene-groups")$data[[1]]$viLabel, "implicit")

  boxed <- vi_scene(
    list(list(id = "A", x = 1, y = 1)),
    groups = list(list(id = "frame", x = 0, y = 0, width = 20, height = 10))
  )
  expect_equal(scene_numbers(scene_series(boxed, "vi-scene-groups")$data[[1]]$value, 4L), c(0, 0, 20, 10))
})

test_that("scene input refuses broken geometry and the contract names the scene", {
  one <- list(list(id = "A", x = 1, y = 1), list(id = "B", x = 3, y = 1))
  expect_error(vi_scene(list(
    list(id = "A", x = 1, y = 1),
    list(id = "A", x = 2, y = 1)
  )), "more than once")
  expect_error(
    vi_scene(one, edges = list(list(id = "e", source = "A", target = "missing"))),
    "node ids"
  )
  loop <- vi_scene(one, edges = list(list(id = "e", source = "A", target = "A")))
  expect_identical(scene_series(loop,"vi-scene-edges")$data[[1]]$value[[6]],3)
  expect_error(vi_scene(one, style = list(glow = "1")), "glow")
  expect_length(scene_series(vi_scene(list()),"vi-scene-nodes")$data,0)
  expect_error(vi_scene(one, transition = "yes"), "transition")
  inactive <- vi_scene(one, groups = list(list(id = "orphan")))
  expect_false(any(vapply(inactive$option$series,function(s)s$id=="vi-scene-groups",logical(1))))
  expect_error(
    vi_scene(one, groups = list(list(id = "box", x = 1, y = 1, width = 4))),
    "box needs"
  )
  broken <- data.frame(id = c("A", "B"), x = c(1, 2), y = c(1, 1))
  broken$extra <- list(1, 2)
  expect_error(vi_scene(broken), "atomic")

  root <- normalizePath(testthat::test_path("..", ".."), winslash = "/")
  # R CMD check runs installed tests without the repository-root files.
  # Always inspect the installed contract below; compare source copies when
  # executing in a source checkout, without weakening installed assertions.
  if (file.exists(file.path(root, "python", "src", "plotengine", "assets", "CONTRACT.md")) &&
      file.exists(file.path(root, "inst", "CONTRACT.md"))) {
    source_copy <- readLines(file.path(root, "python", "src", "plotengine", "assets", "CONTRACT.md"), warn = FALSE)
    installed_source <- readLines(file.path(root, "inst", "CONTRACT.md"), warn = FALSE)
    expect_identical(source_copy, installed_source)
  }
  contract <- paste(readLines(
    system.file("CONTRACT.md", package = "PlotEngine"),
    warn = FALSE
  ), collapse = "\n")
  expect_match(contract, "vi_scene(", fixed = TRUE)
  expect_match(contract, "vi.scene.node", fixed = TRUE)
  expect_match(contract, "plotengine.tabs", fixed = TRUE)
  expect_match(contract, "The package does not load D3", fixed = TRUE)
  expect_match(contract, "It does not load", fixed = TRUE)
  expect_match(contract, "selectedMode", fixed = TRUE)
  expect_match(contract, "layout = \"layered\"", fixed = TRUE)
})

test_that("layered placement, nested groups, and orthogonal routes keep identities", {
  chain <- vi_scene(
    list(list(id = "a"), list(id = "b"), list(id = "c")),
    edges = list(
      list(id = "ab", source = "a", target = "b"),
      list(id = "bc", source = "b", target = "c")
    ),
    layout = "layered",
    transition = FALSE
  )
  nodes <- scene_series(chain, "vi-scene-nodes")$data
  expect_equal(scene_numbers(nodes[[1]]$value, 2L), c(0, 0))
  expect_equal(scene_numbers(nodes[[2]]$value, 2L), c(32, 0))
  expect_equal(scene_numbers(nodes[[3]]$value, 2L), c(64, 0))
  edge <- scene_series(chain, "vi-scene-edges")$data[[1]]
  expect_equal(edge$value, c(8, 0, 24, 0, 1.5))
  expect_null(scene_series(chain, "vi-scene-edges")$dimensions)
  expect_identical(scene_series(chain, "vi-scene-nodes")$selectedMode, "multiple")
  expect_identical(scene_series(chain, "vi-scene-nodes")$emphasis$itemStyle$borderColor, "#b45309")
  expect_s3_class(chain$option$tooltip$formatter, "JS_EVAL")
  expect_identical(chain$option$animationDurationUpdate, 0)
  expect_false(chain$option$animation)

  moving <- vi_scene(
    list(list(id = "a", x = 100, y = 100), list(id = "b")),
    edges = list(list(id = "ab", source = "a", target = "b", route = "orthogonal")),
    layout = "layered"
  )
  expect_equal(scene_numbers(scene_series(moving, "vi-scene-nodes")$data[[1]]$value, 2L), c(0, 0))
  expect_identical(moving$option$animationDurationUpdate, 450)

  pair <- vi_scene(
    list(
      list(id = "m"),
      list(id = "p", group = "lane")
    ),
    layout = "layered"
  )
  placed <- scene_series(pair, "vi-scene-nodes")$data
  expect_equal(scene_numbers(placed[[1]]$value, 2L), c(0, -12.5))
  expect_equal(scene_numbers(placed[[2]]$value, 2L), c(0, 12.5))

  boxed <- vi_scene(list(list(id = "only", group = "box")), layout = "layered")
  expect_equal(scene_numbers(scene_series(boxed, "vi-scene-groups")$data[[1]]$value, 4L), c(0, 2, 24, 22))

  nested <- vi_scene(
    list(list(id = "A", x = 0, y = 0, width = 10, height = 10, group = "child")),
    groups = list(
      list(id = "child", label = "Child", parent = "outer", pad = 2),
      list(id = "outer", label = "Outer", pad = 2)
    )
  )
  groups <- scene_series(nested, "vi-scene-groups")$data
  expect_identical(groups[[1]]$id, "outer")
  expect_equal(scene_numbers(groups[[1]]$value, 4L), c(0, 0, 18, 18))
  expect_identical(groups[[2]]$id, "child")
  expect_equal(scene_numbers(groups[[2]]$value, 4L), c(0, 0, 14, 14))

  orthogonal <- vi_scene(
    list(
      list(id = "A", x = 0, y = 0, width = 10, height = 10),
      list(id = "B", x = 30, y = 40, width = 10, height = 10)
    ),
    edges = list(list(id = "diag", source = "A", target = "B", route = "orthogonal", label = "feeds"))
  )
  diag <- scene_series(orthogonal, "vi-scene-edges")$data[[1]]
  expect_equal(scene_numbers(diag$value, 6L), c(0, 5, 30, 35, 1.5, 2))
  expect_identical(diag$value[[7]], "feeds")
  expect_identical(diag$viLabel, "feeds")
  expect_identical(diag$id, "diag")
  expect_true(scene_series(orthogonal, "vi-scene-edges")$itemPayload$arrow)

  quiet_arrow <- vi_scene(
    scene_pair(),
    edges = list(list(id = "ab", source = "A", target = "B")),
    style = list(arrow = FALSE)
  )
  expect_false(scene_series(quiet_arrow, "vi-scene-edges")$itemPayload$arrow)
  expect_equal(scene_series(quiet_arrow, "vi-scene-edges")$data[[1]]$value, c(15, 10, 25, 10, 1.5))

  renders <- vapply(orthogonal$controls$register_series, function(item) as.character(item$render), character(1))
  blob <- paste(renders, collapse = "\n")
  expect_match(blob, "polygon", fixed = TRUE)
  expect_match(blob, "transition", fixed = TRUE)
  expect_no_match(blob, "eval(", fixed = TRUE)

  root <- normalizePath(testthat::test_path("..", ".."), winslash = "/")
  widget <- paste(readLines(
    system.file("htmlwidgets", "plotengine.js", package = "PlotEngine"),
    warn = FALSE
  ), collapse = "\n")
  expect_match(widget, "vi-share-selection", fixed = TRUE)

  one <- list(list(id = "A", x = 1, y = 1), list(id = "B", x = 3, y = 1))
  expect_error(vi_scene(list(list(id = "A"), list(id = "B")), layout = "supplied"), "required")
  expect_error(vi_scene(one, layout = "radial"), "layout")
  expect_error(
    vi_scene(one, edges = list(list(id = "e", source = "A", target = "B", route = "curve"))),
    "orthogonal"
  )
  expect_error(
    vi_scene(one, groups = list(list(id = "child", parent = "missing"))),
    "not a group"
  )
  expect_error(
    vi_scene(
      list(list(id = "A", x = 0, y = 0, group = "child")),
      groups = list(
        list(id = "child", parent = "outer"),
        list(id = "outer", parent = "child")
      )
    ),
    "cycle"
  )
  expect_error(vi_scene(one, style = list(arrow = "yes")), "arrow")

  shared <- vi_scene(
    list(list(id = "A", x = 0, y = 0, width = 8, height = 8), list(id = "B", x = 40, y = 0, width = 8, height = 8)),
    edges = list(
      list(id = "one", source = "A", target = "B", label = "needs"),
      list(id = "two", source = "A", target = "B", label = "needs")
    )
  )
  lanes <- vapply(scene_series(shared, "vi-scene-edges")$data, function(item) {
    if (is.null(item$viLabelLane)) 0 else item$viLabelLane
  }, numeric(1))
  testthat::expect_equal(sort(lanes), c(-0.5, 0.5))
  testthat::expect_null(scene_series(quiet_arrow, "vi-scene-edges")$data[[1]]$viLabelLane)
  fan <- vi_scene(
    list(
      list(id = "A", x = 0, y = 0, width = 8, height = 8),
      list(id = "B", x = 0, y = 30, width = 8, height = 8),
      list(id = "C", x = 0, y = 60, width = 8, height = 8),
      list(id = "D", x = 40, y = 30, width = 8, height = 8)
    ),
    edges = list(
      list(id = "one", source = "A", target = "D", label = "needs"),
      list(id = "two", source = "B", target = "D", label = "needs"),
      list(id = "three", source = "C", target = "D", label = "needs")
    )
  )
  fan_lanes <- vapply(scene_series(fan, "vi-scene-edges")$data, function(item) item$viLabelLane, numeric(1))
  testthat::expect_equal(fan_lanes, c(-1, 0, 1))
})
