args<-commandArgs(TRUE);.libPaths(c(args[[1]],.libPaths()));out<-args[[2]]
dir.create(out,recursive=TRUE,showWarnings=FALSE)
library(VisualizationIntelligence);library(data.table)
bins<-data.table(lower=0:4,upper=1:5,count=c(4,12,18,9,3))
nodes<-data.table(id=c('root','a','b','c'),parent=c(NA,'root','root','root'),value=c(100,45,32,23),label=c('Portfolio','North','Central','South'))
network<-data.table(id=c('a','b','c','d'),label=c('Intake','Review','Decision','Archive'),x=c(0,1,2,1),y=c(0,1,0,-1))
edges<-data.table(source=c('a','b','c','a'),target=c('b','c','d','d'))
states<-data.table(t=c(1,1,2,2,2),id=c('A','B','A','B','C'),x=c(0,1,0,1,2),y=c(1,2,5,2,3))
grouped<-data.table(day=rep(1:4,3),value=c(2,5,4,8,4,6,3,9,1,3,6,7),region=rep(c('North','East','West'),each=4))
charts<-list(histogram=Histogram(bins,'lower','upper','count',height=560),
 hierarchy=Treemap(nodes,roots='root',label='label',height=560),
 network=Network(network,edges,x='x',y='y',height=560),
 evolution=Evolution(states,'x','y',time='t',keys='id',type='scatter',height=560))
for(mode in c('grid','tabs','sections'))charts[[paste0('composition_',mode)]]<-Lines(grouped,'day','value',group='region',display=mode)
charts$composition_asymmetric<-Lines(grouped,'day','value',group='region',display=list(type='grid',layout=c('North North','East West'),breakpoints=list('700'=c('North','East','West'))))
charts$composition_nested<-Display(charts$composition_tabs,charts$histogram,design='editorial')
for(nm in names(charts)) {
 if(inherits(charts[[nm]],c('vi_board','vi_tabs','vi_sections')))htmltools::save_html(charts[[nm]],file.path(out,paste0(nm,'.html')))
 else htmlwidgets::saveWidget(vi_render(charts[[nm]]),file.path(out,paste0(nm,'.html')),selfcontained=FALSE)
}
cat('Additional installed R families:',names(charts),'\n')
