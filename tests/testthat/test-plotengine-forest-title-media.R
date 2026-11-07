test_that("Forest title metrics and width restore with the native default media", {
 d<-data.table::data.table(term=c("Input A","Input B","Input C","Input D"),estimate=c(1.2,.75,1.6,.95),lower=c(.8,.4,1.1,.65),upper=c(1.7,1.2,2,1.3))
 for(theme in c("nocturne","editorial")) {
  c<-Forest(d,label="term",estimate="estimate",lower="lower",upper="upper",theme=theme,
   TitleParams=TitleParams(text="Supplied estimates and bounds across independent observed conditions"))
  o<-PlotOption(c);fallback<-Filter(function(m)is.null(m$query),o$media)[[1L]]$option
  expect_identical(fallback$title$text,o$title$text)
  expect_identical(fallback$title$textStyle$fontSize,o$title$textStyle$fontSize)
  expect_null(fallback$title$textStyle$width)
  narrow<-Filter(function(m)identical(m$query$maxWidth,420),o$media)[[1L]]$option
  expect_gte(narrow$title$textStyle$lineHeight,narrow$title$textStyle$fontSize)
  expect_gt(narrow$grid$top,132)
  expect_false(narrow$graphic$elements[[1L]]$ignore)
  custom<-Update(c,TitleParams=TitleParams(TextStyleParams=TextStyleParams(fontSize=26,lineHeight=37,width=240)),GridParams=GridParams(top=225))
  z<-Filter(function(m)identical(m$query$maxWidth,420),PlotOption(custom)$media)[[1L]]$option
  expect_identical(z$title$textStyle$width,240)
  expect_identical(z$title$textStyle$lineHeight,37)
  expect_identical(PlotOption(custom)$series,o$series)
  switched<-Update(c,theme="copper");sw<-PlotOption(switched)
  fallback_sw<-Filter(function(m)is.null(m$query),sw$media)[[1L]]$option
  expect_identical(fallback_sw$title$textStyle$fontSize,sw$title$textStyle$fontSize)
  expect_equal(fallback_sw$graphic$elements,sw$graphic)
  f<-tempfile(fileext=".rds");Save(c,f);expect_identical(PlotOption(Open(f)),o)
 }
})

test_that("live Forest title edits transport their derived media without data", {
 d<-data.table::data.table(term=c("A","B"),estimate=c(1,2),lower=c(.5,1.5),upper=c(1.5,2.5))
 c<-Forest(d,label="term",estimate="estimate",lower="lower",upper="upper")
 sent<-list();session<-new.env(parent=emptyenv());session$input<-list()
 session$sendCustomMessage<-function(type,message)sent[[length(sent)+1L]]<<-message
 p<-Live("plot",session,chart=c)
 Update(p,TitleParams=TitleParams(text="Supplied estimates and bounds across independent observed conditions"))
 wire<-jsonlite::fromJSON(sent[[length(sent)]],simplifyVector=FALSE)$x
 expect_true(length(wire$option$media)>0L)
 expect_equal(tail(wire$option$media,1L)[[1L]]$option$title$text,PlotOption(p$chart)$title$text)
 expect_null(wire$option$series)
 expect_null(wire$option$dataset)
 expect_identical(PlotOption(p$chart)$series,PlotOption(c)$series)
})

test_that("scientific viewports have room without overriding authored height", {
 expect_null(formals(Forest)$height)
 for(family in c("Ternary","Vectors","SurfaceViews","Surface3D","Points3D","Path3D","Bar3D","Vectors3D"))expect_equal(formals(get(family))$height,640)
 d<-data.table::data.table(term=c("A","B"),estimate=c(1,2),lower=c(.5,1.5),upper=c(1.5,2.5))
 c<-Forest(d,label="term",estimate="estimate",lower="lower",upper="upper",height=520)
 expect_equal(c$display$height,520)
})

test_that("canonical generated inspector envelopes retain ownership across themes", {
 generated<-get(".vi_generated_plate",asNamespace("PlotEngine"))
 expect_true(generated(list(elements=list(list(viGeometryPlate=TRUE)))))
 expect_false(generated(list(elements=list(list(id="caller-inspector")))))
})

test_that("generated inspector observations use full foreground ink", {
 card<-get(".vi_inspector_card",asNamespace("PlotEngine"))("Supplied rows",c("id","estimate","lower","upper"),list(c("A","1","0.5","1.5")),"#88bbff","#f8fafc","#234455","#88bbff",TRUE)
 values<-Filter(function(x)!is.null(x$style$text)&&x$style$text%in%c("1","0.5","1.5"),card$children)
 expect_equal(length(values),3L)
 expect_true(all(vapply(values,function(x)identical(x$style$fill,"#f8fafc"),logical(1))))
})
