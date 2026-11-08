test_that("full replacement reuses admitted recipe but additional intent still resolves", {
 d<-data.table::data.table(x=c("a","b","c"),y=c(-0,1+2^-52,3))
 before<-Bars(data=d,x="x",y="y",TitleParams=TitleParams(text="before"))
 replacement<-Bars(data=d,x="x",y="y",TitleParams=TitleParams(text="replacement"))
 expect_identical(Update(before,replacement=replacement),replacement)
 expect_identical(PlotOption(Update(before,replacement=replacement,TitleParams=TitleParams(text="extra")))$title$text,"extra")
 expect_error(Update(before,replacement=list()),"newly constructed")
 expect_error(Update(before,replacement=replacement,height=-1),"size")
 expect_error(Update(before,replacement=replacement,replaceMerge="invalid"),"canonical")
 expect_identical(PlotOption(replacement)$title$text,"replacement")
})
test_that("immutable component-map reuse preserves explicit native updates", {
 chart<-Bars(data=data.table::data.table(x="a",y=2),x="x",y="y")
 original_title<-PlotOption(chart)$title$text
 first<-PlotOption(Update(chart,TitleParams=TitleParams(text="one")))
 second<-PlotOption(Update(chart,TitleParams=TitleParams(text="two")))
 expect_identical(first$title$text,"one")
 expect_identical(second$title$text,"two")
 expect_identical(PlotOption(chart)$title$text,original_title)
})

test_that("cached title-only construction matches a fresh resolution and owns options", {
 d<-data.table::data.table(x=c("a","b"),y=c(1,2))
 invisible(Bars(data=d,x="x",y="y",TitleParams=TitleParams(text="first")))
 cached<-Bars(data=d,x="x",y="y",TitleParams=TitleParams(text="second"))
 fresh<-cached;fresh$resolution<-NULL
 expect_equal(PlotOption(cached),PlotOption(fresh))
 option<-PlotOption(cached);option$title$text<-"caller edit"
 expect_identical(PlotOption(cached)$title$text,"second")
})

test_that("reused presentation literals cannot authorize changed executable or nonfinite leaves", {
 prior<-Trust(FALSE);on.exit(Trust(prior),add=TRUE)
 wire<-PlotEngine:::.vi_live_wire
 msg<-list(widget=list(option=list(title=list(text="literal",textStyle=list(fontSize=18)))))
 first<-wire(msg);expect_identical(wire(msg),first)
 msg$widget$option$title$textStyle$fontSize<-Inf
 expect_error(wire(msg),"cannot be JSON")
 msg$widget$option$title$textStyle$fontSize<-18
 msg$widget$option$title$text<-htmlwidgets::JS("function(){return 'not admitted';}")
 expect_error(wire(msg),"VI_CALLBACK")
})
