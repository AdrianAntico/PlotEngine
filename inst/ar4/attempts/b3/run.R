source('bootstrap.R')
ids<-c('forecast','decision','network')
inputs<-setNames(lapply(ids,load_inputs),ids)
before<-lapply(inputs,data.table::copy)
keep<-function(id,stage,spec,obj,data){saveRDS(spec,paste0(id,'-',stage,'-spec.rds'));jsonlite::write_json(spec,paste0(id,'-',stage,'-spec.json'),auto_unbox=TRUE,pretty=TRUE);saveRDS(obj,paste0(id,'-',stage,'-retained.rds'));print(vi_spec_inspect(spec,data));print(vi_export(obj,paste0(id,'-',stage,'-html')))}
for(id in ids){
 cat('\nINSPECT INPUT ',id,'\n');for(n in names(inputs[[id]])){cat(n,'\n');print(inputs[[id]][[n]])}
 attempt(id,'construction',function(){d<-vi_discover(paste('experience',id),executable=TRUE)[[1]];s<-d$constructors[[1]]$minimal_spec;o<-vi_spec_render(s,inputs[[id]],render=FALSE);keep(id,'initial',s,o,inputs[[id]]);TRUE})
}
for(id in ids){attempt(id,'modification',function(){
 s<-readRDS(paste0(id,'-initial-spec.rds'));d<-inputs[[id]]
 children<-lapply(seq_along(s$children),function(i)vi_spec_patch(s$children[[i]],args=list(title=paste('Supplied',id,'results - view',i)),style=list(mode='light',colors=c('#007C91','#D55E00'),style='scientific',font_size=14)))
 if(id=='forecast'){
  d<-lapply(d,function(x) if('scenario'%in%names(x)) x[scenario=='quiet'] else x)
  children[[1]]<-vi_spec_patch(children[[1]],args=list(title='Quiet scenario - exact supplied values'))
  children[[2]]<-vi_spec_patch(children[[2]],args=list(title='Quiet scenario - returned sigma; visual axis padding',y_min=d$sigma_limits$ymin,y_max=d$sigma_limits$ymax))
  player<-vi_spec('vi_scatter',data='series',mapping=list(x='t',y='value'),args=list(title='Quiet scenario - supplied time navigation',x_label='Supplied time',y_label='Value'),style=list(mode='light',colors='#007C91'),frames=list(data_ref='series',time='t',keys='scenario'))
  children<-c(children,list(player))
 }
 if(id=='decision'){
 children[[1]]<-vi_spec_patch(children[[1]],args=list(title='Returned resource frontier - no inferred optimum',x_label='Supplied resource amount',y_label='Returned outcome'))
 children[[2]]<-vi_spec_patch(children[[2]],args=list(x_label='Supplied resource amount',y_label='Returned marginal outcome'))
 children[[3]]<-vi_spec_patch(children[[3]],args=list(title='Supplied requested selections',x_label='Returned selected resource',y_label='Returned selected outcome'))
 }
 if(id=='network'){
 player<-vi_spec('vi_scatter',data='trajectory',mapping=list(x='node',y='state'),args=list(title='Exact returned node states',x_label='Persistent node identity',y_label='Returned state'),frames=list(data_ref='trajectory',time='time',keys='node',scenario='scenario'),interactions=list(selection=list(keys='node',scope='entity')),style=list(mode='light',colors='#007C91'))
 children<-c(children,list(player))
 }
 s<-vi_spec_modify(s,children=children);saveRDS(d,paste0(id,'-final-data.rds'));o<-vi_spec_render(s,d,render=FALSE);keep(id,'final',s,o,d);TRUE
 })}
equality<-vapply(ids,function(id)identical(before[[id]],inputs[[id]])&&identical(inputs[[id]],load_inputs(id)),logical(1));print(equality);saveRDS(equality,'input-equality.rds');writeLines(capture.output(print(equality)),'input-equality.txt')
