# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Only literal supplied validation results; no metric or threshold computation.
library(PlotEngine)
invisible(vi_config(trust = TRUE))
library(data.table)
operating_fixture<-function(){
 d<-fread(system.file("examples","operating-points","states.csv",package="PlotEngine"))
 frames<-vi_prepare_frames(d,"threshold","result_id",scenario="model",state_kind="state_kind",
  metadata=list(source=list(id="illustrative supplied validation results"),units=c(lapply(c("false_positive_rate","true_positive_rate","precision","recall"),function(n)list(ref=vi_ref(n),unit="probability")),lapply(c("true_positive","false_negative","false_positive","true_negative"),function(n)list(ref=vi_ref(n),unit="count"))),
   limitations="No rates, precision, recall, totals, AUC, threshold choice or model ranking computed by VI"))
 contexts<-lapply(unique(d$model),function(name)d[d$model==name]);names(contexts)<-unique(d$model)
 meaning<-function(frame){m<-frame$metadata;m$operating_point<-list(model=frame$metadata$frame$key$model,
  threshold=frame$metadata$frame$key$threshold,state_kind=as.list(frame$data$state_kind),
  meaning="Exact supplied operating point; context lines are visual guides, not new threshold states.");m}
 curve<-function(frame,x,y,title){model<-frame$metadata$frame$key$model[[1]];context<-contexts[[model]]
  points<-lapply(seq_len(nrow(context)),function(i)list(context[[x]][i],context[[y]][i]))
  current<-lapply(seq_len(nrow(frame$data)),function(i)list(name=paste(model,"threshold",frame$data$threshold[i]),value=list(frame$data[[x]][i],frame$data[[y]][i])))
  vi_chart(list(animation=FALSE,title=list(text=title,subtext=paste(model,"- supplied threshold",frame$metadata$frame$key$threshold)),
   grid=list(left=65,right=25,top=95,bottom=70,containLabel=TRUE),tooltip=list(trigger="item"),legend=list(top=55),
   xAxis=list(type="value",min=0,max=1,name=if(x=="false_positive_rate")"False-positive rate" else "Recall",nameLocation="middle",nameGap=35),
   yAxis=list(type="value",min=0,max=1,name=if(y=="true_positive_rate")"True-positive rate" else "Precision",nameLocation="middle",nameGap=50,nameRotate=90),
   series=list(list(id="context",name="Supplied operating points",type="line",smooth=FALSE,showSymbol=TRUE,
    lineStyle=list(color="#94a3b8",type="dashed"),itemStyle=list(color="#64748b"),data=points),
    list(id="selected",name="Exact selected point",type="scatter",symbolSize=16,itemStyle=list(color="#2563eb"),data=current))),metadata=meaning(frame))
 }
 counts<-function(frame){model<-frame$metadata$frame$key$model[[1]];v<-if(nrow(frame$data))frame$data[1] else NULL
  cells<-if(is.null(v))list() else list(list(0L,0L,v$true_positive),list(1L,0L,v$false_negative),list(0L,1L,v$false_positive),list(1L,1L,v$true_negative))
  vi_chart(list(animation=FALSE,title=list(text="Supplied confusion counts",subtext=paste(model,"- supplied threshold",frame$metadata$frame$key$threshold)),
   grid=list(left=90,right=35,top=95,bottom=95),
   xAxis=list(type="category",data=list("Predicted positive","Predicted negative"),axisLabel=list(interval=0,rotate=20,showMinLabel=TRUE,showMaxLabel=TRUE)),
   yAxis=list(type="category",data=list("Actual positive","Actual negative"),inverse=TRUE),
   visualMap=list(min=0,max=100,dimension=2L,orient="horizontal",left="center",bottom=5,text=list("100","0"),inRange=list(color=list("#eff6ff","#1d4ed8"))),
   tooltip=list(formatter=htmlwidgets::JS("function(p){var v=p.value;return ['Actual positive','Actual negative'][v[1]]+' / '+['Predicted positive','Predicted negative'][v[0]]+': '+v[2]+' supplied observations';}")),
   series=list(list(id="supplied-counts",type="heatmap",data=cells,label=list(show=TRUE,formatter=htmlwidgets::JS("function(p){return String(p.value[2]);}")),itemStyle=list(borderColor="#ffffff",borderWidth=3)))),metadata=meaning(frame))
 }
 list(frames=frames,builders=list(roc=function(frame)curve(frame,"false_positive_rate","true_positive_rate","Supplied ROC points"),
  precision_recall=function(frame)curve(frame,"recall","precision","Supplied precision / recall"),counts=counts))
}
