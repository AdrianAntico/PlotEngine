# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
test_that('automatic Line markers respect supplied density across curated themes', {
 for(theme in c('studio','nocturne','editorial','aurora','copper','ink'))for(n in c(8L,48L,49L,120L)) {
  d<-data.table::data.table(x=seq_len(n),y=c(-0,1.0000000000000002,seq_len(n-2)))
  if(n>47)d$y[[48]]<-NA_real_
  p<-.pe_family_engines$Lines(data=d,x='x',y='y',theme=theme);o<-vi_plot_option(p)
  expect_false(o$series[[1]]$showSymbol)
  expect_identical(lapply(p$prepared$data,serialize,NULL),lapply(d,serialize,NULL))
 }
})
test_that('mixed overlay labels are quiet while explicit labels and pure bars remain', {
 d<-data.table::data.table(x=c('A','B'),a=c(92,78),goal=c(95,84))
 p<-.pe_family_engines$Bars(data=d,x='x',y='a',layers=list(vi_layer('goal',type='scatter')))
 expect_false(vi_plot_option(p)$series[[1]]$label$show)
 expect_true(vi_plot_option(.pe_family_engines$Bars(data=d,x='x',y='a'))$series[[1]]$label$show)
 q<-.pe_family_engines$Bars(data=d,x='x',y='a',layers=list(vi_layer('goal',type='scatter')),labels=TRUE)
 expect_true(vi_plot_option(q)$series[[1]]$label$show)
})
test_that('endpoint names appear for a short comparison and yield to explicit choices', {
 d<-data.table::data.table(x=1:3,a=c(1,2,3),b=c(-0,4,5))
 p<-.pe_family_engines$Lines(data=d,x='x',y=c('a','b'),theme='nocturne');o<-vi_plot_option(p)
 expect_true(all(vapply(o$series,function(s)isTRUE(s$endLabel$show)&&identical(s$endLabel$formatter,'{a}'),logical(1))))
 expect_true(all(vapply(o$series,function(s)identical(s$labelLayout$moveOverlap,'shiftY')&&identical(s$labelLayout$hideOverlap,FALSE),logical(1))))
 expect_identical(length(Filter(function(m)identical(m$query$maxWidth,420),o$media)),1L)
 q<-.pe_family_engines$Lines(data=d,x='x',y='a',theme='nocturne')
 expect_null(vi_plot_option(q)$series[[1]]$endLabel)
 r<-.pe_family_engines$Lines(data=d,x='x',y=c('a','b'),labels=FALSE,theme='nocturne')
 expect_false(isTRUE(vi_plot_option(r)$series[[1]]$endLabel$show))
 n<-.pe_family_engines$Lines(data=d,x='x',y=c('a','b'),native=list(series=list(list(endLabel=list(show=FALSE)),list(endLabel=list(show=TRUE)))),theme='nocturne')
 o<-vi_plot_option(n)
 expect_false(isTRUE(o$series[[1]]$endLabel$show))
 expect_true(isTRUE(o$series[[2]]$endLabel$show))
 expect_identical(lapply(n$prepared$data,serialize,NULL),lapply(d,serialize,NULL))
})
test_that('explicit markers, selected identities and saved continuation remain authoritative', {
 d<-data.table::data.table(x=1:120,y=1:120,z=120:1)
 for(flag in c(TRUE,FALSE)) {
  p<-.pe_family_engines$Lines(data=d,x='x',y='y',show_symbol=flag,theme='nocturne')
  expect_identical(vi_plot_option(p)$series[[1]]$showSymbol,flag)
  q<-.pe_family_engines$Lines(data=d,x='x',y='y',native=list(series=list(list(showSymbol=flag))))
  expect_identical(vi_plot_option(q)$series[[1]]$showSymbol,flag)
  r<-.pe_family_engines$Lines(data=d,x='x',y='y',layers=list(vi_layer('z',show_symbol=flag)))
  expect_identical(vi_plot_option(r)$series[[2]]$showSymbol,flag)
 }
 p<-vi_selection(.pe_family_engines$Lines(data=d,x='x',y='y',theme='nocturne'),keys='x')
 expect_true(vi_plot_option(p)$series[[1]]$showSymbol)
 expect_false(vi_plot_option(vi_selection(.pe_family_engines$Lines(data=d,x='x',y='y',show_symbol=FALSE),keys='x'))$series[[1]]$showSymbol)
 path<-tempfile(fileext='.rds');vi_save(p,path);q<-vi_open(path)
 expect_equal(vi_plot_option(q),vi_plot_option(p))
})
