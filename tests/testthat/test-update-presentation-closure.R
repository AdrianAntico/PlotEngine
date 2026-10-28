test_that("data-only reuse equals fresh compilation and transports current values", {
 messages<-list();session<-list(ns=identity,input=list(),sendCustomMessage=function(type,x){messages[[length(messages)+1L]]<<-x})
 d<-data.frame(x=1:4,y=c(-0,1.2345678901234567,2,3));chart<-Lines(d,"x","y")
 p<-vi_proxy("chart",session=session,chart=chart)
 for(i in 1:3){z<-d;z$y<-z$y+i/10;vi_update(p,data=z)
   a<-getFromNamespace(".vi_chart_message","VisualizationIntelligence")(p$chart,FALSE,TRUE,"auto",option=p$presentation$option)
   b<-getFromNamespace(".vi_chart_message","VisualizationIntelligence")(p$chart,FALSE,TRUE,"auto")
   expect_identical(a,b);expect_identical(p$chart$prepared$data$y,z$y)
 }
 expect_length(messages,3);expect_true(!is.null(p$presentation))
 vi_update(p,title="Changed");expect_null(p$presentation)
 vi_update(p,data=d);expect_identical(p$presentation$option$title$text,"Changed")
 vi_update(p,data=d[1:2,]);expect_identical(p$presentation$key$rows,2L)
})
test_that("unsupported types refuse without a stale cached message", {
 sent<-0L;session<-list(ns=identity,input=list(),sendCustomMessage=function(type,x){sent<<-sent+1L})
 d<-data.frame(x=1:4,y=1:4);p<-vi_proxy("chart",session=session,chart=Lines(d,"x","y"))
 vi_update(p,data=d);bad<-d;bad$y<-letters[1:4]
 expect_error(vi_update(p,data=bad),"numeric");expect_identical(sent,1L)
 expect_null(p$presentation)
})
test_that("data-dependent colors keep the existing full compile path", {
 f<-getFromNamespace(".vi_update_presentation_key","VisualizationIntelligence")
 d<-data.frame(x=1:4,y=1:4,v=4:1)
 expect_null(f(Points(d,"x","y",color_by="v")))
 expect_null(f(Lines(data.frame(x=letters[1:4],y=1:4),"x","y")))
})

test_that("scale, sign, missingness and precision changes equal a fresh widget", {
 session<-list(ns=identity,input=list(),sendCustomMessage=function(type,x){})
 d<-data.frame(x=1:4,y=c(1,2,3,4));p<-vi_proxy("chart",session=session,chart=Lines(d,"x","y"))
 for(values in list(c(-0,1e-300,-1e300,1e300),c(1,1.0000000000000002,NA,2),c(-2,-1,0,1))) {
   z<-d;z$y<-values;vi_update(p,data=z)
   a<-getFromNamespace(".vi_chart_message","VisualizationIntelligence")(p$chart,FALSE,TRUE,"auto",option=p$presentation$option)
   b<-getFromNamespace(".vi_chart_message","VisualizationIntelligence")(p$chart,FALSE,TRUE,"auto")
   expect_identical(a,b)
 }
})
