# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

library(PlotEngine)
library(data.table)
diagnostic_views<-function(model="A",link="supplied-diagnostics") {
 all<-fread(system.file("examples","supplied-diagnostics","coordinates.csv",package="PlotEngine"))
 selected<-model;input<-all[all$model==selected]
 if(!nrow(input))stop("Select one supplied model",call.=FALSE)
 definitions<-list(residuals=list(title="Supplied residuals",x="Supplied fitted value",y="Supplied residual",bounds=c(8,25,-1.8,1.5)),
 qq=list(title="Supplied quantile comparison",x="Supplied reference quantile",y="Supplied residual quantile",bounds=c(-1.8,1.8,-1.8,1.5)),
 scale=list(title="Supplied scale-location coordinates",x="Supplied fitted value",y="Supplied scale diagnostic",bounds=c(8,25,0,1.4)),
 influence=list(title="Supplied influence coordinates",x="Supplied leverage",y="Supplied influence measure",bounds=c(0,.35,0,.45)))
 out<-lapply(names(definitions),function(view){
  key<-view;part<-input[input$view==key];spec<-definitions[[view]];b<-spec$bounds
  chart<-vi_scatter(part,"x","y",symbol_size=12,title=spec$title,x_label=spec$x,y_label=spec$y,x_min=b[1],x_max=b[2],y_min=b[3],y_max=b[4],
   label_by="label",tooltip_fields=c("observation","x","y"),legend="none",controls=vi_controls(group=link,connect=FALSE),
   metadata=list(source=list(id="illustrative upstream model diagnostics"),model=model,diagnostic=view,
    supplied_observations=part$observation,
    limitations="Every diagnostic coordinate is supplied. VI computes no residuals, quantiles, transformations, leverage, influence, model scores or outlier classifications. Missing supplied diagnostics remain absent."))
  vi_selection(chart,"observation")
 });names(out)<-names(definitions);out
}
