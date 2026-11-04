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
