# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
test_that("explicit transition graph and board preserve supplied relationships", {
 s<-data.table::data.table(id=c("A","B"),label=c("First","Second"));t<-data.table::data.table(from=c("A","A","B"),to=c("A","B","A"),value=c(0,1.0000000000000002,-0))
 g<-TransitionGraph(s,t,focus="A");o<-vi_plot_option(g)
 expect_length(o$series[[1]]$links,3L);expect_true(o$series[[1]]$data[[1]]$selected)
 expect_identical(o$series[[1]]$links[[2]]$value,t$value[[2]])
 f<-tempfile(fileext=".rds");vi_save(g,f);r<-vi_open(f);expect_identical(vi_plot_option(r)$series,o$series)
 expect_identical(vi_plot_option(.pe_family_engines$Transitions(s,t,display="single"))$series[[1]]$links,o$series[[1]]$links)
 b<-TransitionBoard(s,t,focus="A");expect_s3_class(b,"vi_board")
 f<-tempfile(fileext=".rds");vi_save(b,f);expect_s3_class(vi_open(f),"vi_board")
 expect_error(TransitionGraph(s,t,focus="absent"),"STATE_FOCUS")
 expect_error(TransitionBoard(s,t,display="single"),"VI_DISPLAY")
})

test_that("Scene native arrangements reuse public graph lifecycle", {
 n<-data.table::data.table(id=c("A","B","C"),label=c("One","Two","Three"),x=c(-0,1.0000000000000002,3),y=c(1,2,0));e<-data.table::data.table(source=c("A","B","C"),target=c("B","C","A"))
 for(layout in c("force","circular")) {
  c<-.pe_family_engines$Scene(n,e,layout=layout);expect_identical(vi_plot_option(c)$series[[1]]$layout,layout)
  f<-tempfile(fileext=".rds");vi_save(c,f);expect_identical(vi_plot_option(vi_open(f))$series,vi_plot_option(c)$series)
  expect_identical(c$prepared$data,n)
 }
 expect_s3_class(.pe_family_engines$Scene(n,e,layout="supplied"),"vi_chart")
 expect_s3_class(.pe_family_engines$Scene(n,e,layout="layered"),"vi_chart")
 expect_error(.pe_family_engines$Scene(n,e,layout="force",annotations=list()),"VI_SCENE_LAYOUT")
})

test_that("transition signs are annotations, Network flow restrictions remain", {
 s<-data.table::data.table(id=c("A","B"),label=c("A","B"));t<-data.table::data.table(from="A",to="B",value=-2)
 expect_identical(vi_plot_option(TransitionGraph(s,t))$series[[1]]$links[[1]]$value,-2)
 e<-data.table::data.table(source="A",target="B",value=-2)
 expect_error(.pe_family_engines$Network(s,e,weight="value"),"LINK_WEIGHT")
})
