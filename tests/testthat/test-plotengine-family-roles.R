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
 scene<-Scene(nodes,relationships=edges,layout='force',roam=TRUE)
 expect_equal(PlotOption(scene)$series[[1]]$type,'graph');expect_equal(PlotOption(scene)$series[[1]]$layout,'force')
 expect_true(PlotOption(scene)$series[[1]]$roam)
})


test_that('inapplicable common configuration refuses while mixed shared styles work', {
 d<-data.table::data.table(x=c(1,2),y=c(2,3))
 line<-Lines(d,x='x',y='y');points<-Points(d,x='x',y='y')
 expect_error(Update(line,roam=TRUE),'not applicable')
 board<-Display(list(line,points));edited<-Update(board,LineStyle=LineStyle(width=8))
 opts<-PlotOption(edited)
 expect_equal(opts[[1]]$series[[1]]$lineStyle$width,8)
 expect_equal(opts[[2]]$series,PlotOption(points)$series)
 expect_error(Update(board,roam=TRUE),'not applicable')
})


test_that('generated Forest media restores its inspector space and keeps native overrides', {
 d<-data.table::data.table(term=c('A','B'),estimate=c(1,2),lower=c(.5,1.5),upper=c(1.5,2.5))
 for(theme in c('nocturne','editorial')) {
  c<-Forest(d,label='term',estimate='estimate',lower='lower',upper='upper',theme=theme)
  o<-PlotOption(c);fallback<-Filter(function(m)is.null(m$query)||!length(m$query),o$media)
  expect_length(fallback,1L);expect_identical(fallback[[1]]$option$grid$right,o$grid$right)
  expect_identical(fallback[[1]]$option$graphic,o$graphic)
  expect_identical(PlotOption(Update(c,GridStyle=GridStyle(right=72)))$grid$right,72)
  estimates<-Filter(function(s)identical(s$id,'supplied-effect-estimates'),o$series)[[1]]$data
  expect_identical(vapply(estimates,`[[`,0,'viEstimate'),d$estimate)
  expect_identical(vapply(estimates,`[[`,0,'viLower'),d$lower)
  expect_identical(vapply(estimates,`[[`,0,'viUpper'),d$upper)
 }
})
