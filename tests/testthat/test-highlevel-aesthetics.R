test_that("named scatter mappings use native dimensions and preserve supplied columns", {
 d<-data.table::data.table(id=c("a","b","c"),x=1:3,y=c(1+2^-52,-0,4),mass=c(1,4,9),category=c("East","West","East"),unused=11:13)
 before<-serialize(d,NULL)
 c<-vi_scatter(d,"x","y",color_by="category",size_by="mass",label_by="id",tooltip_fields=c("id","mass","y"),size_range=c(5,25),color_scale=c("red","blue"))
 o<-vi_plot_option(c);expect_length(o$visualMap,2);expect_identical(o$visualMap[[1]]$categories,list("East","West"));expect_identical(o$visualMap[[2]]$inRange$symbolSize,list(5,25))
 expect_identical(o$series[[1]]$encode$label,"id");expect_true(o$series[[1]]$label$show)
 w<-vi_widget(c);expect_identical(w$x$option$dataset$source$y,d$y);expect_true(all(c("category","mass","id")%in%names(w$x$option$dataset$source)));expect_false("unused"%in%names(w$x$option$dataset$source))
 expect_identical(serialize(d,NULL),before)
})

test_that("aesthetic scales refresh with frames and explicit native settings win", {
 d<-data.frame(x=1:2,y=c(2,4),z=c(10,20),id=c("a","b"))
 c<-vi_create(d,"x","y",type="scatter",color_by="z",size_by="z",color_limits=c(0,100),size_limits=c(0,200),label_by="id")
 o<-vi_plot_option(c);expect_equal(o$visualMap[[1]]$max,100);expect_equal(o$visualMap[[2]]$max,200)
 z<-vi_customize(c,label_by=NULL,tooltip_fields=c("z"));expect_null(vi_plot_option(z)$series[[1]]$encode$label);expect_identical(vi_plot_option(z)$series[[1]]$encode$tooltip,list("z"))
 native<-vi_scatter(d,"x","y",color_by="z",native=list(visualMap=list(id="vi-color",min=-50,max=500)))
 expect_equal(VisualizationIntelligence:::.vi_config_components(vi_plot_option(native)$visualMap)[[1]]$max,500)
 expect_error(vi_scatter(d,"x","y",size_by="missing"),"missing")
 expect_error(vi_scatter(d,"x","y",size_by="id"),"numeric")
 expect_error(vi_scatter(d,"x","y",size_by="z",size_range=c(10,2)),"size_range")
 expect_true(all(c("color_by","size_by","label_by","tooltip_fields")%in%names(formals(vi_scatter))))
})

test_that("named labels and tooltip columns compose with layers and empty frames", {
 d<-data.frame(x=1:2,a=c(2,4),b=c(4,8),label=c("one","two"))
 c<-vi_bar(d,"x","a",layers=list(vi_layer("b","line")),label_by="label",tooltip_fields=c("label","a","b"))
 o<-vi_plot_option(c);expect_true(all(vapply(o$series,function(s)identical(s$encode$tooltip,list("label","a","b")),logical(1))))
 z<-vi_scatter(d[0,],"x","a",size_by="b",color_by="a",label_by="label")
 expect_s3_class(vi_widget(z),"htmlwidget")
})


test_that("native scientific chart metadata follows the common widget and update bridge", {
 metadata<-list(source=list(id="supplied"),values=c(1+2^-52,-0));before<-serialize(metadata,NULL)
 c<-vi_chart(list(series=list(list(type="scatter",data=list(list(1,2))))),metadata=metadata)
 w<-vi_render(c);expect_identical(w$jsHooks$render[[1]]$data$values,metadata$values)
 message<-VisualizationIntelligence:::.vi_chart_message(c,FALSE,TRUE,"auto")
 expect_true(message$metadata_known);expect_identical(message$metadata$source$id,"supplied");expect_identical(serialize(metadata,NULL),before)
})


test_that("common palette settings apply to native data color scales", {
 d<-data.frame(x=1:2,y=c(2,4),category=c("a","b"))
 c<-vi_scatter(d,"x","y",color_by="category",palette=c("red","blue"))
 expect_identical(unlist(vi_plot_option(c)$visualMap[[1]]$inRange$color),c("red","blue"))
})
