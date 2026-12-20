test_that('supplied family roles preserve native values and relationships', {
 states<-data.table::data.table(state=c('A','B'),caption=c('Start','End'))
 edges<-data.table::data.table(origin=c('A','B'),destination=c('B','B'),weight=c(1.0000000000000002,-0),edge=c('ab','bb'))
 c<-Transitions(states,transitions=edges,id='state',label='caption',source='origin',target='destination',value='weight',relationship_id='edge')
 o<-PlotOption(c);s<-o$series[[1L]]
 expect_equal(s$type,'graph');expect_equal(length(s$links),2L)
 expect_identical(vapply(s$links,`[[`,0,'value'),edges$weight)
 expect_equal(s$links[[2L]]$source,s$links[[2L]]$target)
 f<-tempfile(fileext='.rds');Save(c,f);expect_equal(PlotOption(Open(f)),o)
 h<-Heatmap(data.table::data.table(x=c('A','B'),y=c('U','V'),v=c(1,2)),x='x',y='y',value='v',domain=c(-2,4))
 vm<-PlotOption(h)$visualMap;if(is.null(vm$min))vm<-vm[[1L]]
 expect_equal(vm$min,-2);expect_equal(vm$max,4)
 t<-Ternary(data.table::data.table(a=.2,b=.3,c=.5),a='a',b='b',c='c',labels=c('Alpha','Beta','Gamma'))
 expect_true(all(vapply(c('Alpha','Beta','Gamma'),function(x)grepl(x,paste(capture.output(str(PlotOption(t))),collapse=' '),fixed=TRUE),logical(1))))
 b<-Boxes(data.table::data.table(box_id='A',lo=1,q1=2,mid=3,q3=4,hi=5),label='box_id',id='box_id',lower='lo',q1='q1',median='mid',q3='q3',upper='hi',outliers=data.table::data.table(box_id='A',oid='o1',value=8),outlier_id='box_id')
 expect_equal(length(PlotOption(b)$series),2L)
})

test_that('network roles map explicit columns without changing supplied weights', {
 nodes<-data.table::data.table(entity=c('A','B'),caption=c('Alpha','Beta'))
 edges<-data.table::data.table(origin='A',destination='B',weight=1.0000000000000002,edge='ab')
 c<-Network(nodes,relationships=edges,id='entity',label='caption',source='origin',target='destination',value='weight',relationship_id='edge')
 s<-PlotOption(c)$series[[1L]];expect_equal(s$type,'graph')
 expect_equal(vapply(s$data,`[[`,'','name'),nodes$caption)
 expect_identical(s$links[[1L]]$value,edges$weight[[1L]])
 expect_true(nzchar(s$links[[1L]]$viKey))
 f<-tempfile(fileext='.rds');Save(c,f);expect_equal(PlotOption(Open(f)),PlotOption(c))
})


test_that('supplied SurfaceViews registries and native Scene graph layouts are public', {
 d<-data.table::data.table(x=c(0,1,0,1),y=c(0,0,1,1),z=c(-0,1.0000000000000002,3,4))
 c<-SurfaceViews(d,x='x',y='y',z='z',x_values=c(0,1),y_values=c(0,1),domain=c(-2,5))
 opts<-lapply(c$panels,function(p)PlotOption(p$widget))
 expect_equal(vapply(opts,function(o)o$series[[1]]$type,character(1)),c('heatmap','line','line'))
 vm<-.vi_config_components(opts[[1]]$visualMap)[[1]];expect_equal(vm$min,-2);expect_equal(vm$max,5)
 f<-tempfile(fileext='.rds');Save(c,f);expect_equal(PlotOption(Open(f)),PlotOption(c))
 nodes<-data.table::data.table(id=c('A','B'),label=c('Alpha','Beta'))
 edges<-data.table::data.table(source='A',target='B')
 scene<-Scene(nodes,relationships=edges,layout='force',SeriesParams=SeriesParams(roam=TRUE))
 expect_equal(PlotOption(scene)$series[[1]]$type,'graph');expect_equal(PlotOption(scene)$series[[1]]$layout,'force')
 expect_true(PlotOption(scene)$series[[1]]$roam)
})


test_that('inapplicable common configuration refuses while mixed shared styles work', {
 d<-data.table::data.table(x=c(1,2),y=c(2,3))
 line<-Lines(d,x='x',y='y');points<-Points(d,x='x',y='y')
 expect_error(Update(line,SeriesParams=SeriesParams(roam=TRUE)),'not applicable')
 board<-Display(list(line,points));edited<-Update(board,LineStyleParams=LineStyleParams(width=8))
 opts<-PlotOption(edited)
 expect_equal(opts[[1]]$series[[1]]$lineStyle$width,8)
 expect_equal(opts[[2]]$series,PlotOption(points)$series)
 expect_error(Update(board,SeriesParams=SeriesParams(roam=TRUE)),'not applicable')
})


test_that('generated Forest media restores its inspector space and keeps native overrides', {
 d<-data.table::data.table(term=c('A','B'),estimate=c(1,2),lower=c(.5,1.5),upper=c(1.5,2.5))
 for(theme in c('nocturne','editorial')) {
  c<-Forest(d,label='term',estimate='estimate',lower='lower',upper='upper',theme=theme)
  o<-PlotOption(c);fallback<-Filter(function(m)is.null(m$query)||!length(m$query),o$media)
  expect_length(fallback,1L);expect_identical(fallback[[1]]$option$grid$right,o$grid$right)
  expect_identical(fallback[[1]]$option$graphic$elements,o$graphic)
  expect_identical(o$graphic[[1L]]$id,'pe:forest-supplied-rows')
  expect_false(o$graphic[[1L]]$ignore)
  compact<-Filter(function(m)identical(m$query$maxWidth,980),o$media)[[1L]]$option
  group<-compact$graphic$elements[[1L]]
  expect_identical(group$id,'pe:forest-supplied-rows');expect_false(group$ignore)
  expect_identical(group$top,'auto');expect_identical(group$bottom,14)
  expect_identical(group$children[[1L]]$shape$width,330L)
  expect_gt(compact$grid$bottom,group$children[[1L]]$shape$height)
  expect_identical(fallback[[1L]]$option$graphic$elements[[1L]]$bottom,'auto')
  edited<-Update(c,GridParams=GridParams(right=72));eo<-PlotOption(edited)
  expect_identical(eo$grid$right,72)
  expect_true(all(vapply(eo$media,function(m)identical(m$option$grid$right,72),logical(1))))
  saved<-tempfile(fileext='.rds');Save(edited,saved)
  expect_identical(PlotOption(Open(saved))$media,eo$media)
  direct<-Update(c,MediaParams=MediaParams(QueryParams=QueryParams(maxWidth=500),OptionParams=OptionParams(GridParams=GridParams(right=9))))
  expect_identical(PlotOption(Update(direct,GridParams=GridParams(right=72)))$media,PlotOption(direct)$media)
  estimates<-Filter(function(s)identical(s$id,'supplied-effect-estimates'),o$series)[[1]]$data
  expect_identical(vapply(estimates,`[[`,0,'viEstimate'),d$estimate)
  expect_identical(vapply(estimates,`[[`,0,'viLower'),d$lower)
  expect_identical(vapply(estimates,`[[`,0,'viUpper'),d$upper)
 }
})


test_that('grouped public measures retain caller-selected native axes in supplied order', {
 d<-data.table::data.table(x=c(1,2,1,2),g=c('A','A','B','B'),a=c(-0,1.0000000000000002,3,4),b=c(10,20,30,40))
 for(family in list(Lines,Bars,Areas,Points))for(indices in list(c(1L,0L),c(2L,0L))) {
  c<-family(d,x='x',y=c('a','b'),group='g',y_axis=indices)
  o<-PlotOption(c)
  expect_equal(vapply(o$series,`[[`,0L,'yAxisIndex'),rep(indices,each=2L))
  expect_length(o$yAxis,max(indices)+1L)
  values<-unlist(lapply(o$series,function(s)lapply(s$data,`[[`,2L)),use.names=FALSE)
  expect_identical(writeBin(as.double(values),raw(),size=8),writeBin(c(d$a,d$b),raw(),size=8))
  edited<-Update(c,ItemStyleParams=ItemStyleParams(opacity=.7))
  expect_identical(lapply(PlotOption(edited)$series,`[[`,'data'),lapply(o$series,`[[`,'data'))
  saved<-tempfile(fileext='.rds');Save(edited,saved)
  expect_identical(PlotOption(Open(saved)),PlotOption(edited))
 }
 expect_error(Lines(d,x='x',y='a',group='g',y_axis=10000L),'bound|axis')
})


test_that('live Forest grid style sends derived media without observations', {
 d<-data.table::data.table(term=c('A','B'),estimate=c(1,2),lower=c(.5,1.5),upper=c(1.5,2.5))
 c<-Forest(d,label='term',estimate='estimate',lower='lower',upper='upper')
 session<-new.env();session$input<-list();session$ns<-identity;session$sendCustomMessage<-function(type,message)session$wire<-message
 proxy<-Live('chart',session,chart=c)
 Update(proxy,GridParams=GridParams(right=72))
 wire<-jsonlite::fromJSON(session$wire,simplifyVector=FALSE)$x
 expect_identical(wire$op,'patch')
 expect_false(any(c('series','dataset')%in%names(wire$option)))
 expect_true(all(vapply(wire$option$media,function(m)identical(m$option$grid$right,72L),logical(1))))
 expect_identical(PlotOption(proxy$chart)$series,PlotOption(c)$series)
})


test_that('caller media replaces the generated option collection and survives reopening', {
 d<-data.table::data.table(term=c('A','B'),estimate=c(1,2),lower=c(.5,1.5),upper=c(1.5,2.5))
 c<-Forest(d,label='term',estimate='estimate',lower='lower',upper='upper')
 units<-list(MediaParams(QueryParams=QueryParams(maxWidth=600),OptionParams=OptionParams(GridParams=GridParams(right=18))),MediaParams(OptionParams=OptionParams(GridParams=GridParams(right=500))))
 edited<-Update(c,MediaParams=MediaParams(ComponentsParams=ComponentsParams(units[[1]],units[[2]])));o<-PlotOption(edited)
 expect_identical(o$media,lapply(units,.pe_native))
 strip<-function(items)lapply(items,function(s){s$viHeaderAuto<-NULL;s})
 expect_identical(strip(o$series),strip(PlotOption(c)$series))
 expect_true(all(vapply(o$series,function(s)identical(s$viHeaderAuto,FALSE),logical(1))))
 file<-tempfile(fileext='.rds');Save(edited,file)
 expect_identical(PlotOption(Open(file))$media,o$media)
 expect_error(Update(c,replaceMerge='media'),'native component')
})

test_that("GL host width is separate from line stroke width", {
 d<-data.table::data.table(x=c(-0,1.0000000000000002),y=c(0,1),z=c(1,2),path=c("p","p"),step=c(1,2),xend=c(1,2),yend=c(1,2),zend=c(2,3))
 path<-Path3D(d,x="x",y="y",z="z",path="path",order="step",width="90%",height=520,LineStyleParams=LineStyleParams(width=4))
 vectors<-Vectors3D(d,x="x",y="y",z="z",xend="xend",yend="yend",zend="zend",width="90%",height=520,LineStyleParams=LineStyleParams(width=4))
 for(chart in list(path,vectors)) {
  expect_identical(chart$display$width,"90%")
  expect_identical(chart$display$height,520)
  expect_equal(PlotOption(chart)$series[[1L]]$lineStyle$width,4)
  f<-tempfile(fileext=".rds");Save(chart,f);expect_identical(PlotOption(Open(f)),PlotOption(chart))
 }
 expect_identical(PlotOption(path)$series[[1L]]$data[[1L]][[1L]],-0)
 expect_identical(PlotOption(path)$series[[1L]]$data[[2L]][[1L]],1.0000000000000002)
})

test_that("Bar3D supplies the same bounded spatial display box as other GL families", {
 d<-data.table::data.table(x=c(0,1,2),y=c(0,1,0),z=c(1,6,2))
 c<-Bar3D(d,x="x",y="y",z="z")
 box<-get(".vi_spatial_box",asNamespace("PlotEngine"))(d$x,d$y,d$z)
 expect_identical(PlotOption(c)$grid3D[names(box)],box)
 explicit<-Bar3D(d,x="x",y="y",z="z",Grid3DParams=Grid3DParams(boxWidth=96,boxHeight=110))
 expect_equal(PlotOption(explicit)$grid3D$boxWidth,96)
 expect_equal(PlotOption(explicit)$grid3D$boxHeight,110)
 expect_identical(PlotOption(explicit)$series,PlotOption(c)$series)
})


test_that('live Forest themes recolor row ink without changing observations or identities', {
 d<-data.table::data.table(term=c('A','B'),estimate=c(-0,1.0000000000000002),lower=c(-.5,.8),upper=c(.5,1.7))
 c<-Forest(d,label='term',estimate='estimate',lower='lower',upper='upper',theme='nocturne')
 session<-new.env();session$input<-list();session$ns<-identity;session$sendCustomMessage<-function(type,message)session$wire<-message
 proxy<-Live('chart',session,chart=c);Update(proxy,theme='editorial')
 wire<-jsonlite::fromJSON(session$wire,simplifyVector=FALSE)$x
 expect_identical(wire$op,'patch');expect_null(wire$option$dataset)
 expect_true(any(vapply(wire$option$series,function(s)!is.null(s$data),logical(1))))
 before<-PlotOption(c);after<-PlotOption(proxy$chart)
 for(i in seq_along(before$series))for(j in seq_along(before$series[[i]]$data)) {
  a<-before$series[[i]]$data[[j]];b<-after$series[[i]]$data[[j]]
  a$lineStyle<-a$itemStyle<-NULL;b$lineStyle<-b$itemStyle<-NULL
  expect_identical(a,b)
 }
 patch<-get('.pe_theme_presentation',asNamespace('PlotEngine'))
 bad<-after;bad$series[[1L]]$data[[1L]]$viEstimate<-99
 expect_error(patch(before,bad),'cannot replace admitted data')
 bad<-after;bad$series[[1L]]$data[[1L]]$coords[[1L]][[1L]]<-99
 expect_error(patch(before,bad),'cannot replace admitted data')
 bad<-after;bad$series[[1L]]$data[[1L]]$label<-'changed scientific observation label'
 expect_error(patch(before,bad),'cannot replace admitted data')
 bad<-after;bad$series[[1L]]$data[[1L]]$lineStyle<-list(observedValue=99)
 expect_error(patch(before,bad),'cannot replace admitted data')
})


test_that('the native navigator reserves distinct bottom name and legend rows', {
 room<-get('.vi_nav_room',asNamespace('PlotEngine'))
 o<-list(grid=list(bottom=96),xAxis=list(list(type='category',name='Month',nameLocation='middle')),legend=list(show=TRUE,top='auto',bottom=50),dataZoom=list(list(type='slider',filterMode='none',xAxisIndex=0L)),media=list(list(query=list(maxWidth=700),option=list(grid=list(bottom=96)))))
 got<-room(o);expect_equal(got$grid$bottom,96);expect_equal(got$media[[1L]]$option$grid$bottom,96)
 expect_equal(room(o,list(grid=list(bottom=88)))$grid$bottom,96)
 o$legend$show<-FALSE;expect_equal(room(o)$grid$bottom,96)
})


test_that('curated generated grid defaults do not impersonate authored native insets', {
 d<-data.table::data.table(Month=month.abb[1:6],Observed=c(24,32,28,41,49,58),Comparison=c(27,30,36,39,47,52))
 c<-Lines(d,x='Month',y=c('Observed','Comparison'),theme='studio')
 expect_equal(PlotOption(c)$grid$bottom,80)
 locked<-Lines(d,x='Month',y=c('Observed','Comparison'),theme='studio',GridParams=GridParams(bottom=88))
 expect_equal(PlotOption(locked)$grid$bottom,88)
 expect_identical(PlotOption(locked)$dataset,PlotOption(c)$dataset)
 f<-tempfile(fileext='.rds');Save(c,f);expect_identical(PlotOption(Open(f)),PlotOption(c))
})


test_that('generated vertical unit context wraps without dropping scientific words', {
 d<-data.table::data.table(Month=month.abb[1:6],Revenue=c(24,32,28,41,49,58),Forecast=c(27,30,36,39,47,52))
 c<-Lines(d,x='Month',y=c('Revenue','Forecast'),theme='nocturne')
 o<-PlotOption(c);axis<-get('.vi_config_components',asNamespace('PlotEngine'))(o$yAxis)[[1L]]
 expect_false(grepl('unit unspecified',axis$name,fixed=TRUE))
 expect_match(axis$name,'Revenue',fixed=TRUE)
 expect_match(axis$name,'Forecast',fixed=TRUE)
 own<-Lines(d,x='Month',y=c('Revenue','Forecast'),theme='nocturne',AxisParams=AxisParams(axis = "y", name = 'Author exact (unit unspecified)'))
 expect_identical(get('.vi_config_components',asNamespace('PlotEngine'))(PlotOption(own)$yAxis)[[1L]]$name,'Author exact (unit unspecified)')
 expect_identical(PlotOption(own)$dataset,o$dataset)
})
