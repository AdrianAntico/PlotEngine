# Supplied curves and category/bin heights, using existing public group/display.
Distribution <- function(dt=NULL,x=NULL,y=NULL,kind=c("density","histogram","qq"),data=NULL,title=NULL,group=NULL,display=NULL,design=NULL,registry=NULL,palette=NULL,legend=NULL,zoom=NULL,labels=NULL,font_size=NULL,font_family=NULL,padding=NULL,background=NULL,foreground=NULL,tooltip_digits=NULL,tooltip_formatter=NULL,description=NULL,on_click=NULL,on_hover=NULL,x_formatter=NULL,y_formatter=NULL,secondary_formatter=NULL,label_overlap=NULL,label_width=NULL,width=NULL,height=NULL,native=list(),theme=NULL) {
 dt<-.vi_role(dt,data,"data");kind<-match.arg(kind)
 if(inherits(dt,"vi_prepared_data")) {
  if(is.null(x))x<-if(kind=="qq")"theoretical" else "x"
  if(is.null(y))y<-if(kind=="qq")"observed" else "y"
 }
 x<-.vi_role(x,NULL,"x");y<-.vi_role(y,NULL,"y")
 # Finish each density before the display materializes its child widgets.
 if(kind=="density") {
  presented <- .vi_present_groups(roles=c("x","y"))
  if(!is.null(presented)) return(presented)
 }
 if(!is.null(theme)){resolved<-.vi_public_theme(theme,design,registry);design<-resolved$design;registry<-resolved$registry}
 settings<-Filter(Negate(is.null),mget(.vi_public_settings,envir=environment(),inherits=FALSE))
 args<-c(list(dt=dt,XVar=x,YVar=y,title=title,group=group,display=display),settings)
 fn<-.pe_family_engines[[switch(kind,density="Lines",qq="Points",histogram="Bars")]]
 if(kind=="density") {
  tab<-if(inherits(dt,"vi_prepared_data"))dt$data else dt
  parts<-if(is.character(group)&&length(group)==1L&&group%in%names(tab))split(seq_len(nrow(tab)),tab[[group]]) else list(seq_len(nrow(tab)))
  args$smooth<-all(vapply(parts,function(i).vi_density_order(tab[[x]][i]),logical(1)))
 }
 out<-do.call(fn,args)
 if(kind=="density")out<-.vi_density_presentation(out,native)
 out
}
