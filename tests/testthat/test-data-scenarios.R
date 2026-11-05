scenario_error <- function(expr,code) {
  e <- tryCatch(base::force(expr),vi_data_error=identity)
  expect_s3_class(e,'vi_data_error');expect_identical(e$code,code)
}

test_that('branch and irregular time tuples preserve supplied frames and origins', {
  d <- data.table::data.table(branch=c('a|b','a','a|b','a|b','a'),
    model=c('c','b|c','c','c','b|c'),t=c(4.75,4.75,-1,4.75,8.125),
    id=c('b','b','a','a','a'),kind=c('observed','simulated','observed','visual_interpolation','simulated'),
    value=c(1+2^-52,5,NA_real_,-0,9))
  m <- list(source=list(id='upstream-branches'),units=list(list(ref=vi_ref('value'),unit='kg')))
  f <- vi_prepare_frames(d,'t','id',m,scenario=c('branch','model'),state_kind='kind')
  expect_identical(f$frame_keys,d[c(1L,2L,3L,5L),c('branch','model','t'),with=FALSE])
  expect_identical(f$rows,list(c(1L,4L),2L,3L,5L))
  p <- vi_frame_data(f,1)
  expect_identical(p$data,d[c(1L,4L)])
  expect_identical(sprintf('%a',p$data$value),sprintf('%a',d$value[c(1L,4L)]))
  expect_identical(p$data$kind,c('observed','visual_interpolation'))
  expect_identical(p$metadata[names(m)],m)
  expect_identical(p$metadata$frame$scenario,lapply(c('branch','model'),vi_ref))
  expect_identical(p$metadata$frame$state_kind,vi_ref('kind'))
  expect_identical(p$metadata$frame$entity_index,c(0L,1L))
  expect_identical(nrow(vi_frame_data(f,4)$data),1L)
})

test_that('registry identities survive separate containers and changing membership', {
  registry <- data.table::data.table(site=c('x','y','x','z'),id=c('a','b','c','new'),unused=1:4)
  one <- data.table::data.table(t=c(1L,1L,2L),site=c('x','y','x'),id=c('c','b','a'),value=c(3,2,1))
  two <- data.table::data.table(t=c(9L,9L),site=c('z','y'),id=c('new','b'),value=c(4,2))
  a <- vi_prepare_frames(one,'t',c('site','id'),entities=registry)
  b <- vi_prepare_frames(two,'t',c('site','id'),entities=registry)
  expect_identical(a$entity_index,c(2L,1L,0L))
  expect_identical(b$entity_index,c(3L,1L))
  expect_identical(a$entity_keys,registry[,c('site','id'),with=FALSE])
  expect_identical(nrow(a$entity_keys),4L)
  expect_identical(vi_frame_data(a,2)$data$value,1)
  expect_identical(vi_frame_data(b,1)$metadata$frame$entity_index_scope,'registry')
  data.table::set(registry,1L,'id','changed')
  expect_identical(a$entity_keys$id[1],'a')
  data.table::set(a$entity_keys,2L,'id','local')
  expect_identical(b$entity_keys$id[2],'b');expect_identical(registry$id[2],'b')
})

test_that('typed scenario and timestamp coordinates retain their attributes', {
  time <- as.POSIXct(c('2024-11-03 05:30:00','2024-11-03 06:30:00'),tz='UTC')
  d <- data.table::data.table(t=time,branch=factor(c('future','observed'),levels=c('observed','future','unused'),ordered=TRUE),
    id=c('a','a'),kind=factor(c('simulated','observed')),value=c(Inf,NA_real_))
  f <- vi_prepare_frames(d,'t','id',scenario='branch',state_kind='kind')
  expect_identical(f$frame_keys$t,time)
  expect_identical(f$frame_keys$branch,d$branch)
  expect_identical(vi_frame_data(f,1)$data$kind,d$kind[1])
  expect_identical(vi_frame_data(f,2)$metadata$frame$key$t,time[2])
  expect_identical(f$prepared$data,d)
})

test_that('representation errors refuse without interpreting scientific values', {
  d <- data.table::data.table(t=c(1,1),branch=c('a','b'),id=c('x','x'),kind=c('observed','simulated'),value=c(-Inf,Inf))
  expect_s3_class(vi_prepare_frames(d,'t','id',scenario='branch',state_kind='kind'),'vi_supplied_frames')
  scenario_error(vi_prepare_frames(d,'t','id',scenario='id'),'INVALID_FRAME_KEYS')
  scenario_error(vi_prepare_frames(d,'t','id',scenario='branch',state_kind='t'),'INVALID_STATE_KIND')
  bad <- data.table::copy(d);bad$kind[2] <- 'prediction'
  scenario_error(vi_prepare_frames(bad,'t','id',scenario='branch',state_kind='kind'),'INVALID_STATE_KIND')
  bad$kind[2] <- NA_character_
  scenario_error(vi_prepare_frames(bad,'t','id',scenario='branch',state_kind='kind'),'INVALID_STATE_KIND')
  scenario_error(vi_prepare_frames(d,'t','id',scenario='branch',entities=data.frame(id=c('x','x'))),'DUPLICATE_ENTITY_KEY')
  scenario_error(vi_prepare_frames(d,'t','id',scenario='branch',entities=data.frame(id='y')),'UNKNOWN_ENTITY_KEY')
  scenario_error(vi_prepare_frames(d,'t','id',scenario='branch',entities=data.frame(id=1)),'ENTITY_KEY_TYPE')
})

test_that('legacy objects still extract and empty registered frames retain identity space', {
  d <- data.table::data.table(t=1,id='a',value=2)
  f <- vi_prepare_frames(d,'t','id')
  old <- f;old$scenario <- NULL;old$state_kind <- NULL;old$entity_index_scope <- NULL
  expect_identical(vi_frame_data(f,1),vi_frame_data(old,1))
  empty <- vi_prepare_frames(d[0],'t','id',entities=data.frame(id=c('a','b')))
  expect_identical(empty$entity_keys$id,c('a','b'))
  expect_length(empty$rows,0L);expect_identical(empty$entity_index,integer())
})
