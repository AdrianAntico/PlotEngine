# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Runnable VI-only experiments, not a new experience-profile API.
library(PlotEngine)
args<-commandArgs(TRUE);out<-args[[1]];fixtures<-args[[2]]
dir.create(out,recursive=TRUE,showWarnings=FALSE)
read<-function(name)jsonlite::fromJSON(file.path(fixtures,paste0(name,'.json')))
d<-lapply(c('small','large','sparse','medium','dense','area','scatter','density','heat','nodes','links','spatial','phase'),read)
names(d)<-c('small','large','sparse','medium','dense','area','scatter','density','heat','nodes','links','spatial','phase')
factories<-list(
 'categorical-small'=function()Bars(data=d$small,x='x',y='y'),
 'categorical-large'=function()Bars(data=d$large,x='x',y='y'),
 'sparse-line'=function()Lines(data=d$sparse,x='x',y=c('y','plan')),
 'medium-line'=function()Lines(data=d$medium,x='x',y=c('y','plan')),
 'dense-line'=function()Lines(data=d$dense,x='x',y=c('y','plan')),
 'area'=function()Areas(data=d$area,x='x',y=c('y','plan')),
 'scatter'=function()Points(data=d$scatter,x='x',y='y'),
 'distribution'=function()Lines(data=d$density,x='x',y='y'),
 'heatmap'=function()Heatmap(d$heat,'x','y','z'),
 'mixed'=function()Bars(data=d$sparse,x='x',y='y',layers=list(vi_layer('plan',type='line',name='Supplied plan'))),
 'network'=function()Network(d$nodes,d$links,x='px',y='py'),
 'flow'=function()Sankey(d$links,value='weight'),
 'scientific-3d'=function()vi_points_3d(d$spatial,'x','y','z'),
 'linked'=function()vi_board(list(vi_selection(Points(data=d$scatter,x='x',y='y'),keys='id'),vi_selection(Bars(data=d$scatter,x='id',y='y'),keys='id')),columns=2,link='comparison-link',link_mode='selection'),
 'world'=function()vi_world(d$phase,Points(data=d$phase,x='real',y='imag',group='frequency',native=list(xAxis=list(min=-1.2,max=1.2),yAxis=list(min=-1.2,max=1.2))),time='shift',keys='frequency',scenario='direction',height=520)
)
records<-list()
for(family in names(factories))for(mode in c('minimal','loaded','adaptive')){
 if(length(args)>2L&&!family%in%strsplit(args[[3]],',',fixed=TRUE)[[1]])next
 started<-proc.time()[[3]];c<-factories[[family]]()
 if(mode=='minimal')c<-vi_customize(vi_design_apply(c,vi_design(style='minimal',interaction='quiet',labels='none')),legend='none',native=list(media=vi_clear(),tooltip=list(show=FALSE),toolbox=list(show=FALSE)))
 if(mode=='loaded') {
  c<-vi_customize(c,labels=TRUE,native=list(media=vi_clear(),tooltip=list(show=TRUE,confine=TRUE,axisPointer=list(type='cross')),toolbox=list(show=TRUE,right=20,top=18,feature=list(saveAsImage=list(title='Save image'),dataView=list(readOnly=TRUE,title='View supplied data')))))
  if(family=='scientific-3d')c<-vi_customize(c,native=list(toolbox=list(feature=list(saveAsImage=list(show=FALSE)))))
  if(family%in%c('categorical-small','categorical-large','sparse-line','medium-line','dense-line','area','scatter','distribution','mixed'))c<-vi_customize(c,zoom=TRUE,native=list(grid=list(bottom=110),legend=list(bottom=55,top='auto'),toolbox=list(feature=list(dataZoom=list(yAxisIndex='none')))))
 }
 if(family=='world'&&mode=='minimal')c<-vi_evolution(c,show_controls=FALSE)
 if(inherits(c,c('vi_visualization','vi_chart'))&&!inherits(c,c('vi_board','vi_tabs','vi_sections')))c<-vi_render(c,width='100%',height=520)
 key<-paste(family,mode,sep='-');archive<-file.path(out,paste0(key,'.rds'));vi_save(c,archive);r<-vi_open(archive);vi_export(r,file.path(out,key))
 records[[length(records)+1L]]<-list(family=family,strategy=mode,file=paste0(key,'/'),build_save_open_export_seconds=proc.time()[[3]]-started)
 jsonlite::write_json(records,file.path(out,'BUILD.json'),auto_unbox=TRUE,digits=17,pretty=TRUE)
 cat(family,mode,'\n');flush.console()
}
