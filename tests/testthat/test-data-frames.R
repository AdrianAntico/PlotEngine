frame_error <- function(expr,code) {
  e <- tryCatch(base::force(expr),vi_data_error=identity)
  expect_s3_class(e,'vi_data_error');expect_identical(e$code,code)
}

test_that('supplied frames preserve independent tuple identities and input order', {
  d <- data.table::data.table(time=c(2L,1L,2L,1L,3L),
    group=c('a|b','a','a','a|b','new'),site=c('c','b|c','b|c','c',NA_character_),
    value=c(8,3,4,7,0))
  before <- data.table::copy(d)
  f <- vi_prepare_frames(d,'time',c('group','site'))
  expect_identical(f$frame_keys$time,c(2L,1L,3L))
  expect_identical(f$entity_keys$group,c('a|b','a','new'))
  expect_identical(f$entity_index,c(0L,1L,1L,0L,2L))
  expect_identical(f$rows,list(c(1L,3L),c(2L,4L),5L))
  expect_identical(f$prepared$data,before)
  a <- vi_frame_data(f,1);b <- vi_frame_data(f,2);c <- vi_frame_data(f,3)
  expect_identical(a$data$value,c(8,4));expect_identical(b$data$value,c(3,7))
  expect_identical(c$data$value,0);expect_identical(nrow(c$data),1L)
  expect_identical(a$metadata$frame$entity_index,c(0L,1L))
  expect_identical(b$metadata$frame$entity_index,c(1L,0L))
  expect_identical(b$metadata$frame$index,1L)
  expect_identical(b$metadata$frame$input_rows,c(2L,4L))
  expect_identical(b$metadata$frame$key,f$frame_keys[2])
  expect_identical(d,before)
})

test_that('supplied values, interval meaning and common metadata pass through', {
  d <- data.table::data.table(t=c(1,2,1,2),id=c('a','a','b','b'),
    value=c(1+2^-52,-0,NA_real_,.Machine$double.xmax),
    lower=c(20,-Inf,NA_real_,7),upper=c(10,Inf,NA_real_,9))
  m <- list(source=list(id='owner-states'),units=list(list(ref=vi_ref('value'),unit='kg')),
    uncertainty=list(list(id='u',target=vi_ref('value'),lower=vi_ref('lower'),
      upper=vi_ref('upper'),kind='owner-supplied',level=2)))
  f <- vi_prepare_frames(d,'t','id',m)
  for(i in 1:2) {
    p <- vi_frame_data(f,i);expected <- d[c(i,i+2L)]
    expect_identical(p$data,expected)
    expect_identical(sprintf('%a',p$data$value),sprintf('%a',expected$value))
    expect_identical(p$metadata[names(m)],m)
    expect_silent(vi_validate_data_structure(p))
  }
})

test_that('calendar, timestamp and factor identities remain typed', {
  for(times in list(as.Date(c('2024-03-11','2024-03-10','2024-03-11')),
    as.POSIXct(c('2024-03-10 08:00:00','2024-03-10 06:00:00','2024-03-10 08:00:00'),tz='UTC'),
    factor(c('later','earlier','later'),levels=c('earlier','unused','later'),ordered=TRUE))) {
    d <- data.table::data.table(t=times,id=c('b','a','a'),value=1:3)
    f <- vi_prepare_frames(d,'t','id')
    expect_identical(f$frame_keys$t,times[c(1L,2L)])
    expect_identical(vi_frame_data(f,1)$data$t,times[c(1L,3L)])
  }
  d <- data.table::data.table(t=c(NA_integer_,1L),id=c(NA_character_,NA_character_),value=c(NA,0))
  f <- vi_prepare_frames(d,'t','id')
  expect_identical(f$entity_index,c(0L,0L));expect_identical(f$frame_keys$t,c(NA_integer_,1L))
})

test_that('caller, container and separately extracted frames are isolated', {
  d <- data.table::data.table(t=c(1L,2L),id=c('a','a'),value=c(3,4))
  m <- list(source=list(ids=data.table::data.table(id='original')))
  f <- vi_prepare_frames(d,'t','id',m);a <- vi_frame_data(f,1);b <- vi_frame_data(f,1)
  data.table::set(d,1L,'value',99);data.table::set(m$source$ids,1L,'id','caller')
  expect_identical(f$prepared$data$value,c(3,4))
  expect_identical(f$prepared$metadata$source$ids$id,'original')
  data.table::set(a$data,1L,'value',50);data.table::set(a$metadata$source$ids,1L,'id','frame')
  data.table::set(a$metadata$frame$key,1L,'t',50L)
  expect_identical(b$data$value,3);expect_identical(f$prepared$data$value,c(3,4))
  expect_identical(b$metadata$source$ids$id,'original')
  expect_identical(f$frame_keys$t,c(1L,2L))
  data.table::set(f$prepared$data,1L,'value',100)
  expect_identical(b$data$value,3);expect_identical(d$value,c(99,4))
})

test_that('only ambiguous mappings and technical inputs refuse', {
  d <- data.table::data.table(t=c(1,1),id=c('a','a'),value=c(2,3))
  frame_error(vi_prepare_frames(d,'t','id'),'DUPLICATE_FRAME_ENTITY')
  frame_error(vi_prepare_frames(d,'t',c('t','id')),'INVALID_FRAME_KEYS')
  d$t <- c(1,2)
  frame_error(vi_prepare_frames(d,'t','id',list(frame=list())),'METADATA_COLLISION')
  frame_error(vi_prepare_frames(d,'t','id',1),'INVALID_METADATA')
  f <- vi_prepare_frames(d,'t','id')
  for(i in list(0,3,1.5,NA_real_,Inf,'1',numeric()))
    frame_error(vi_frame_data(f,i),'INVALID_FRAME_INDEX')
  frame_error(vi_frame_data(list(),1),'INVALID_FRAMES')
  empty <- vi_prepare_frames(d[0],'t','id')
  expect_length(empty$rows,0L);expect_identical(empty$entity_index,integer())
  frame_error(vi_frame_data(empty,1),'INVALID_FRAME_INDEX')
})
