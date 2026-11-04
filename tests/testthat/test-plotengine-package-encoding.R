test_that('group display separator has explicit portable UTF-8 encoding', {
 collect<-function(x) {
  if(is.character(x))return(x)
  if(is.call(x)||is.pairlist(x)||is.expression(x))return(unlist(lapply(as.list(x),collect),use.names=FALSE))
  character()
 }
 text<-collect(body(.vi_present_groups))
 separator<-text[grepl("\u2014",text,fixed=TRUE)]
 expect_identical(separator," \u2014 ")
 expect_identical(Encoding(separator),"UTF-8")
 restored<-unserialize(serialize(.vi_present_groups,NULL))
 expect_identical(body(restored),body(.vi_present_groups))
})


test_that('graphic native Pick properties have explicit typed R formals', {
 for(fn in list(GraphicComponentGroupStyle,GraphicComponentTextStyle,GraphicComponentLooseStyle)) {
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
 explicit<-Update(c,TitleStyle=TitleStyle(textStyle=TitleTextStyle(lineHeight=42)))
 expect_identical(PlotOption(explicit)$title$textStyle$lineHeight,42)
})
