# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(PlotEngine)
library(data.table)
composition_fixture<-function()fread(system.file("examples","supplied-compositions","compositions.csv",package="PlotEngine"))
composition_chart<-function(scenario="Reference") {
 selected<-scenario;d<-composition_fixture()[scenario==selected]
 vi_ternary(d,"a","b","c",id="id",labels=c("Component A","Component B","Component C"),
  title=paste("Supplied compositions /",scenario),metadata=list(source=list(id="illustrative upstream mixture export"),scenario=scenario,
   state_kind="supplied simulation",units="fractions",limitations="Supplied fractions; no fitting, normalization, probability or uncertainty estimation."))
}
composition_values<-function(scenario="Reference",identity=21L) {
 selected<-scenario;d<-composition_fixture()[scenario==selected & id==identity]
 z<-data.table(component=c("A","B","C"),fraction=c(d$a,d$b,d$c))
 vi_bar(z,"component","fraction",title=paste("Supplied components for",identity),
  y_label="Supplied fraction",y_min=0,y_max=1,metadata=list(source=list(id="illustrative upstream mixture export"),scenario=scenario,identity=identity))
}
