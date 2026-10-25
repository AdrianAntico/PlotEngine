fan_fixture <- function() {
 d<-data.table::data.table(t=c(0,.5,3,7),estimate=c(1+2^-52,2,NA,4),lo80=c(-1,0,1,2),hi80=c(2,3,4,5),lo50=c(.5,1,2,3),hi50=c(1.5,2.5,3,4.5))
 u<-function(id,lo,hi,level)list(id=id,target=vi_ref("estimate"),lower=vi_ref(lo),upper=vi_ref(hi),kind="prediction",level=level,source_ref="upstream")
 vi_prepare_data(d,list(uncertainty=list(u("wide","lo80","hi80",.8),u("central","lo50","hi50",.5)),source=list(id="upstream"),limitations="supplied scenario only"))
}
test_that("multiple supplied intervals retain meaning, exact values and ownership", {
 d<-fan_fixture();before<-data.table::copy(d)
 z<-vi_interval_fan(d,"t","estimate",c("wide","central"))
 expect_s3_class(z,"vi_chart");expect_length(z$option$series,5)
 expect_identical(z$option$series[[2]]$data[[1]],list(0,-1,2,1+2^-52))
 expect_identical(z$option$series[[4]]$data[[2]],list(.5,1,2.5,2))
 expect_identical(z$option$series[[5]]$data[[1]],list(0,1+2^-52))
 expect_identical(z$metadata$uncertainty,d$metadata$uncertainty)
 expect_identical(z$metadata$fan$displayed_intervals,c("wide","central"))
 expect_identical(z$metadata$limitations,"supplied scenario only")
 expect_identical(z$option$series[[1]]$data[[1]],list(0,.5,-1,2,0,3,1+2^-52,2))
 expect_identical(z$option$series[[5]]$data[[3]][[2]],NA_real_)
 z$metadata$uncertainty[[1]]$level<-.1;z$option$series[[2]]$data[[1]][[2]]<-99
 expect_identical(d,before)
 expect_s3_class(vi_render(vi_interval_fan(d,"t","estimate",c("wide","central"))),"htmlwidget")
})
test_that("explicit subsets and glyph-only mode do not invent omitted intervals", {
 d<-fan_fixture();z<-vi_interval_fan(d,"t","estimate","central",connect=FALSE)
 expect_length(z$option$series,2);expect_identical(z$option$series[[2]]$type,"scatter")
 expect_identical(z$metadata$fan$not_displayed_intervals,"wide")
 expect_length(z$metadata$uncertainty,2)
 expect_error(vi_interval_fan(d,"t","estimate",c("wide","wide")),class="vi_data_error")
 expect_error(vi_interval_fan(d,"t","estimate","unknown"),class="vi_data_error")
 d$metadata$uncertainty[[2]]$target<-vi_ref("lo50")
 expect_error(vi_interval_fan(d,"t","estimate","central"),class="vi_chart_error")
})
test_that("supplied row order and separate series remain explicit", {
 d<-fan_fixture();d$data<-d$data[c(4,1,2,3)]
 z<-vi_interval_fan(d,"t","estimate",c("central","wide"))
 expect_identical(z$option$series[[5]]$data[[1]],list(7,4))
 expect_identical(z$metadata$fan$displayed_intervals,c("central","wide"))
 d$data[,scenario:=c("a","b","a","b")];d$metadata$roles$group<-list(vi_ref("scenario"))
 expect_error(vi_interval_fan(d,"t","estimate","wide"),class="vi_chart_error")
})

test_that("raw supplied tables use one trusted snapshot and retain envelope equivalence", {
 d<-fan_fixture();raw<-data.table::copy(d$data);before<-data.table::copy(raw)
 a<-vi_interval_fan(d,"t","estimate",c("wide","central"))
 b<-vi_interval_fan(raw,"t","estimate",c("wide","central"),metadata=d$metadata)
 expect_identical(a,b);expect_identical(raw,before)
 raw[,estimate:=0];expect_identical(b$option$series[[5]]$data[[1]],list(0,1+2^-52))
 expect_error(vi_interval_fan(d,"t","estimate","wide",metadata=list(source="replacement")),class="vi_data_error")
})
