event_fixture<-function(){
 d<-data.table::data.table(t=c(0,.5,2,7),value=c(1,.9,NA,.4),risk=c(100,90,75,40),lo=c(1,.8,NA,.2),hi=c(1,.95,NA,.6))
 vi_prepare_data(d,list(source=list(id="supplied event-time results"),uncertainty=list(list(id="ci",target=vi_ref("value"),lower=vi_ref("lo"),upper=vi_ref("hi"),kind="confidence",level=.95))))
}
test_that("event-time values are supplied right-continuous geometry without estimation",{
 d<-event_fixture();before<-data.table::copy(d);z<-vi_event_time_views(d,"t","value","risk","ci")
 expect_named(z,c("curve","risk"));expect_s3_class(z$curve,"vi_chart")
 expect_identical(z$curve$option$series[[2]]$step,"end")
 expect_identical(z$curve$option$series[[2]]$data,list(list(0,1),list(.5,.9),list(2,NA_real_),list(7,.4)))
 expect_false(z$curve$option$series[[2]]$connectNulls)
 expect_identical(z$risk$option$series[[1]]$data[[3]],list(2,75))
 expect_identical(z$risk$option$series[[1]]$type,"scatter")
 expect_length(z$curve$option$series,2)
 expect_identical(z$curve$metadata$uncertainty,d$metadata$uncertainty)
 expect_identical(z$curve$metadata$event_time$input_rows,1:4)
 z$curve$metadata$uncertainty[[1]]$level<-.2;z$risk$option$series[[1]]$data[[1]][[2]]<-0
 expect_identical(d,before)
 expect_s3_class(vi_render(vi_event_time_views(d,"t","value")$curve),"htmlwidget")
})
test_that("technical step shape safeguards do not validate upstream probabilities",{
 d<-event_fixture();d$data$value<-c(4,3,2,-1)
 z<-vi_event_time_views(d,"t","value",native=list(yAxis=list(min=-2)))
 expect_named(z,"curve");expect_identical(z$curve$option$series[[1]]$data[[4]],list(7,-1))
 expect_identical(z$curve$option$yAxis$min,-2)
 d$data$t<-c(0,2,.5,7);expect_error(vi_event_time_views(d,"t","value"),class="vi_data_error")
 d$data$t<-c(0,.5,.5,7);expect_error(vi_event_time_views(d,"t","value"),class="vi_data_error")
 d<-event_fixture();expect_error(vi_event_time_views(d,"t","value",interval="missing"),class="vi_data_error")
 d$data[,group:=c("a","a","b","b")];d$metadata$roles$group<-list(vi_ref("group"))
 expect_error(vi_event_time_views(d,"t","value"),class="vi_chart_error")
})

test_that("raw tables retain supplied metadata and caller isolation", {
 d<-event_fixture();raw<-data.table::copy(d$data)
 a<-vi_event_time_views(d,"t","value","risk","ci")
 b<-vi_event_time_views(raw,"t","value","risk","ci",metadata=d$metadata)
 expect_identical(a,b);raw[,value:=0]
 expect_identical(b$curve$option$series[[2]]$data[[1]],list(0,1))
 expect_error(vi_event_time_views(d,"t","value",metadata=list(source="replacement")),class="vi_data_error")
})

test_that("risk panel shares the exact time scale and horizontal bounds", {
 d<-event_fixture();z<-vi_event_time_views(d,"t","value","risk",native=list(xAxis=list(min=-1,max=9,name="months"),grid=list(left=90,right=50)))
 expect_identical(z$risk$option$xAxis,z$curve$option$xAxis)
 expect_identical(z$risk$option$grid$left,90)
 expect_identical(z$risk$option$grid$right,50)
 expect_false(z$risk$option$grid$containLabel)
})
