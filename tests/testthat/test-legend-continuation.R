test_that("named legend navigation resets generated opposing anchors", {
 d<-data.frame(x=1:120,observed=as.numeric((1:120)%%17),supplied=as.numeric((1:120)%%11))
 for(theme in c("nocturne","studio")) {
  c<-Lines(data=d,x="x",y=c("observed","supplied"),theme=theme);original<-vi_plot_option(c)
  for(position in c("bottom","left","right","top","bottom")) {
   c<-vi_customize(c,legend=position);o<-vi_plot_option(c);l<-o$legend
   expect_true(l$show)
   if(position=="bottom") {expect_identical(l$top,"auto");expect_identical(l$bottom,12);expect_identical(l$orient,"horizontal")}
   if(position=="top") {expect_identical(l$bottom,"auto");expect_true(is.numeric(l$top));expect_identical(l$orient,"horizontal")}
   if(position%in%c("left","right")) {expect_identical(l$orient,"vertical");expect_identical(l[[position]],12);expect_identical(l[[if(position=="left")"right" else "left"]],"auto")}
   expect_identical(as.list(c$prepared$data),as.list(d))
   if(position!="bottom")expect_true(all(vapply(o$media,function(m)is.null(m$option$legend$top)&&is.null(m$option$legend$bottom),logical(1))))
   if(position=="bottom") {
    expect_true(any(vapply(o$media,function(m)identical(m$option$legend$bottom,50),logical(1))))
    inactive<-Filter(function(m)!is.null(m$query$minWidth)&&!is.null(m$option$dataZoom),o$media)
    expect_true(all(vapply(inactive,function(m)identical(m$option$legend$top,"auto")&&identical(m$option$legend$bottom,12),logical(1))))
   }
  }
  q<-vi_customize(c,legend="none");expect_false(vi_plot_option(q)$legend$show)
  q<-vi_customize(c,legend="bottom",native=list(legend=list(top=123,bottom="auto")))
  expect_identical(vi_plot_option(q)$legend$top,123)
  expect_identical(vi_plot_option(q)$legend$bottom,"auto")
 }
})

test_that("bottom legends and dense native navigation have separate lanes", {
 d<-data.frame(x=1:300,y=as.numeric((1:300)%%19),z=as.numeric((1:300)%%13))
 q<-Lines(data=d,x="x",y=c("y","z"),theme="nocturne",legend="bottom",zoom=TRUE)
 o<-vi_plot_option(q);expect_identical(o$legend$top,"auto");expect_identical(o$legend$bottom,50)
 z<-vi_customize(q,native=list(legend=list(bottom=7,top="auto")))
 expect_identical(vi_plot_option(z)$legend$bottom,7)
})
