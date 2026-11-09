# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(PlotEngine)
library(data.table)
make_rectangle_chart<-function(scenario="reference",include_decision=TRUE){
 dir<-system.file("examples","rectangle-regions",package="PlotEngine")
 regions<-fread(file.path(dir,"regions.csv"));draws<-fread(file.path(dir,"draws.csv"))
 selected<-scenario;d<-regions[regions$scenario==selected];p<-draws[draws$scenario==selected]
 if(!include_decision)d<-d[d$id!="decision"]
 records<-lapply(seq_len(nrow(d)),function(i)list(id=d$id[i],kind=d$kind[i],level=if(is.na(d$level[i]))NULL else d$level[i]))
 m<-list(source=list(id="illustrative supplied parameter results"),scenario=scenario,regions=records,
  limitations="Rectangles and draws are separately supplied; no coverage estimation, membership classification or marginal-to-joint inference")
 vi_rectangle_regions(d,"x_lower","x_upper","y_lower","y_upper","id","label",p,"alpha","beta","id",
  title=paste("Supplied parameter regions -",scenario),x_label="alpha",y_label="beta",metadata=m,
  native=list(xAxis=list(min=-1.5,max=3.5),yAxis=list(min=0,max=4)))
}
