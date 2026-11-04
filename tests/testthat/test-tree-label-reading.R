# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
test_that('horizontal tree label reading preserves topology and native overrides', {
 d<-data.table::data.table(id=c('root','leaf'),parent=c(NA,'root'),label=c('Supplied regional network','Eastern observations'))
 for(theme in c('nocturne','studio','editorial','journal'))for(orient in c('LR','RL')) {
  c<-.pe_family_engines$Tree(d,label='label',theme=theme,orient=orient)
  s<-c$option$series[[1]]
  expect_equal(s$label$width,84);expect_identical(s$label$overflow,'break')
  expect_identical(s$label$align,'center')
  expect_identical(s$leaves$label$align,'center')
  expect_identical(s$data[[1]]$id,'root');expect_identical(s$data[[1]]$children[[1]]$id,'leaf')
 }
 c<-.pe_family_engines$Tree(d,label='label',native=list(series=list(list(label=list(width=180,overflow='truncate',align='center')))))
 expect_equal(c$option$series[[1]]$label$width,180)
 expect_identical(c$option$series[[1]]$label$overflow,'truncate')
 expect_identical(c$option$series[[1]]$label$align,'center')
})

test_that('dense Parallel caption fits a 320px host without dropping axes', {
 axes<-lapply(seq_len(10),function(i)list(name=paste('Dimension',i)))
 media<-PlotEngine:::.vi_parallel_dense_media(axes,TRUE)
 expect_equal(media[[1]]$option$title$subtextStyle$width,256)
 expect_length(media[[1]]$option$parallelAxis,10)
})
