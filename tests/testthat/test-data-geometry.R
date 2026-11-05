box_fixture <- function() data.table::data.table(group=c('a|b','a','missing'),
  site=c('c','b|c',NA_character_),lower_whisker=c(1,10,NA_real_),
  q1=c(2,11,NA_real_),median=c(3,12,NA_real_),q3=c(4,13,NA_real_),upper_whisker=c(5,14,NA_real_))
geometry_error <- function(expr,code) {
  e<-tryCatch(base::force(expr),vi_data_error=identity)
  expect_s3_class(e,'vi_data_error');expect_identical(e$code,code)
}
test_that('box geometry maps supplied outliers by typed tuples and preserves order', {
  d<-box_fixture()
  points<-data.table::data.table(cohort=c('a','a|b','a','missing'),
    location=c('b|c','c','b|c',NA_character_),amount=c(20,-2,21,NA_real_))
  before<-serialize(d,NULL);point_before<-serialize(points,NULL)
  metadata<-list(source=list(id='supplied-result',method='owner-defined'),
    units=list(list(ref=vi_ref('median'),unit='kg')),notes='Unmodified upstream result')
  p<-vi_prepare_box_geometry(d,c('group','site'),outliers=points,
    outlier_keys=c('cohort','location'),outlier_value='amount',metadata=metadata)
  expect_identical(p$metadata$geometry$outliers$category_index,c(1L,0L,1L,2L))
  expect_identical(p$data,d);expect_identical(p$tables$outliers,points)
  expect_identical(p$metadata[names(metadata)],metadata)
  expect_identical(names(p$metadata$geometry$summary),c('lower','q1','median','q3','upper'))
  expect_identical(p$metadata$geometry$outliers$value,vi_ref('amount','outliers'))
  expect_identical(serialize(d,NULL),before);expect_identical(serialize(points,NULL),point_before)
  data.table::set(p$data,1L,'median',99);data.table::set(p$tables$outliers,1L,'amount',99)
  expect_identical(d$median,c(3,12,NA_real_));expect_identical(points$amount,c(20,-2,21,NA_real_))
  data.table::set(d,2L,'median',100);data.table::set(points,2L,'amount',100)
  expect_identical(p$data$median[2],12);expect_identical(p$tables$outliers$amount[2],-2)
})
test_that('supplied scientific values and claims are not revalidated', {
  d<-box_fixture();d$q1[1]<-100;d$median[1]<-1+2^-52;d$upper_whisker[2]<- -0
  meta<-list(source=list(id='owner'),uncertainty=list(list(id='owner-interval',
    target=vi_ref('median'),lower=vi_ref('q1'),upper=vi_ref('q3'),kind='owner-claim',level=2)))
  p<-vi_prepare_box_geometry(d,c('group','site'),metadata=meta)
  expect_identical(p$data$q1,d$q1)
  expect_identical(sprintf('%a',p$data$median),sprintf('%a',d$median))
  expect_identical(sprintf('%a',p$data$upper_whisker),sprintf('%a',d$upper_whisker))
  expect_identical(p$metadata$uncertainty,meta$uncertainty)
  expect_invisible(vi_validate_data_structure(p))
  # The helper has no value scan. Finite/nonfinite wire limits belong to transport.
  d$median[1]<-Inf;expect_identical(vi_prepare_box_geometry(d,c('group','site'))$data$median[1],Inf)
})
test_that('only mapping and representation errors refuse', {
  d<-box_fixture();points<-data.table::data.table(group='absent',site='c',value=2)
  geometry_error(vi_prepare_box_geometry(d,c('group','site'),outliers=points),'UNMATCHED_OUTLIER_KEY')
  geometry_error(vi_prepare_box_geometry(rbind(d,d[1]),c('group','site')),'DUPLICATE_BOX_KEY')
  geometry_error(vi_prepare_box_geometry(d,c('group','site'),median='absent'),'MISSING_COLUMN')
  d$median<-as.character(d$median)
  geometry_error(vi_prepare_box_geometry(d,c('group','site')),'GEOMETRY_TYPE')
  geometry_error(vi_prepare_box_geometry(box_fixture(),c('group','site'),metadata=list(geometry=list(type='other'))),'NAME_COLLISION')
  empty<-vi_prepare_box_geometry(box_fixture()[0],c('group','site'),outliers=data.table::data.table(group=character(),site=character(),value=double()))
  expect_identical(empty$metadata$geometry$outliers$category_index,integer())
  expect_equal(nrow(empty$data),0L);expect_equal(nrow(empty$tables$outliers),0L)
})
test_that('numeric dates, factor keys and metadata retain caller ownership', {
  d<-data.table::data.table(day=as.Date(c('2026-01-02','2026-01-01')),
    group=ordered(c('B','A'),levels=c('B','A','unused')),v=c(1+2^-52,-0))
  points<-d[,list(day,group,value=v)]
  meta<-list(source=list(extra=data.table::data.table(note='original')))
  p<-vi_prepare_box_geometry(d,c('day','group'),lower='v',q1='v',median='v',q3='v',upper='v',outliers=points,metadata=meta)
  expect_identical(p$data$day,d$day);expect_identical(p$data$group,d$group)
  expect_identical(p$metadata$geometry$outliers$category_index,c(0L,1L))
  data.table::set(p$metadata$source$extra,1L,'note','changed')
  expect_identical(meta$source$extra$note,'original')
})
test_that('existing native renderer receives supplied geometry and zero-based indexes', {
  p<-vi_prepare_box_geometry(box_fixture()[1:2],c('group','site'),
    outliers=data.table::data.table(group=c('a','a|b'),site=c('b|c','c'),value=c(20,-2)))
  m<-p$metadata$geometry
  boxes<-lapply(seq_len(nrow(p$data)),function(i)lapply(m$summary,function(r)p$data[[r$column]][i]))
  boxes<-lapply(boxes,unname)
  pts<-lapply(seq_len(nrow(p$tables$outliers)),function(i)list(m$outliers$category_index[i],p$tables$outliers[[m$outliers$value$column]][i]))
  w<-vi_render(vi_chart(list(xAxis=list(type='category',data=list('box 1','box 2')),
    yAxis=list(type='value'),series=list(list(type='boxplot',data=boxes),list(type='scatter',data=pts)))))
  expect_identical(w$x$option$series[[1]]$data,list(list(1,2,3,4,5),list(10,11,12,13,14)))
  expect_identical(w$x$option$series[[2]]$data,list(list(1L,20),list(0L,-2)))
})
