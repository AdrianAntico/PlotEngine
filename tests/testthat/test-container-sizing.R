test_that("omitted heatmap height stays unset and an explicit capture round-trips", {
    d <- data.table::data.table(x = c("a", "b"), y = c("u", "v"), value = c(1, 4))
    heat <- Heatmap(d, x = "x", y = "y", value = "value")
    expect_null(heat$display$height)
    expect_identical(heat$display$width, "100%")
    line <- Lines(data.frame(x = 1:3, y = c(1, 2, 4)), x = "x", y = "y")
    sized <- CaptureSize(line, list(version = 1, hosts = list(list(id = "host-0", width = 640, height = 280)), boards = list()))
    expect_equal(sized$display$width, 640)
    expect_equal(sized$display$height, 280)
    expect_equal(line$display$height, 460)
    path <- tempfile(fileext = ".rds")
    Save(sized, path)
    opened <- Open(path)
    expect_equal(opened$display$width, 640)
    expect_equal(opened$display$height, 280)
    expect_equal(opened$prepared$data$y, c(1, 2, 4))
})

test_that("display capture stores column weights without a named diagram", {
    d <- data.frame(x = 1:2, y = c(1, 2))
    board <- Display(list(Lines(d, x = "x", y = "y"), Bars(d, x = "x", y = "y")), columns = 2, titles = c("One", "Two"))
    expect_false(is.null(board$partition_labels))
    sized <- CaptureSize(board, list(version = 1, hosts = list(), boards = list(list(
        id = "board-0", widths = c(1.25, 0.75),
        panels = list(list(id = "view_1", width = 420, height = 300), list(id = "view_2", width = 260, height = 360))
    ))))
    expect_equal(sized$layout_options$widths, c(1.25, 0.75))
    expect_equal(sized$panels[[1]]$height, "300px")
    expect_equal(sized$panels[[2]]$chart$display$height, 360)
    inner <- Display(list(Lines(d, x = "x", y = "y"), Bars(d, x = "x", y = "y")), columns = 2, titles = c("Inner A", "Inner B"))
    nested <- Display(list(inner, Lines(d, x = "x", y = "y")), columns = 1, titles = c("Board", "Line"))
    again <- CaptureSize(nested, list(version = 1, hosts = list(), boards = list(
        list(id = "outer", widths = 1, panels = list(
            list(id = "view_1", width = 500, height = 400),
            list(id = "view_2", width = 500, height = 220)
        )),
        list(id = "inner", widths = c(1.5, 0.5), panels = list(
            list(id = "view_1", width = 320, height = 240),
            list(id = "view_2", width = 180, height = 200)
        ))
    )))
    expect_equal(again$panels[[1]]$chart$layout_options$widths, c(1.5, 0.5))
    expect_equal(again$panels[[2]]$height, "220px")
})
