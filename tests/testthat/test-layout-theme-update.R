test_that("theme and scalar Cartesian layout agree with sequential owner updates", {
  dat <- data.table::data.table(day=1:12, amount=(1:12)^2)
  for (draw in list(Lines, Points)) {
    for (theme in list(Theme(name="report-axis",extends="journal"),
                       Theme(name="report-axis-dark",extends="nocturne"))) {
      original <- draw(dat,x="day",y="amount")
      layout <- list(GridParams=GridParams(left=64,right=68,top=40,bottom=55,containLabel=TRUE),
                     YAxisParams=YAxisParams(nameGap=56))
      sequential <- do.call(Update,c(list(chart=Update(original,theme=theme)),layout))
      combined <- do.call(Update,c(list(chart=original,theme=theme),layout))
      expect_null(attr(combined,"vi_design_single_series",exact=TRUE))
      expect_identical(PlotOption(combined),PlotOption(sequential))
      path <- tempfile(fileext=".rds")
      Save(combined,path)
      expect_identical(PlotOption(Open(path)),PlotOption(sequential))
    }
  }
})
