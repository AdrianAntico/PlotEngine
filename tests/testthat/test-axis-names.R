test_that("ordinary layers and direct constructors accept axis sides without changing native indexes", {
 d<-data.frame(x=c("a","b"),amount=c(10,20),rate=c(.2,.3))
 left<-vi_layer("amount","bar",axis="left");right<-vi_layer("rate","line",axis="right")
 expect_identical(left$axis,0L);expect_identical(right$axis,1L)
 c<-vi_bar(d,"x","amount",layers=list(right),secondary_label="Rate")
 o<-vi_plot_option(c);expect_identical(o$series[[2]]$yAxisIndex,1L);expect_identical(o$yAxis[[2]]$position,"right")
 direct<-vi_create(d,"x",c("amount","rate"),type=c("bar","line"),y_axis=c("left","right"))
 expect_identical(direct$specification$y_axis,c(0L,1L))
 expect_identical(vi_series("rate",axis=2L)$axis,2L)
 expect_error(vi_layer("rate",axis="middle"),"left");expect_error(vi_create(d,"x","amount",y_axis="1"),"left")
 s<-new.env();s$input<-list();s$ns<-identity;s$sendCustomMessage<-function(type,message)s$wire<-message
 p<-vi_proxy("plot",s,vi_bar(d,"x","amount"));vi_add_series(p,"rate",axis="right")
 x<-jsonlite::fromJSON(s$wire,simplifyVector=FALSE)$x
 expect_identical(x$widget$option$series[[2]]$yAxisIndex,1L)
})
