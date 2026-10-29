\name{Sankey}
\alias{Sankey}\alias{Network}
\title{One-call supplied flows and relationships}
\description{Sankey(dt, source, target, value) draws supplied flow values. Network(nodes, relationships) draws supplied nodes and edges. Both return ordinary retained charts using the maintained network preparation and rendering infrastructure. No aggregation, flow balancing, inference or scientific estimates are performed.}
\usage{
Sankey(dt, source="source", target="target", value="value", title=NULL,
 design=NULL, registry=NULL, palette=NULL, legend=NULL, labels=NULL,
 font_size=NULL, font_family=NULL, padding=NULL, background=NULL,
 foreground=NULL, width=NULL, height=NULL, native=list())
Network(nodes, relationships, label="label", x=NULL, y=NULL,
 layout=if(is.null(x) && is.null(y)) "force" else "none", title=NULL,
 design=NULL, registry=NULL, palette=NULL, legend=NULL, labels=NULL,
 font_size=NULL, font_family=NULL, padding=NULL, background=NULL,
 foreground=NULL, width=NULL, height=NULL, native=list())
}
\arguments{
\item{dt}{Prepared edge table.}
\item{source,target,value}{Existing endpoint and numeric weight columns.}
\item{nodes,relationships}{Supplied tables; node id and edge source/target follow the maintained public contract.}
\item{label,x,y,layout}{Node label, optional supplied coordinates and native graph layout.}
\item{title,design,registry,palette,legend,labels,font_size,font_family,padding,background,foreground,width,height,native}{Ordinary shared presentation controls; native ECharts options remain available.}}
\value{An ordinary retained visualization compatible with vi_save(), vi_open() and vi_customize().}
