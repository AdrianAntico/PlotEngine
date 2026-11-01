test_that("named bento spans and responsive placement preserve scientific children", {
 d<-data.table::data.table(id=letters[1:4],x=c(-0,1+2^-52,2,3),y=c(2,NA,4,3),facet=c("A","A","B","B"))
 a<-Lines(data=d,x="x",y="y",title="Signal")
 b<-Points(data=d,x="x",y="y",title="Relation")
 inner<-Display(first=a,second=b,columns=2)
 w<-Display(main=a,support=inner,detail=b,layout=c("main main support","main main detail"),
  widths=c(1,1,1),breakpoints=list("900"=c("main support","main detail")))
 expect_identical(vi_layout_inspect(w)$layout$ids,c("main","support","detail"))
 positions<-VisualizationIntelligence:::.vi_layout_diagram(w$layout_options$layout,w$layout_options$ids)$positions
 expect_equal(unname(positions$main),c(1,1,2,2))
 r<-vi_relayout(w,layout="main support detail",widths=NULL)
 expect_identical(r$panels[[1]]$chart,w$panels[[1]]$chart)
 expect_identical(w$layout_options$layout,c("main main support","main main detail"))
 e<-vi_edit_view(w,list("support","second"),title="Changed")
 expect_identical(e$panels[[1]],w$panels[[1]])
 expect_identical(e$panels[[3]],w$panels[[3]])
 expect_identical(e$panels[[2]]$chart$panels[[1]],inner$panels[[1]])
 expect_equal(vi_plot_option(e$panels[[2]]$chart$panels[[2]]$chart)$title$text,"Changed")
 expect_equal(vi_plot_option(w$panels[[2]]$chart$panels[[2]]$chart)$title$text,"Relation")
 path<-tempfile(fileext=".rds");vi_save(e,path);z<-vi_open(path)
 expect_identical(vi_layout_inspect(z),vi_layout_inspect(e))
 expect_identical(lapply(z$panels[[1]]$chart$prepared$data,serialize,NULL),lapply(d,serialize,NULL))
 html<-as.character(htmltools::as.tags(vi_board_html(z)))
 expect_match(html,"data-vi-panel")
 expect_match(html,"@container")
 shared<-vi_customize(w,title="Shared")
 expect_equal(vi_plot_option(shared$panels[[1]]$chart)$title$text,"Shared")
 expect_equal(vi_plot_option(shared$panels[[2]]$chart$panels[[1]]$chart)$title$text,"Shared")
 expect_identical(shared$panels[[1]]$chart$prepared$data,a$prepared$data)
})
test_that("malformed placements refuse without blank successful panels",{
 d<-data.table::data.table(x=1:3,y=3:1);a<-Lines(data=d,x="x",y="y")
 bad<-list(list(layout=c("main side","main main")),list(layout="main main"),
  list(layout="main unknown"),list(layout=c("main side","main")),
  list(widths=c(1,2)),list(layout="main side",widths=1),
  list(layout="main side",widths=c(1,Inf)),list(ids=c("x","x")),
  list(gap=NaN),list(row_height=10),list(breakpoints=list("900"="main main")))
 for(args in bad)expect_error(do.call(Display,c(list(main=a,side=a),args)),"VI_LAYOUT|CSS length")
 expect_error(vi_edit_view(Display(main=a),view="absent",title="no"),"VI_LAYOUT")
})
test_that("facet layout delegates existing observed partitions",{
 d<-data.table::data.table(x=c(-0,1+2^-52,2,3),y=c(2,3,4,NA),g=c("A","A","B","B"))
 a<-Lines(data=d,x="x",y="y")
 f<-Facet(a,by="g",columns=2)
 expect_length(f$panels,2)
 expect_equal(vi_layout_inspect(f)$layout$ids,c("facet_1","facet_2"))
 expect_equal(sum(vapply(f$panels,function(p)length(p$widget$x$option$dataset$source$x),1L)),4)
 expect_s3_class(vi_edit_view(f,"facet_1",title="First"),"vi_board")
})

test_that("legacy numeric leaf selectors traverse nested tabs inside named boards",{
 d<-data.table::data.table(x=1:3,y=3:1)
 a<-Lines(data=d,x="x",y="y",title="A")
 b<-Points(data=d,x="x",y="y",title="B")
 w<-Display(main=a,detail=vi_tabs(list(a,b)))
 e<-vi_edit_view(w,3,title="Last")
 expect_identical(e$panels[[1]],w$panels[[1]])
 expect_identical(e$panels[[2]]$chart$widgets[[1]],w$panels[[2]]$chart$widgets[[1]])
 expect_equal(e$panels[[2]]$chart$widgets[[2]]$x$option$title$text,"Last")
})

test_that("explicit aspect viewports preserve chart-owned axes",{
 d<-data.table::data.table(x=1:3,y=3:1);a<-Lines(data=d,x="x",y="y")
 w<-Display(main=a,aspects=list(main=1))
 expect_identical(w$panels[[1]]$chart,a)
 expect_match(as.character(htmltools::as.tags(vi_board_html(w))),"aspect-ratio:1")
 expect_error(Display(main=a,aspects=list(absent=1)),"VI_LAYOUT")
})
