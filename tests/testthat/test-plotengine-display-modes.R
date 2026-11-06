test_that('display modes preserve target styling and saved native values', {
 d<-data.table::data.table(x=c('A','B'),y=c(1.0000000000000002,-0))
 a<-Lines(d,x='x',y='y');b<-Bars(d,x='x',y='y')
 read_first<-function(board) {
  out<-NULL
  vi_edit_view(board,1L,.transform=function(node){out<<-if(inherits(node,'htmlwidget'))node$x$option else PlotOption(node);node})
  out
 }
 for(kind in c('board','tabs','sections')) {
  c<-Display(list(primary=a,secondary=b),kind=kind)
  expect_s3_class(c,paste0('vi_',kind))
  changed<-Update(c,view=1L,TitleParams=TitleParams(text='Edited'))
  o<-read_first(changed);expect_equal(o$title$text,'Edited')
  f<-tempfile(fileext='.rds');Save(changed,f);expect_equal(read_first(Open(f)),o)
 }
 expect_error(Display(list(a,b),kind='tabs',layout=c('a b')),'Grid placement')
})
