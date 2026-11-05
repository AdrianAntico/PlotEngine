# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
test_that("data-only reuse equals fresh compilation and transports current values", {
 messages<-list();session<-list(ns=identity,input=list(),sendCustomMessage=function(type,x){messages[[length(messages)+1L]]<<-x})
 d<-data.frame(x=1:4,y=c(-0,1.2345678901234567,2,3));chart<-.pe_family_engines$Lines(d,"x","y")
 p<-vi_proxy("chart",session=session,chart=chart)
 for(i in 1:3){z<-d;z$y<-z$y+i/10;vi_update(p,data=z)
   a<-getFromNamespace(".vi_chart_message","PlotEngine")(p$chart,FALSE,TRUE,"auto",option=p$presentation$option)
   b<-getFromNamespace(".vi_chart_message","PlotEngine")(p$chart,FALSE,TRUE,"auto")
   expect_identical(a,b);expect_identical(p$chart$prepared$data$y,z$y)
 }
 expect_length(messages,3);expect_true(!is.null(p$presentation))
 vi_update(p,title="Changed");expect_null(p$presentation)
 vi_update(p,data=d);expect_identical(p$presentation$option$title$text,"Changed")
 vi_update(p,data=d[1:2,]);expect_identical(p$presentation$key$rows,2L)
})
test_that("unsupported types refuse without a stale cached message", {
 sent<-0L;session<-list(ns=identity,input=list(),sendCustomMessage=function(type,x){sent<<-sent+1L})
 d<-data.frame(x=1:4,y=1:4);p<-vi_proxy("chart",session=session,chart=.pe_family_engines$Lines(d,"x","y"))
 vi_update(p,data=d);bad<-d;bad$y<-letters[1:4]
 expect_error(vi_update(p,data=bad),"numeric");expect_identical(sent,1L)
 expect_null(p$presentation)
})
test_that("data-dependent colors keep the existing full compile path", {
 f<-getFromNamespace(".vi_update_presentation_key","PlotEngine")
 d<-data.frame(x=1:4,y=1:4,v=4:1)
 expect_null(f(.pe_family_engines$Points(d,"x","y",color_by="v")))
 expect_true(!is.null(f(.pe_family_engines$Lines(data.frame(x=letters[1:4],y=1:4),"x","y"))))
 expect_null(f(.pe_family_engines$Lines(data.frame(x=factor(letters[1:4]),y=1:4),"x","y")))
})

test_that("scale, sign, missingness and precision changes equal a fresh widget", {
 session<-list(ns=identity,input=list(),sendCustomMessage=function(type,x){})
 d<-data.frame(x=1:4,y=c(1,2,3,4));p<-vi_proxy("chart",session=session,chart=.pe_family_engines$Lines(d,"x","y"))
 for(values in list(c(-0,1e-300,-1e300,1e300),c(1,1.0000000000000002,NA,2),c(-2,-1,0,1))) {
   z<-d;z$y<-values;vi_update(p,data=z)
   a<-getFromNamespace(".vi_chart_message","PlotEngine")(p$chart,FALSE,TRUE,"auto",option=p$presentation$option)
   b<-getFromNamespace(".vi_chart_message","PlotEngine")(p$chart,FALSE,TRUE,"auto")
   expect_identical(a,b)
 }
})


test_that("character category reuse equals fresh full messages across semantic changes", {
 sent<-list();session<-list(ns=identity,input=list(),sendCustomMessage=function(type,x){sent[[length(sent)+1L]]<<-x})
 d<-data.frame(label=c('North','South','West'),y=c(-0,1.0000000000000002,2))
 p<-vi_proxy('chart',session=session,chart=.pe_family_engines$Bars(d,'label','y',palette=c('#123456','#abcdef')))
 message<-getFromNamespace('.vi_chart_message','PlotEngine')
 for(z in list(d,base::transform(d,y=c(-1,NA,1e300)),base::transform(d,label=c('East','South','West')),d[3:1,],base::transform(d,label=c('North','North','West')))) {
   vi_update(p,data=z)
   expect_true(!is.null(p$presentation))
   a<-message(p$chart,FALSE,TRUE,'auto',option=p$presentation$option)
   b<-message(p$chart,FALSE,TRUE,'auto')
   expect_identical(a,b)
   expect_identical(p$chart$prepared$data$label,z$label)
   expect_identical(p$chart$prepared$data$y,z$y)
 }
 expect_length(sent,5)
 expect_identical(d$label,c('North','South','West'))
 vi_update(p,title='Changed');expect_null(p$presentation)
 vi_update(p,data=d);expect_identical(p$presentation$option$title$text,'Changed')
 vi_update(p,data=d[1:2,]);expect_identical(p$presentation$key$rows,2L)
})
