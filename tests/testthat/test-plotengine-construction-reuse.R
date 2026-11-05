test_that("current typed construction reuses only a matching presentation", {
 ns<-asNamespace("PlotEngine");env<-get(".vi_cfg_env",ns)
 old<-env$force_resolve;on.exit({env$force_resolve<-old},add=TRUE)
 mk<-function(v,labels=c("a","b","c"),theme="nocturne")
  Bars(data.table::data.table(x=labels,y=v),x="x",y="y",theme=theme,
       TitleStyle=TitleStyle(text=paste("revision",v[[1L]])))
 for(v in list(c(1,1.5,1+1/3),c(1001,1001.5,1001+1/3),c(-0,1.0000000000000002,2),c(1e9,2e9,NA_real_))) {
  env$force_resolve<-FALSE;fast<-mk(v)
  env$force_resolve<-TRUE;full<-mk(v)
  expect_identical(PlotOption(fast),PlotOption(full))
  expect_identical(fast$prepared$data,full$prepared$data)
  expect_identical(fast$prepared$metadata,full$prepared$metadata)
  expect_identical(fast$specification,full$specification)
 }
 env$force_resolve<-FALSE
 a<-mk(c(3,4,5));b<-mk(c(4,5,6),c("different","labels","now"))
 env$force_resolve<-TRUE;full<-mk(c(4,5,6),c("different","labels","now"))
 expect_identical(PlotOption(b),PlotOption(full))
 expect_identical(a$prepared$data$y,c(3,4,5))
 env$force_resolve<-FALSE
 input<-data.table::data.table(x=c("a","b","c"),y=c(6,7,8))
 kept<-Bars(input,x="x",y="y");input[1,y:=999]
 expect_identical(kept$prepared$data$y,c(6,7,8))
 expect_error(Bars(data.table::data.table(x="a",y="invalid"),x="x",y="y"))
})

test_that("repeated native intent changes cannot cancel the option revision", {
 fingerprint<-get(".vi_cfg_fingerprint",asNamespace("PlotEngine"))
 a<-list(native=list(title=list(text="rev 1001")),base=list(title=list(text="rev 1001")))
 b<-list(native=list(title=list(text="rev 1002")),base=list(title=list(text="rev 1002")))
 expect_false(identical(fingerprint(a),fingerprint(b)))
 for(i in 1001:1004) {
  c<-Bars(data.table::data.table(x=c("a","b","c"),y=c(i,i+.5,i+1/3)),x="x",y="y",TitleStyle=TitleStyle(text=paste("rev",i)))
  expect_identical(PlotOption(c)$title$text,paste("rev",i))
  expect_identical(c$prepared$data$y,c(i,i+.5,i+1/3))
 }
})

test_that("query arrays do not force scalar title edits through a full compiler", {
 env<-get(".vi_cfg_env",asNamespace("PlotEngine"));old<-env$force_resolve
 on.exit({env$force_resolve<-old},add=TRUE)
 mk<-function(i)Bars(data.table::data.table(x=c("a","b","c"),y=c(i,i+.5,i+1/3)),x="x",y="y",TitleStyle=TitleStyle(text=paste("rev",i)))
 env$force_resolve<-FALSE;invisible(mk(1001));fast<-mk(1002)
 env$force_resolve<-TRUE;full<-mk(1002)
 expect_identical(PlotOption(fast),PlotOption(full))
 expect_identical(fast$specification,full$specification)
 f<-tempfile(fileext=".rds");Save(fast,f)
 expect_identical(PlotOption(Open(f)),PlotOption(full))
})

test_that("literal title replacement keeps native null, arrays and other intent", {
 merge<-get(".pe_typed_merge",asNamespace("PlotEngine"))
 base<-list(title=list(text="old",textStyle=list(fontSize=28)),series=list(list(type="line",id="x")))
 expected<-base;expected$title$text<-"new"
 expect_identical(merge(base,list(title=list(text="new"))),expected)
 expected$title["text"]<-list(NULL)
 expect_identical(merge(base,list(title=list(text=NULL))),expected)
 many<-base;many$title<-list(list(id="first",text="a"),list(id="second",text="b"))
 edited<-merge(many,list(title=list(id="second",text="new")))
 expect_identical(edited$title[[1L]]$text,"a")
 expect_identical(edited$title[[2L]]$text,"new")
})

test_that("constructor reuse is limited to literal title changes", {
 key<-get(".pe_construction_key",asNamespace("PlotEngine"))
 t<-TitleStyle(text="literal")
 values<-list(data=data.table::data.table(x="a",y=1),x="x",y="y",TitleStyle=t)
 expect_false(is.null(key("Bars",values)))
 values$TitleStyle$text<-htmlwidgets::JS("function(){return 1;}")
 expect_null(key("Bars",values))
 values$TitleStyle$text<-list("not a title")
 expect_null(key("Bars",values))
})
