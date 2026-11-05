process_fixture <- function() {
  n<-data.frame(t=c(1,1,1,3,3,3),branch='base',id=c('data','model','report','report','data','model'),
    role=c('dataset','model','report','report','dataset','model'),label=c('Data','Fit','Output','Output','Data','Fit'),
    member=c('root','fit',NA,'root','root','root'),origin=c('observed','observed','observed','simulated','observed','visual_interpolation'),
    value=c(1+2^-52,2,3,4,-0,6))
  e<-data.frame(t=c(1,1,1,3),branch='base',id=c('input','output','feedback','input'),
    from=c('data','model','report','data'),to=c('model','report','data','model'),
    kind=c('data lineage','recommendation','feedback','data lineage'),weight=c(.1,.2,.3,.4))
  g<-data.table::data.table(id=c('root','fit','unused'),parent=c(NA,'root','root'),label=c('Analysis','Modeling','Other'))
  x<-vi_prepare_relationship_frames(vi_prepare_frames(n,'t','id',scenario='branch',state_kind='origin'),
    vi_prepare_frames(e,'t','id',scenario='branch'),'from','to')
  list(x=x,groups=g)
}
process_error <- function(expr,code) {
  e<-tryCatch(base::force(expr),vi_data_error=identity)
  expect_s3_class(e,'vi_data_error');expect_identical(e$code,code)
}
test_that('process roles and nested membership preserve evolving supplied structure', {
  f<-process_fixture();m<-list(source=list(id='supplied-workflow'),notes='Owner supplies scientific stages')
  p<-vi_process_structure(f$x,'role','label','kind','member',f$groups,metadata=m)
  expect_s3_class(p,'vi_relationship_frames')
  expect_identical(p$nodes,f$x$nodes);expect_identical(p$links,f$x$links)
  expect_identical(p$source_rows,f$x$source_rows);expect_identical(p$target_rows,f$x$target_rows)
  a<-vi_relationship_frame(p,1);b<-vi_relationship_frame(p,2)
  expect_identical(a$process$node_type,vi_ref('role','nodes'))
  expect_identical(a$process$relationship_type,vi_ref('kind','links'))
  expect_identical(a$process$group_id,vi_ref('id','groups'))
  expect_identical(a$process$parent_index,c(NA_integer_,0L,0L))
  expect_identical(a$process$node_group_index,c(0L,1L,NA_integer_))
  expect_identical(b$process$node_group_index,c(0L,0L,0L))
  expect_identical(b$nodes$data$origin,c('simulated','observed','visual_interpolation'))
  expect_identical(sprintf('%a',b$nodes$data$value),sprintf('%a',c(4,-0,6)))
  expect_identical(a$links$data$kind,c('data lineage','recommendation','feedback'))
  expect_identical(a$mapping,vi_relationship_frame(f$x,1)$mapping)
  expect_identical(a$process$metadata,m);expect_identical(a$process$groups,f$groups)
})
test_that('process snapshots isolate caller tables and selected view metadata', {
  f<-process_fixture();m<-list(detail=data.table::data.table(note='original'))
  p<-vi_process_structure(f$x,group='member',groups=f$groups,metadata=m)
  a<-vi_relationship_frame(p,1);b<-vi_relationship_frame(p,1)
  data.table::set(f$groups,1L,'label','caller');data.table::set(f$x$nodes$prepared$data,1L,'label','caller')
  data.table::set(m$detail,1L,'note','caller')
  expect_identical(p$process$groups$label[1],'Analysis')
  expect_identical(p$nodes$prepared$data$label[1],'Data')
  expect_identical(p$process$metadata$detail$note,'original')
  data.table::set(a$process$groups,1L,'label','view');data.table::set(a$process$metadata$detail,1L,'note','view')
  expect_identical(b$process$groups$label[1],'Analysis')
  expect_identical(b$process$metadata$detail$note,'original')
  expect_identical(p$process$groups$label[1],'Analysis')
})
test_that('technical group ambiguity refuses without judging analytical roles', {
  f<-process_fixture()
  process_error(vi_process_structure(f$x,group='member'),'MISSING_GROUPS')
  g<-data.table::copy(f$groups);g$parent[1]<-'fit'
  process_error(vi_process_structure(f$x,groups=g),'CYCLE')
  g<-data.table::copy(f$groups);g$parent[1]<-'missing'
  process_error(vi_process_structure(f$x,groups=g),'UNKNOWN_GROUP_PARENT')
  g<-data.table::copy(f$groups);g$id[2]<-'root'
  process_error(vi_process_structure(f$x,groups=g),'GROUP_IDENTITY')
  g<-data.table::copy(f$groups);g$id[2]<-'different'
  process_error(vi_process_structure(f$x,group='member',groups=g),'UNKNOWN_GROUP')
  process_error(vi_process_structure(f$x,node_type=c('role','label')),'PROCESS_MAPPING')
  process_error(vi_process_structure(vi_process_structure(f$x)),'METADATA_COLLISION')
  # No global DAG requirement: the supplied feedback edge is retained.
  expect_identical(nrow(vi_relationship_frame(vi_process_structure(f$x),1)$links$data),3L)
})
test_that('flat groups and long nesting reuse the existing linear traversal', {
  f<-process_fixture();g<-data.table::data.table(id=c('root','fit'))
  p<-vi_process_structure(f$x,group='member',groups=g,parent=NULL)
  expect_identical(p$process$parent_index,c(NA_integer_,NA_integer_))
  ids<-as.character(seq_len(3000));g<-data.table::data.table(id=ids,parent=c(NA_character_,ids[-3000]))
  p<-vi_process_structure(f$x,groups=g)
  expect_identical(p$process$parent_index,c(NA_integer_,0:2998))
  expect_true(all(is.na(vi_relationship_frame(p,1)$process$node_group_index)))
  expect_null(vi_relationship_frame(f$x,1)$process)
})
