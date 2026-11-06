test_that('replacement Scene exposes the existing nested group and note engines', {
 nodes<-data.table::data.table(id=c('a','b'),label=c('Input','Output'),group=c('child',NA_character_),x=c(-0,1.0000000000000002),y=c(0,2),width=.5,height=.25)
 edges<-data.table::data.table(id='edge',source='a',target='b')
 groups<-data.table::data.table(id=c('root','child'),parent=c(NA_character_,'root'))
 notes<-data.table::data.table(id='note',text='Supplied geometry',x=1.0000000000000002,y=-0)
 c<-Scene(nodes,edges,groups=groups,annotations=notes,layout='supplied')
 o<-PlotOption(c);series<-stats::setNames(o$series,vapply(o$series,`[[`,'','id'))
 expect_setequal(names(series),c('vi-scene-groups','vi-scene-edges','vi-scene-nodes','vi-scene-notes'))
 expect_equal(vapply(series[['vi-scene-groups']]$data,`[[`,'','viKey'),c('group:root','group:child'))
 expect_equal(series[['vi-scene-nodes']]$data[[1L]]$viGroup,'group:child')
 for(i in seq_len(2L))for(j in seq_len(4L))expect_identical(writeBin(series[['vi-scene-nodes']]$data[[i]]$value[[j]],raw(),size=8),writeBin(nodes[[c('x','y','width','height')[[j]]]][[i]],raw(),size=8))
 changed<-Update(c,TitleParams=TitleParams(text='Scene updated'))
 expect_equal(PlotOption(changed)$series,o$series)
 f<-tempfile(fileext='.rds');Save(changed,f);expect_equal(PlotOption(Open(f)),PlotOption(changed))
 expect_error(Scene(nodes,edges,groups=data.frame(id='root',parent='missing')),'parent')
 expect_error(Scene(nodes,edges,groups=data.frame(id=c('root','child'),parent=c('child','root'))),'cycle')
})


test_that('Network default relationships retain isolated supplied nodes', {
 nodes<-data.table::data.table(id=c('A','B'),label=c('Alpha','Beta'))
 c<-Network(nodes);s<-PlotOption(c)$series[[1L]]
 expect_identical(s$type,'graph');expect_length(s$links,0L)
 expect_equal(vapply(s$data,`[[`,'','id'),c('A','B'))
 f<-tempfile(fileext='.rds');Save(c,f);expect_equal(PlotOption(Open(f)),PlotOption(c))
})
