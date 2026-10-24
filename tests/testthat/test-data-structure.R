test_that('ordinary snapshots preserve values and claims without scientific validation', {
  d<-data.table::data.table(x=c(2,1),y=c(Inf,NA_real_),lo=c(9,8),hi=c(1,0))
  m<-list(source=list(id='owner'),roles=list(y=vi_ref('y')),
    units=list(list(ref=vi_ref('y'),unit='kg'),list(ref=vi_ref('lo'),unit='other')),
    uncertainty=list(list(id='supplied',target=vi_ref('y'),lower=vi_ref('lo'),upper=vi_ref('hi'),kind='owner-defined',level=2)),
    shape='owner-defined-shape')
  p<-vi_data_snapshot(d,m)
  expect_identical(p$data,d);expect_identical(p$metadata,m)
  expect_invisible(vi_validate_data_structure(p))
  # Explicit legacy validation remains available, but is not on the new route.
  expect_error(vi_validate_data(p),class='vi_data_error')
  data.table::set(p$data,1L,'x',99);expect_identical(d$x,c(2,1))
  data.table::set(d,2L,'x',98);expect_identical(p$data$x[2],1)
})
test_that('structure guards preserve references and transport storage without copying', {
  d<-data.table::data.table(x=1:2,y=c(1+2^-52,-0))
  p<-vi_data_snapshot(d,list(roles=list(y=vi_ref('y'))))
  addr<-data.table::address(p$data);before<-serialize(p,NULL)
  vi_validate_data_structure(p)
  expect_identical(data.table::address(p$data),addr);expect_identical(serialize(p,NULL),before)
  p$metadata$roles$y<-vi_ref('absent')
  expect_error(vi_validate_data_structure(p),class='vi_data_error')
  expect_error(vi_data_snapshot(data.table::data.table(x=list(1,2))),class='vi_data_error')
  p<-vi_data_snapshot(d);q<-vi_data_snapshot(p)
  data.table::set(q$data,1L,'y',9);expect_identical(p$data$y,c(1+2^-52,-0))
  expect_error(vi_data_snapshot(p,metadata=list(source='replacement')),class='vi_data_error')
})
test_that('snapshot secondary tables, metadata, dates and factors are isolated', {
  d<-data.frame(day=as.Date(c('2026-01-01',NA)),f=ordered(c('b','a'),levels=c('b','a','unused')))
  t<-data.table::data.table(v=c(2,3));meta<-list(source=list(extra=t))
  p<-vi_data_snapshot(d,meta,list(points=t))
  expect_identical(p$data$day,d$day);expect_identical(p$data$f,d$f)
  data.table::set(p$tables$points,1L,'v',9);data.table::set(p$metadata$source$extra,1L,'v',8)
  expect_identical(t$v,c(2,3));expect_identical(meta$source$extra$v,c(2,3))
})
