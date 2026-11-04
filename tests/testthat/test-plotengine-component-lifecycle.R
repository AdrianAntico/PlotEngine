test_that('clear replace and reintroduce native components preserve scientific tables', {
 d<-data.table::data.table(x=c('A','B'),a=c(1.0000000000000002,-0),b=c(3,4))
 c<-Lines(d,x='x',y=c('a','b'),LegendStyle=list(LegendStyle(id='first',data='a'),LegendStyle(id='second',data='b',orient='vertical')))
 before<-PlotOption(c)
 cleared<-Update(c,LegendStyle=NULL);expect_equal(PlotOption(cleared)$legend,list())
 expect_identical(cleared$prepared$data,c$prepared$data)
 expect_equal(PlotOption(cleared)$series,before$series)
 replaced<-Update(c,LegendStyle=list(LegendStyle(id='second',right=12)),replaceMerge='legend')
 expect_equal(length(PlotOption(replaced)$legend),1L)
 expect_equal(PlotOption(replaced)$legend[[1L]]$id,'second')
 expect_equal(PlotOption(replaced)$legend[[1L]]$orient,'vertical')
 restored<-Update(cleared,LegendStyle=LegendStyle(id='new',show=TRUE))
 expect_equal(.vi_config_components(PlotOption(restored)$legend)[[1L]]$id,'new')
 for(chart in list(cleared,replaced,restored)) {f<-tempfile(fileext='.rds');Save(chart,f);expect_equal(PlotOption(Open(f)),PlotOption(chart))}
 expect_error(Update(c,replaceMerge='notAComponent'),'canonical native')
 expect_error(Update(c,TitleStyle=NULL),'source context')
})


test_that('plain World component updates keep retained and widget references current', {
 d<-data.table::data.table(t=c(0,0,1,1),id=c('a','b','a','b'),x=c('A','B','A','B'),y=c(-0,1.0000000000000002,2,3))
 w<-World(d,list(Lines(d[t==0],x='x',y='y'),Points(d[t==0],x='x',y='y')),time='t',keys='id')
 before<-w$panels[[2L]]
 edited<-Update(w,view=1L,LegendStyle=NULL,AxisStyle=AxisStyle(axis='y',min=-1,max=4))
 option<-PlotOption(edited)[[1L]]
 expect_length(option$legend,0L)
 axis<-.vi_config_components(option$yAxis)[[1L]];expect_equal(axis$min,-1);expect_equal(axis$max,4)
 expect_identical(edited$panels[[2L]],before)
 expect_identical(PlotOption(edited$panels[[1L]]$chart),PlotOption(edited$panels[[1L]]$widget))
 restored<-Update(edited,view=1L,LegendStyle=LegendStyle(id='restored',show=TRUE))
 expect_equal(.vi_config_components(PlotOption(restored)[[1L]]$legend)[[1L]]$id,'restored')
 axis<-.vi_config_components(PlotOption(restored)[[1L]]$yAxis)[[1L]];expect_equal(axis$min,-1)
 f<-tempfile(fileext='.rds');Save(restored,f);opened<-Open(f)
 expect_equal(PlotOption(opened),PlotOption(restored))
 expect_identical(opened$panels[[2L]]$chart$x$option$dataset$source,restored$panels[[2L]]$chart$x$option$dataset$source)
})


test_that('Live on a materialized World uses sparse frame style without duplicating supplied states', {
 d<-data.table::data.table(t=c(0,0,1,1),id=c('a','b','a','b'),x=c('A','B','A','B'),y=c(-0,1.0000000000000002,2,3))
 w<-World(d,list(Lines(d[t==0],x='x',y='y')),time='t',keys='id')
 player<-w$panels[[1L]]$widget
 session<-new.env();session$input<-list();session$ns<-identity;session$sendCustomMessage<-function(type,message)session$wire<-message
 proxy<-Live('chart',session,chart=player)
 expect_null(proxy$frame_source)
 initial_wire<-player$jsHooks$render[[.vi_evolution_hook(player)]]$data$wire
 Update(proxy,LegendStyle=NULL,AxisStyle=AxisStyle(axis='y',min=-1,max=4))
 message<-jsonlite::fromJSON(session$wire,simplifyVector=FALSE)$x
 expect_identical(message$op,'frame_style')
 expect_identical(message$collection,proxy$frame_collection)
 expect_false(any(c('widget','spec','dataset')%in%names(message)))
 expect_identical(proxy$frame_widget$jsHooks$render[[.vi_evolution_hook(proxy$frame_widget)]]$data$wire,initial_wire)
 expect_identical(proxy$frame_style_pending_sequence,proxy$sequence)
 expect_null(proxy$frame_source)
 expect_error(Update(proxy,LegendStyle=LegendStyle(show=TRUE)),'UPDATE_FRAME_CONTEXT')
})

test_that('live empty OptionManager collections refuse before transport', {
 c<-Lines(data.table::data.table(x=c('A','B'),y=c(1,2)),x='x',y='y')
 session<-new.env();session$input<-list();session$ns<-identity
 session$sendCustomMessage<-function(...)stop('must refuse before transport')
 proxy<-Live('chart',session,chart=c);before<-proxy$sequence
 expect_error(Update(proxy,MediaUnitStyle=NULL),'UPDATE_OPTION_COLLECTION')
 expect_error(Update(proxy,MediaUnitStyle=list()),'UPDATE_OPTION_COLLECTION')
 expect_error(Update(proxy,options=NULL),'UPDATE_OPTION_COLLECTION')
 expect_error(Update(proxy,options=list()),'UPDATE_OPTION_COLLECTION')
 expect_identical(proxy$sequence,before)
 expect_length(PlotOption(Update(c,MediaUnitStyle=list()))$media,0L)
})
