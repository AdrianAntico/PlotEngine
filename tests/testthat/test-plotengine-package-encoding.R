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
