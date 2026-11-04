# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
test_that('calendar readings preserve coordinates and caller formatting', {
  d<-data.table::data.table(day=as.Date(c('2025-12-31','2026-01-01')),value=c(3,7))
  chart<-.pe_family_engines$Lines(d,'day','value');o<-vi_plot_option(chart)
  expect_identical(o$xAxis$type,'time')
  expect_match(as.character(o$xAxis$axisLabel$formatter),'getUTCFullYear',fixed=TRUE)
  expect_equal(chart$prepared$data,d)
  own<-.pe_family_engines$Lines(d,'day','value',native=list(xAxis=list(axisLabel=list(formatter='{yyyy}'))))
  expect_identical(vi_plot_option(own)$xAxis$axisLabel$formatter,'{yyyy}')
  path<-tempfile(fileext='.rds');on.exit(unlink(path))
  vi_save(chart,path);expect_identical(vi_plot_option(vi_open(path)),o)
})

test_that('network edge labels point inward without moving supplied nodes', {
 nodes<-data.table::data.table(id=c('a','b'),label=c('Intake','Decision'),x=c(0,2),y=c(1,3))
 links<-data.table::data.table(source='a',target='b')
 chart<-.pe_family_engines$Network(nodes,links,x='x',y='y');s<-vi_plot_option(chart)$series[[1]]
 expect_equal(vapply(s$data,`[[`,0,'x'),c(0,2))
 expect_equal(vapply(s$data,`[[`,0,'y'),c(1,3))
 expect_match(as.character(s$labelLayout),'viInwardLabel',fixed=TRUE)
 own<-.pe_family_engines$Network(nodes,links,x='x',y='y',native=list(series=list(label=list(position='top'))))
 expect_null(vi_plot_option(own)$series[[1]]$data[[2]]$label)
})
