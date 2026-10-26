.libPaths(c("C:/Users/Bizon/Documents/AnalyticsWorkstation-evidence/VI-product-maturity-6.0/optimized-library","C:/Users/Bizon/Documents/AnalyticsWorkstation-evidence/Weekly-Product-Release-4/runtime-candidate/library",.libPaths()))
library(VisualizationIntelligence)
e<-"C:/Users/Bizon/Documents/AnalyticsWorkstation-evidence/VI-product-maturity-6.0"
mk<-function(n)Bars(data.frame(x=1:3,y=n+0:2),"x","y",title=paste("Supplied",n),on_click=htmlwidgets::JS("function(){window.viCallbacks=(window.viCallbacks||0)+1;}"))
s<-new.env();s$input<-list();s$ns<-identity;s$sendCustomMessage<-function(type,message)NULL
p<-vi_proxy("plot",s,mk(1));invisible(mk(2))
Rprof(file.path(e,"update-profile-optimized.out"),interval=.005)
time<-system.time(for(i in 1:10)vi_update(p,chart=mk(100+i)))
Rprof(NULL)
a<-summaryRprof(file.path(e,"update-profile-optimized.out"))
jsonlite::write_json(list(elapsed_seconds=unname(time[["elapsed"]]),total=head(a$by.total,12),self=head(a$by.self,12)),file.path(e,"update-profile-optimized.json"),pretty=TRUE,auto_unbox=TRUE)
