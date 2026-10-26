.libPaths(c("C:/Users/Bizon/Documents/AnalyticsWorkstation-evidence/VI-product-maturity-6.0/qualification/VisualizationIntelligence.Rcheck","C:/Users/Bizon/Documents/AnalyticsWorkstation-evidence/Weekly-Product-Release-4/runtime-candidate/library",.libPaths()))
library(VisualizationIntelligence);library(data.table)
d<-CJ(t=seq_len(100L),id=seq_len(500L));d[,value:=as.double(id)+t/1000]
x<-Evolution(d,"id","value",time="t",keys="id",type="scatter",interval=1000,title="Supplied preloaded states",native=list(animation=FALSE))
vi_export(x,"C:/Users/Bizon/Documents/AnalyticsWorkstation-evidence/VI-product-maturity-6.0/preloaded-main")
