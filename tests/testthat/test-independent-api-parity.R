# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
test_that("design-based public constructors accept the additive theme alias", {
  scope<-c("Forest","Ternary","Surface3D","Candles","Funnel","Gauge","Diagnostics","Boxes","Scene","Parallel","Transitions","Evolution","Display","Pie","Treemap","Sunburst","Histogram","SurfaceViews","Vectors","Sankey","Network")
  for(name in scope)expect_true("theme"%in%names(formals(get(name))),info=name)
  d<-data.table::data.table(label=c("A","B"),estimate=c(1,2),lo=c(.5,1.5),hi=c(1.5,2.5))
  design<-.pe_family_engines$Forest(d,"label","estimate","lo","hi",design="copper")
  theme<-.pe_family_engines$Forest(d,"label","estimate","lo","hi",theme="copper")
  expect_identical(theme$option,design$option)
  expect_identical(theme$metadata,design$metadata)
  expect_error(.pe_family_engines$Forest(d,"label","estimate","lo","hi",design="ink",theme="copper"),"supply theme or design")
  changed<-vi_customize(theme,title="Retained title",theme="studio")
  expect_identical(changed$option$title$text,"Retained title")
  expect_identical(changed$metadata,theme$metadata)
  # Theme-generated ink may change item objects, never supplied coordinates.
  scientific<-function(x)lapply(x$option$series,function(s)lapply(s$data,function(p)p[intersect(names(p),c("id","name","viEstimate","viLower","viUpper","viIdentity","value","coords"))]))
  expect_identical(scientific(changed),scientific(theme))
  path<-tempfile(fileext=".rds");vi_save(changed,path)
  reopened<-vi_open(path)
  expect_identical(reopened$option,changed$option)
  expect_identical(reopened$metadata,changed$metadata)
})

test_that("Sankey endpoint aliases preserve supplied flows and refuse ambiguity", {
  edges<-data.table::data.table(from=c("a","b"),to=c("b","c"),weight=c(1.0000000000000002,2))
  old<-.pe_family_engines$Sankey(edges,source="from",target="to",value="weight",design="ink")
  new<-.pe_family_engines$Sankey(data=edges,from="from",to="to",value="weight",theme="ink")
  expect_identical(new$option,old$option)
  expect_identical(new$metadata,old$metadata)
  expect_error(.pe_family_engines$Sankey(edges,source="from",from="from",to="to",value="weight"),"supply source or from")
  expect_error(.pe_family_engines$Sankey(edges,from="from",target="to",to="to",value="weight"),"supply target or to")
})


test_that("public specification roles never partially match presentation arguments", {
  spec<-vi_spec("Bars",data="supplied",mapping=list(XVar="x",YVar="y"),args=list(x_label="Category",y_label="Value"))
  d<-data.table::data.table(x=c("A","B"),y=c(-0,1.0000000000000002))
  chart<-vi_spec_render(spec,list(supplied=d),render=FALSE)
  expect_identical(chart$prepared$data,d)
  expect_identical(vi_plot_option(chart)$xAxis$name,"Category")
  expect_identical(vi_plot_option(chart)$yAxis$name,"Value")
  expect_error(vi_spec("Bars",data="supplied",mapping=list(XVar="x",x="other",YVar="y")),"supply each data/x/y role once")
  expect_error(vi_spec("Bars",data="supplied",args=list(x_label="Category",y_label="Value")),"SPEC_MAPPING")
})
