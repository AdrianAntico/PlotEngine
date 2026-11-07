# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
test_that("existing native appearance styles complete compositions without mutating science", {
 d<-data.frame(x=c(0,1,2),y=c(-0,1.0000000000000002,3))
 for(n in names(vi_designs()$entries)){
  c<-.pe_family_engines$Lines(data=d,x="x",y="y",theme=n)
  before<-vi_plot_option(c)
  board<-.pe_display_engine(c,c,columns=2)
  html<-as.character(vi_board_html(board))
  expect_match(html,paste0("--vi-surface:",before$backgroundColor),fixed=TRUE)
  expect_equal(vi_plot_option(c),before)
  tabs<-vi_tabs(list(board,board),titles=c("Overview","Detail"))
  expect_match(as.character(vi_tabs_html(tabs)),"--vi-accent:",fixed=TRUE)
 }
})
test_that("appearance token projection rejects CSS injection and leaves native choices intact", {
 widget<-structure(list(x=list(option=list(backgroundColor="red;display:none",textStyle=list(fontFamily="x}</style>")))),class="htmlwidget")
 style<-PlotEngine:::.vi_composition_style(list(widget))
 expect_false(grepl("display:none|</style>",style))
 d<-data.frame(x=1:3,y=c(2,4,3));c<-.pe_family_engines$Lines(data=d,x="x",y="y",theme="nocturne")
 # Nocturne places the toolbox at 74. This chart also publishes a one-line
 # provenance subtitle, and that caption moves the toolbox to 81.
 expect_true(is.null(vi_plot_option(c)$title$subtext)||!nzchar(vi_plot_option(c)$title$subtext))
 expect_lte(vi_plot_option(c)$toolbox$top+vi_plot_option(c)$toolbox$itemSize,vi_plot_option(c)$grid$top)
 expect_equal(vi_plot_option(c)$toolbox$itemGap,12)
 expect_false(vi_plot_option(c)$xAxis$splitLine$show)
 c<-.pe_family_engines$Lines(data=d,x="x",y="y",theme="nocturne",native=list(toolbox=list(top=91),xAxis=list(splitLine=list(show=TRUE))))
 expect_equal(vi_plot_option(c)$toolbox$top,91)
 expect_true(vi_plot_option(c)$xAxis$splitLine$show)
})

test_that("heatmap theme preserves exact domains and native overrides without adding radial axes", {
 d<-data.frame(x=c("a","b"),y=c("u","v"),z=c(-2,1.0000000000000002))
 c<-.pe_family_engines$Heatmap(d,"x","y","z",design="aurora");o<-vi_plot_option(c)
 expect_equal(o$visualMap$min,-2);expect_equal(o$visualMap$max,1.0000000000000002,tolerance=0)
 expect_equal(tail(unlist(o$visualMap$inRange$color),1),vi_designs()$entries$aurora$settings$colors[[1]])
 c<-.pe_family_engines$Heatmap(d,"x","y","z",design="aurora",native=list(visualMap=list(inRange=list(color=c("#111111","#eeeeee")))))
 expect_equal(unname(unlist(vi_plot_option(c)$visualMap$inRange$color)),c("#111111","#eeeeee"))
 c<-.pe_family_engines$Gauge(data.frame(v=42),"v",0,100,design="aurora")
 expect_null(vi_plot_option(c)$xAxis);expect_null(vi_plot_option(c)$yAxis)
})

test_that("generated responsive branches retain curated grid appearance and native media wins", {
 d<-data.frame(x=1:3,y=c(2,4,3))
 c<-.pe_family_engines$Lines(data=d,x="x",y="y",theme="nocturne")
 for(m in vi_plot_option(c)$media)if(!is.null(m$option$yAxis)) {
  axes<-PlotEngine:::.vi_config_components(m$option$yAxis)
  for(a in axes)expect_identical(a$splitLine$lineStyle$type,"solid")
 }
 native<-list(media=list(list(query=list(maxWidth=700),option=list(yAxis=list(splitLine=list(lineStyle=list(color="#ff5500",type="dotted")))))))
 c<-.pe_family_engines$Lines(data=d,x="x",y="y",theme="nocturne",native=native)
 expect_identical(vi_plot_option(c)$media[[1]]$option$yAxis$splitLine$lineStyle$type,"dotted")
})
