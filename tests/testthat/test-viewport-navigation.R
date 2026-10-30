test_that("width branches preserve scientific data and native override priority",{
 d<-data.frame(x=1:120,y=as.numeric((1:120)%%17),other=as.numeric((1:120)%%13))
 c<-Lines(d,"x",c("y","other"));o<-vi_plot_option(c)
 expect_true(length(o$media)>0L)
 expect_true(any(vapply(o$media,function(m)isTRUE(m$option$dataZoom[[2]]$show),logical(1))))
 expect_true(any(vapply(o$media,function(m)identical(m$option$dataZoom[[2]]$show,FALSE),logical(1))))
 expect_true(all(vapply(o$media,function(m)is.null(m$option$dataset),logical(1))))
 p<-tempfile(fileext=".rds");vi_save(c,p);expect_equal(vi_plot_option(vi_open(p))$media,o$media,tolerance=0)
 q<-vi_customize(c,zoom=FALSE,show_symbol=TRUE);oq<-vi_plot_option(q)
 expect_true(all(vapply(oq$media,function(m)is.null(m$option$dataZoom)||!length(m$option$dataZoom),logical(1))))
 expect_equal(vi_plot_option(c),o,tolerance=0)
 explicit<-Lines(d,"x","y",zoom=FALSE,show_symbol=FALSE)
 expect_false(isTRUE(vi_plot_option(explicit)$series[[1]]$showSymbol))
})

test_that("semantic export preserves native and quiet choices",{
 d<-data.frame(x=c("A","B"),y=c("C","D"),z=c(1,2))
 expect_true(!is.null(vi_plot_option(Heatmap(d,"x","y","z"))$toolbox$feature$saveAsImage))
 raw<-vi_chart(list(series=list(list(type="pie",data=list(1,2))),toolbox=list(show=FALSE)))
 expect_false(vi_design_apply(raw,"nocturne")$option$toolbox$show)
 expect_false(vi_design_apply(raw,vi_design(interaction="quiet"))$option$toolbox$show)
})

test_that("different supplied cardinalities do not reuse stale width queries",{
 d<-rbind(data.frame(t=0,id=as.character(1:60),x=1:60,y=as.numeric((1:60)%%17)),data.frame(t=1,id=as.character(1:120),x=1:120,y=as.numeric((1:120)%%17)))
 chart<-Lines(d,"x","y");f<-vi_prepare_frames(d,"t","id");build<-VisualizationIntelligence:::.vi_evolution_spec
 args<-list(chart,f,1L,NULL,1000,FALSE,FALSE,TRUE,NULL,"columns")
 a<-do.call(build,c(args,list(reuse=TRUE)));b<-do.call(build,c(args,list(reuse=FALSE)))
 expect_identical(a$frames,b$frames);expect_identical(a$compilation,"per-frame")
})
