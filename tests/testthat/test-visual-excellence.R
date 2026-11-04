# Retained-engine regression: explicit captured compiler calls; replacement public API tests are test-plotengine-*.R.
test_that('source-grounded line paint preserves observations and explicit intent', {
 d<-data.table::data.table(x=1:4,y=c(2,9,2,NA_real_))
 c<-.pe_family_engines$Lines(d,'x','y');o<-vi_plot_option(c)
 expect_identical(o$backgroundColor,'#100C2A')
 expect_true(o$series[[1]]$smooth);expect_false(o$series[[1]]$showSymbol)
 expect_equal(o$visualMap$dimension,1)
 expect_equal(unlist(o$visualMap$inRange$color),c('#DEEAFC','#91C1FF','#1474FF'))
 expect_equal(c$prepared$data,d)
 expect_equal(c(o$visualMap$min,o$visualMap$max),c(2,9))
 expect_true(all(c('saveAsImage','restore','dataZoom','dataView','magicType')%in%names(o$toolbox$feature)))
 themed<-vi_design_apply(c,'editorial',vi_designs())
 expect_equal(themed$prepared$data,d)
 expect_equal(vi_plot_option(themed)$visualMap$min,2)
 expect_s3_class(.pe_display_engine(.pe_display_engine(c),design='editorial'),'vi_board')
 own<-.pe_family_engines$Lines(d,'x','y',smooth=FALSE,zoom=FALSE,native=list(toolbox=list(show=FALSE),series=list(lineStyle=list(color='red',width=7))))
 oo<-vi_plot_option(own);expect_false(oo$series[[1]]$smooth)
 expect_identical(oo$series[[1]]$lineStyle$color,'red');expect_equal(oo$series[[1]]$lineStyle$width,7)
})

test_that('faceted first-call reading formatters retain exact admitted provenance', {
 d<-data.table::data.table(x=rep(1:3,2),y=c(2,8,3,4,9,5),g=rep(c('A','B'),each=3))
 expect_s3_class(.pe_family_engines$Lines(d,'x','y',group='g',display='grid'),'vi_board')
})
test_that('theme value channel refreshes with supplied updates and reopens exactly', {
 d<-data.table::data.table(x=1:3,y=c(2,8,3));c<-.pe_family_engines$Lines(d,'x','y')
 session<-new.env(parent=emptyenv());session$input<-list();session$ns<-identity
 session$sendCustomMessage<-function(type,message)invisible(NULL)
 proxy<-vi_proxy('plot',session,c)
 vi_update(proxy,data=data.table::data.table(x=1:3,y=c(12,18,13)))
 changed<-proxy$chart
 o<-vi_plot_option(changed);expect_equal(c(o$visualMap$min,o$visualMap$max),c(12,18))
 f<-tempfile(fileext='.rds');on.exit(unlink(f));vi_save(changed,f)
 expect_identical(vi_plot_option(vi_open(f)),o)
 colored<-vi_customize(c,palette='red');expect_equal(unlist(vi_plot_option(colored)$visualMap$inRange$color),'red')
})
