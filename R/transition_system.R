# Complete supplied transition-system views, using existing native chart and
# composition APIs. No normalization, transition estimation or simulation.
.vi_transition_table <- function(x,columns) {
  .vi_table_check(x);.vi_columns(x,columns)
  x
}
.vi_transition_ids <- function(v,ids,field) {
  if(!identical(typeof(v),typeof(ids))||!identical(class(v),class(ids)))
    .vi_data_stop("STATE_KEY_TYPE",field,"state keys must retain registry storage/classes")
  i <- match(v,ids)
  if(anyNA(i)).vi_data_stop("UNKNOWN_STATE",field,"state key is not in the supplied registry")
  i
}
vi_transition_views <- function(states,transitions,holding=NULL,populations=NULL,
                                 focus=NULL,value_label="Supplied transition value",
                                 holding_label="Supplied holding-time value",
                                 population_label="Supplied population",time_label="Supplied time",
                                 value_limits=NULL,metadata=list(),controls=NULL) {
  s <- .vi_transition_table(states,c("id","label"))
  t <- .vi_transition_table(transitions,c("from","to","value"))
  if(anyNA(s$id)||anyDuplicated(s$id))
    .vi_data_stop("STATE_IDENTITY","states$id","state identities must be unique and nonmissing")
  if(!.vi_plain_numeric(t$value)).vi_data_stop("GEOMETRY_TYPE","transitions$value","requires numeric supplied values")
  fi <- .vi_transition_ids(t$from,s$id,"from");ti <- .vi_transition_ids(t$to,s$id,"to")
  if(anyDuplicated(data.table::data.table(fi,ti)))
    .vi_data_stop("TRANSITION_CELL","transitions","select one supplied relationship per matrix cell; no aggregation is inferred")
  selected <- if(is.null(focus))NULL else {
    if(length(focus)!=1L).vi_data_stop("STATE_FOCUS","focus","select one supplied state key")
    .vi_transition_ids(focus,s$id,"focus")
  }
  labels <- as.character(s$label)
  if(is.null(value_limits)) {
    value_limits <- range(t$value,finite=TRUE)
    if(any(!is.finite(value_limits)))value_limits <- c(0,1)
  }
  meta <- function(view,rows) {
    m <- metadata;m$transition_system <- list(view=view,states=data.table::copy(s),
      focus=data.table::copy(focus),input_rows=rows,
      values="supplied unchanged; no normalization or estimates",
      absent_transitions="not supplied, not zero")
    m
  }
  bar_precision <- .vi_visual_precision(value_limits[1], value_limits[2])
  cells <- lapply(seq_len(nrow(t)),function(i)list(id=paste0("transition-",i),
    name=paste0(labels[fi[i]]," -> ",labels[ti[i]]),value=list(ti[i]-1L,fi[i]-1L,t$value[i]),
    itemStyle=list(borderWidth=if(is.null(selected)||fi[i]!=selected)0 else 2,borderColor="#172554")))
  matrix <- vi_chart(list(animation=FALSE,title=list(text="Transition matrix",subtext=value_label),
    grid=list(left=95,right=30,top=70,bottom=110),tooltip=list(position="top"),
    xAxis=list(type="category",name="To",nameLocation="middle",nameGap=28,data=as.list(labels),splitArea=list(show=TRUE)),
    yAxis=list(type="category",name="From",nameLocation="middle",nameGap=65,data=as.list(labels),inverse=TRUE,splitArea=list(show=TRUE)),
    visualMap=list(min=value_limits[1],max=value_limits[2],calculable=bar_precision<=2L,precision=bar_precision,orient="horizontal",left="center",bottom=0,text=.vi_endpoint_text(value_limits[1],value_limits[2])),
    media=.vi_responsive_media(),
    series=list(list(id="transitions",type="heatmap",data=cells,label=list(show=TRUE,
      formatter=htmlwidgets::JS("function(p){return p.value[2]===null?'missing':String(p.value[2]);}"))))),
    controls,metadata=meta("matrix",seq_len(nrow(t))))
  edge_rows <- which(fi!=ti)
  nodes <- lapply(seq_len(nrow(s)),function(i)list(id=paste0("state-",i),name=labels[i],
    symbolSize=if(!is.null(selected)&&i==selected)40 else 26,
    itemStyle=list(color=if(!is.null(selected)&&i==selected)"#1d4e89" else "#64748b")))
  edges <- lapply(edge_rows,function(i)list(id=paste0("transition-",i),source=paste0("state-",fi[i]),
    target=paste0("state-",ti[i]),value=t$value[i],
    lineStyle=list(width=2,color=if(is.null(selected)||fi[i]==selected)"#1d4e89" else "#cbd5e1",curveness=if(fi[i]<ti[i]).42 else -.42)))
  nm <- meta("network",edge_rows);nm$transition_system$self_transition_rows <- which(fi==ti)
  network <- vi_chart(list(animation=FALSE,title=list(text="Directed transitions",subtext="Self-transitions remain in the matrix. Explicit zeros stay on the arc."),
    tooltip=list(trigger="item"),series=list(list(id="state-network",type="graph",layout="circular",
      top=78,bottom=28,left=28,right=28,data=nodes,links=edges,roam=TRUE,edgeSymbol=list("none","arrow"),edgeSymbolSize=9,
      label=list(show=TRUE,color="#172554",position="bottom",distance=8,fontWeight="600"),
      edgeLabel=list(show=TRUE,formatter="{c}",color="#172554",fontSize=12,fontWeight="600",
        backgroundColor="rgba(255,255,255,0.94)",padding=c(2,5),borderRadius=4)))),
    controls,metadata=nm)
  curves <- function(d,coordinate,title,ylabel,view) {
    .vi_transition_table(d,c("state",coordinate,"value"))
    .vi_transition_ids(d$state,s$id,paste0(view,"$state"))
    for(n in c(coordinate,"value"))if(!.vi_plain_numeric(d[[n]]))
      .vi_data_stop("GEOMETRY_TYPE",n,"requires plain numeric supplied coordinates/values")
    rows <- if(is.null(focus))seq_len(nrow(d)) else which(d$state==focus)
    by <- c("state",if("scenario"%in%names(d))"scenario")
    z <- if(data.table::is.data.table(d))d[rows,c(by,coordinate,"value"),with=FALSE] else
      data.table::as.data.table(d[rows,c(by,coordinate,"value"),drop=FALSE])
    g <- z[,list(list(.I)),by=by];rs <- g[[ncol(g)]]
    series <- lapply(seq_along(rs),function(i) {
      r <- rs[[i]];label <- labels[match(g$state[i],s$id)]
      if("scenario"%in%by)label <- paste(label,as.character(g$scenario[i]),sep=" / ")
      list(id=paste0(view,"-",i),name=label,type="line",smooth=FALSE,connectNulls=FALSE,
        symbol="circle",data=lapply(r,function(j)list(z[[coordinate]][j],z$value[j])))
    })
    m <- meta(view,rows);m$transition_system$series_rows <- lapply(rs,function(r)rows[r])
    m$transition_system$series_keys <- data.table::copy(g[,by,with=FALSE])
    vi_chart(list(animation=FALSE,title=list(text=title,subtext=if(length(rows))NULL else "No supplied observations for this state"),
      legend=list(top=38),tooltip=list(trigger="axis"),grid=list(left=65,right=25,top=80,bottom=70,containLabel=TRUE),
      xAxis=list(type="value",name=if(coordinate=="duration")"Supplied duration" else time_label,nameLocation="middle",nameGap=32),
      yAxis=list(type="value",name=ylabel),series=series),controls,metadata=m)
  }
  out <- list(matrix=matrix,network=network)
  if(!is.null(holding))out$holding <- curves(holding,"duration","Holding-time observations",holding_label,"holding")
  if(!is.null(populations))out$population <- curves(populations,"time","Supplied state populations",population_label,"population")
  out
}
