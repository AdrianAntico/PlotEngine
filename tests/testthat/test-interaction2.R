# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
test_that("native graph relationships retain explicit identities", {
 n<-data.table::data.table(id=c("A","B"),label=c("A","B"),x=c(-0,1.0000000000000002),y=c(0,1));e<-data.table::data.table(source=c("A","A","A","A"),target=c("A","A","B","B"),edge=c("aa1","aa2","ab1","ab2"),value=c(2,3,-2,-0))
 c<-TransitionGraph(n,e,source="source",target="target",relationship_id="edge");o<-vi_plot_option(c)$series[[1]]
 expect_true(o$viGraphRelations);expect_length(unique(vapply(o$links,`[[`,"","viKey")),4L);expect_true(all(grepl("^relationship:",vapply(o$links,`[[`,"","viKey"))))
 f<-tempfile(fileext=".rds");vi_save(c,f);expect_identical(vi_plot_option(vi_open(f))$series,vi_plot_option(c)$series)
 e$edge<-"same";expect_error(TransitionGraph(n,e,source="source",target="target",relationship_id="edge"),"RELATIONSHIP_IDENTITY")
})
test_that("categorical Parallel keeps supplied labels and ordered factor levels", {
 d<-data.table::data.table(id=c("a","b","c"),x=c(-0,1.0000000000000002,3),category=c("2","10","2"),rank=factor(c("high","low","high"),levels=c("low","medium","high"),ordered=TRUE))
 c<-.pe_family_engines$Parallel(d,c("x","category","rank"),id="id");o<-vi_render(c)$x$option;expect_identical(o$parallelAxis[[1]]$type,"value");expect_identical(o$parallelAxis[[2]]$type,"category");expect_identical(o$parallelAxis[[2]]$data,list("2","10"));expect_identical(o$parallelAxis[[3]]$data,list("low","medium","high"))
 f<-tempfile(fileext=".rds");vi_save(c,f);expect_identical(vi_render(vi_open(f))$x$option$parallelAxis,o$parallelAxis)
 d$category[[1]]<-NA_character_;err<-tryCatch(.pe_family_engines$Parallel(d,c("x","category")),vi_data_error=identity);expect_s3_class(err,"vi_data_error");expect_identical(err$code,"PARALLEL_MISSING")
})

test_that("Chord preserves source edge masses without asserting node totals", {
 n<-data.table::data.table(id=c("A","B"),label=c("One","Two"));e<-data.table::data.table(edge=c("ab","ba","aa"),source=c("A","B","A"),target=c("B","A","A"),value=c(1.0000000000000002,2,-0))
 c<-.pe_family_engines$Chord(n,e,relationship_id="edge");o<-vi_render(c)$x$option
 expect_identical(o$series[[1]]$type,"chord");expect_identical(vapply(o$series[[1]]$links,`[[`,0,"value"),e$value);expect_true(all(vapply(o$series[[1]]$data,function(x)is.null(x$value),logical(1))))
 f<-tempfile(fileext=".rds");vi_save(c,f);expect_identical(vi_render(vi_open(f))$x$option$series,o$series)
 e$value<- -1;expect_error(.pe_family_engines$Chord(n,e),class="vi_data_error")
})
