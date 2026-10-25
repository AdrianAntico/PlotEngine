test_that("facet partition keeps plotted series separate from panel keys", {
 d<-data.table::data.table(panel=c("b","a","b","a"),series=c("s1","s1","s2","s2"),x=c(1,1,2,2),estimate=c(1+2^-52,-0,3,NA_real_),lo=c(0,-1,2,NA_real_),hi=c(2,1,4,NA_real_))
 m<-list(roles=list(group=list(vi_ref("series"))),source=list(id="supplied"),uncertainty=list(list(id="u",target=vi_ref("estimate"),lower=vi_ref("lo"),upper=vi_ref("hi"),kind="confidence",level=.95)))
 p<-vi_data_snapshot(d,m);before<-data.table::copy(p);parts<-vi_partition_series(p,"panel",retain_groups=TRUE)
 expect_length(parts,2);expect_identical(parts[[1]]$data,p$data[c(1L,3L)])
 expect_identical(parts[[1]]$metadata$roles,p$metadata$roles)
 expect_identical(parts[[2]]$metadata$uncertainty,p$metadata$uncertainty)
 expect_identical(parts[[1]]$metadata$partition$input_rows,c(1L,3L))
 expect_identical(parts[[2]]$metadata$partition$key,list(panel="a"))
 expect_identical(sprintf("%a",parts[[2]]$data$estimate[1]),sprintf("%a",-0))
 parts[[1]]$data[,estimate:=0];parts[[1]]$metadata$source$id<-"changed"
 expect_identical(p,before);expect_identical(parts[[2]]$metadata$source$id,"supplied")
 expect_error(vi_partition_series(p,"panel"),class="vi_data_error")
 expect_error(vi_partition_series(p,"panel",retain_groups=NA),class="vi_data_error")
})
test_that("trusted facet partition retains upstream records without estimation", {
 p<-vi_data_snapshot(data.table::data.table(panel=c(1,1+2^-52),x=c(1,1),estimate=c(2,3),lo=c(-Inf,-Inf),hi=c(Inf,Inf)),
   list(uncertainty=list(list(id="u",target=vi_ref("estimate"),lower=vi_ref("lo"),upper=vi_ref("hi"),kind="upstream supplied result"))))
 # Partitioning retains these records; renderer transport admission remains separate.
 z<-vi_partition_series(p,"panel",retain_groups=TRUE)
 expect_length(z,2);expect_identical(z[[2]]$metadata$partition$key,list(panel=1+2^-52))
 expect_identical(z[[1]]$data$lo,-Inf);expect_identical(z[[2]]$data$hi,Inf)
 expect_identical(z[[1]]$metadata$uncertainty,p$metadata$uncertainty)
 expect_null(z[[1]]$metadata$roles)
})

test_that("facet frame rows retain persistent identities and original source positions", {
 d<-data.table::data.table(time=c(0,0,2,2,2),id=c("a","b","c","a","b"),panel=c("one","two","two","one","two"),value=1:5)
 f<-vi_prepare_frames(d,"time","id");p<-vi_frame_data(f,2);z<-vi_partition_series(p,"panel",retain_groups=TRUE)
 expect_identical(z[[1]]$metadata$frame$entity_index,p$metadata$frame$entity_index[c(1L,3L)])
 expect_identical(z[[1]]$metadata$frame$input_rows,c(3L,5L))
 expect_identical(z[[1]]$metadata$partition$input_rows,c(1L,3L))
 expect_identical(z[[2]]$metadata$frame$key,p$metadata$frame$key)
 p$metadata$frame$entity_index<-integer();expect_error(vi_partition_series(p,"panel",retain_groups=TRUE),class="vi_data_error")
})

test_that("facet partition does not silently reuse unknown geometry indexes", {
 p<-vi_data_snapshot(data.table::data.table(panel=c("a","b"),x=1:2,y=3:4),list(geometry=list(type="supplied_paths",rows=list(1:2))))
 expect_error(vi_partition_series(p,"panel",retain_groups=TRUE),class="vi_data_error")
})
