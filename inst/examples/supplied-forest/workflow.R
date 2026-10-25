library(VisualizationIntelligence)
library(data.table)
forest_chart<-function(scenario="Reference"){
 all<-fread(system.file("examples","supplied-forest","effects.csv",package="VisualizationIntelligence"))
 selected<-scenario;d<-all[all$scenario==selected]
 vi_forest(d,"label","estimate","lower","upper",id="id",kind="supplied confidence interval",level=.95,
  reference=0,xlim=c(-1.1,2.5),title=paste(scenario,"supplied effects"),x_label="Supplied parameter change",
  metadata=list(source=list(id="illustrative upstream parameter results"),scenario=scenario,units="parameter change",
   note="No pooled effect, significance classification, model ranking or interval estimation by VI"))
}
