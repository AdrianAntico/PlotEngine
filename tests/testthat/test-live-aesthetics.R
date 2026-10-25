aesthetic_session<-function(){s<-new.env();s$input<-list();s$ns<-identity;s$messages<-list();s$sendCustomMessage<-function(type,message)s$messages[[length(s$messages)+1L]]<-message;s}
aesthetic_packet<-function(s)jsonlite::fromJSON(tail(s$messages,1)[[1]],simplifyVector=FALSE)$x

test_that("live named mappings reuse the retained compiler and explicit clearing", {
 d<-data.table::data.table(x=1:3,y=c(1+2^-52,-1/Inf,4),id=c("a","b","c"),mass=c(1,4,9),region=c("E","W","E"),unused=1:3)
 before<-serialize(d,NULL);s<-aesthetic_session();p<-vi_proxy("plot",s,vi_scatter(d,"x","y"))
 vi_update(p,color_by="region",size_by="mass",label_by="id",tooltip_fields=c("id","mass"),size_range=c(7,29),color_scale=c("red","blue"),native=list(tooltip=list(formatter=htmlwidgets::JS("function(p){return p.name;}"))))
 x<-aesthetic_packet(s);o<-x$widget$option
 expect_length(o$visualMap,2);expect_identical(o$visualMap[[1]]$categories,list("E","W"));expect_identical(o$visualMap[[2]]$inRange$symbolSize,list(7L,29L))
 expect_identical(o$series[[1]]$encode$label,"id");expect_identical(o$series[[1]]$encode$tooltip,list("id","mass"))
 expect_identical(vapply(o$dataset$source,`[[`,0,"y"),d$y);expect_match(tail(s$messages,1)[[1]],'"y":-0',fixed=TRUE)
 expect_false("unused"%in%names(o$dataset$source));expect_match(o$tooltip$formatter,"return p.name",fixed=TRUE)
 vi_update(p,label_by=NULL,size_by=NULL,color_by=NULL,tooltip_fields=NULL)
 o<-aesthetic_packet(s)$widget$option;expect_null(o$visualMap);expect_null(o$series[[1]]$encode$label)
 expect_identical(serialize(d,NULL),before)
 expect_true(all(c("native",VisualizationIntelligence:::.vi_aesthetic_names)%in%names(formals(vi_update))))
})

test_that("new mappings compile replacement data and refuse before sending on structural errors", {
 s<-aesthetic_session();p<-vi_proxy("plot",s,vi_scatter(data.frame(x=1,y=2),"x","y"))
 vi_update(p,data=data.frame(x=2,y=4,z=9),size_by="z",size_limits=c(0,10))
 expect_identical(aesthetic_packet(s)$widget$option$visualMap[[1]]$max,10L)
 n<-length(s$messages);expect_error(vi_update(p,color_by="absent"),"absent");expect_length(s$messages,n)
 q<-vi_proxy("native",s,vi_chart(list(series=list())))
 expect_error(vi_update(q,size_by="z"),"retained data chart");expect_length(s$messages,n)
})
