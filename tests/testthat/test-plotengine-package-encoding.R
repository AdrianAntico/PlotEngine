test_that('group composition helper remains serializable without title rewriting', {
 restored<-unserialize(serialize(.vi_present_groups,NULL))
 expect_identical(base::body(restored),base::body(.vi_present_groups))
 d<-data.table::data.table(x=1:2,y=1:2,g=c('\u6771\u4eac','Lab Y'))
 c<-Lines(d,'x','y',group='g',TitleParams=TitleParams(text='Keep'),DisplayParams=DisplayParams(type='grid'))
 expect_identical(c$partition_labels,d$g)
 expect_identical(PlotOption(c$panels[[1]]$chart)$title$text,'Keep')
})

test_that('graphic native Pick properties have explicit typed R formals', {
 for(fn in list(ChildrenParams,ElementsParams,GraphicParams)) {
  expect_true(all(c('ignore','silent','x','y')%in%names(formals(fn))))
  value<-fn(ignore=TRUE,silent=FALSE,x=2,y=3)
  expect_identical(.pe_native(value)[c('ignore','silent','x','y')],list(ignore=TRUE,silent=FALSE,x=2,y=3))
  expect_error(fn(ignore='yes'),'ignore')
 }
})

test_that("Forest generated heading metrics and reference caption follow the resolved theme", {
 d<-data.table::data.table(term=c("A","B"),estimate=c(1.2,.8),lower=c(.8,.4),upper=c(1.7,1.2))
 c<-Forest(d,label="term",estimate="estimate",lower="lower",upper="upper",reference=1,theme="editorial")
 o<-PlotOption(c)
 expect_gte(o$title$textStyle$lineHeight,o$title$textStyle$fontSize)
 expect_true(grepl("\u00b7 Reference 1",o$title$subtext,fixed=TRUE))
 explicit<-Update(c,TitleParams=TitleParams(TextStyleParams=TextStyleParams(lineHeight=42)))
 expect_identical(PlotOption(explicit)$title$textStyle$lineHeight,42)
})
