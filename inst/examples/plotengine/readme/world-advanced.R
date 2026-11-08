library(PlotEngine)

library(data.table)

guide_frame <- data.table(
  t = c(1, 2, 3),
  id = c("a", "a", "a"),
  x = c(0, 1, 2),
  y = c(3, 5, 4),
  heading = c("Open", "Next", "Later"),
  note = c("Start", "Middle", "Close"),
  xmin = c(0, 0, 0),
  xmax = c(3, 3, 3),
  ymin = c(0, 0, 0),
  ymax = c(8, 8, 8),
  px = c(0, 1, 2),
  py = c(3, 5, 4),
  plabel = c("A", "A", "A")
)

print(guide_frame)

chart <- World(
  guide_frame,
  time = "t",
  keys = "id",
  GuideParams = GuideParams(
    heading = "heading",
    text = "note",
    xlim = c("xmin", "xmax"),
    ylim = c("ymin", "ymax"),
    point = c("px", "py", "plabel")
  ),
  views = list(
    Points(
      data = guide_frame,
      x = "x",
      y = "y",
      TitleParams = TitleParams(
        text = "Position"
      )
    )
  ),
  columns = 1
)
