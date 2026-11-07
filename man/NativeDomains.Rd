\name{NativeDomains}
\alias{MapDefinition}
\alias{Choropleth}
\alias{GeoPoints}
\alias{GeoRoutes}
\alias{GeoBubbles}
\alias{FlowGL}
\alias{ThemeRiver}
\alias{PictorialBar}
\alias{EffectScatter}
\alias{PolarLines}
\alias{PolarBars}
\alias{PolarScatter}
\alias{MatrixHeatmap}
\alias{GroupedBars}
\alias{StackedBars}
\alias{StackedAreas}
\alias{StepLines}
\alias{SmoothLines}
\usage{
MapDefinition(name, geojson)

Choropleth(data,region,value,map,theme='nocturne',width='100\%',height=460,SeriesParams=NULL,VisualMapParams=NULL,TitleParams=NULL)

GeoPoints(data,longitude,latitude,map,value=NULL,symbolSize=12,theme='nocturne',width='100\%',height=460,SeriesParams=NULL,GeoParams=NULL,VisualMapParams=NULL,TitleParams=NULL)

GeoRoutes(data,from_longitude,from_latitude,to_longitude,to_latitude,map,theme='nocturne',width='100\%',height=460,SeriesParams=NULL,GeoParams=NULL,TitleParams=NULL)

ThemeRiver(data,x,value,group,theme='nocturne',width='100\%',height=460,SeriesParams=NULL,SingleAxisParams=NULL,LegendParams=NULL,TitleParams=NULL)

PictorialBar(data,x,y,symbol='roundRect',symbolRepeat=TRUE,symbolSize=c(18,6),symbolMargin=2,symbolClip=TRUE,theme='nocturne',width='100\%',height=460,SeriesParams=NULL,XAxisParams=NULL,YAxisParams=NULL,TitleParams=NULL)

EffectScatter(data,x,y,symbolSize=12,theme='nocturne',width='100\%',height=460,SeriesParams=NULL,XAxisParams=NULL,YAxisParams=NULL,TitleParams=NULL)

PolarLines(data,angle,radius,theme='nocturne',width='100\%',height=460,SeriesParams=NULL,PolarParams=NULL,AngleAxisParams=NULL,RadiusAxisParams=NULL,TitleParams=NULL)

PolarBars(data,angle,radius,theme='nocturne',width='100\%',height=460,SeriesParams=NULL,PolarParams=NULL,AngleAxisParams=NULL,RadiusAxisParams=NULL,TitleParams=NULL)

PolarScatter(data,angle,radius,theme='nocturne',width='100\%',height=460,SeriesParams=NULL,PolarParams=NULL,AngleAxisParams=NULL,RadiusAxisParams=NULL,TitleParams=NULL)

MatrixHeatmap(data,x,y,value,theme='nocturne',width='100\%',height=460,SeriesParams=NULL,MatrixParams=NULL,VisualMapParams=NULL,TitleParams=NULL)

GeoBubbles(data,longitude,latitude,value,map,symbolSize=c(8,40),theme='nocturne',width='100\%',height=460,SeriesParams=NULL,GeoParams=NULL,VisualMapParams=NULL,TitleParams=NULL)

FlowGL(data,x,y,u,v,particleDensity=32L,particleSpeed=1,theme='nocturne',width='100\%',height=460,SeriesParams=NULL,XAxisParams=NULL,YAxisParams=NULL,TitleParams=NULL)

GroupedBars(data,x,y,group=NULL,DisplayParams=NULL,keys=NULL,selection_group=NULL,theme='nocturne',width='100\%',height=460,barGap='10\%',SeriesParams=NULL,TitleParams=NULL,LegendParams=NULL,AxisParams=NULL)

StackedBars(data,x,y,group=NULL,DisplayParams=NULL,keys=NULL,selection_group=NULL,theme='nocturne',width='100\%',height=460,stack='supplied',SeriesParams=NULL,TitleParams=NULL,LegendParams=NULL,AxisParams=NULL)

StackedAreas(data,x,y,group=NULL,DisplayParams=NULL,keys=NULL,selection_group=NULL,theme='nocturne',width='100\%',height=460,stack='supplied',SeriesParams=NULL,TitleParams=NULL,LegendParams=NULL,AxisParams=NULL)

StepLines(data,x,y,group=NULL,DisplayParams=NULL,keys=NULL,selection_group=NULL,theme='nocturne',width='100\%',height=460,step='end',SeriesParams=NULL,TitleParams=NULL,LegendParams=NULL,AxisParams=NULL)

SmoothLines(data,x,y,group=NULL,DisplayParams=NULL,keys=NULL,selection_group=NULL,theme='nocturne',width='100\%',height=460,smooth=TRUE,SeriesParams=NULL,TitleParams=NULL,LegendParams=NULL,AxisParams=NULL)
}
\title{Discoverable supplied-data native visualization domains}
\description{Named chart constructors reuse the installed native ECharts renderer, themes, typed configuration and retained lifecycle. No aggregation, geographic inference, correlation, density estimation, missing-cell replacement or statistical fitting is performed.}
\details{Choropleth consumes one supplied value per named GeoJSON feature. GeoPoints consumes longitude and latitude; GeoRoutes consumes explicitly directed endpoints. MapDefinition stores a detached local FeatureCollection with content-addressed native identity, without a network request or application-global registry. Polygon and MultiPolygon geometry is supported. The example geography is synthetic and CC0, not a real jurisdiction.

ThemeRiver requires a complete supplied x/category grid with nonnegative magnitudes. Typed dates select a native time axis; textual dates require an explicit time axis. It it never fills missing observations with zero. Polar constructors use supplied radius and angle, with a default angle domain of 0 to 360 degrees. MatrixHeatmap displays supplied labeled cells without computing a matrix. PictorialBar repeats native symbols. EffectScatter starts ripple effects on emphasis, allowing the initial native paint to finish.

GroupedBars, StackedBars, StackedAreas, StepLines and SmoothLines delegate to the existing Bars, Areas and Lines implementations. SmoothLines is graphical interpolation, not analytical estimation. Stacks do not normalize.

Use matching typed Params for customization, Update for presentation edits, Save/Open for editable persistence and Export for HTML. Source tables in new native domains are retained as supplied_data; existing delegated variants retain the established table representation. Native geographic selection is not a promise of linked observation identity across arbitrary maps.}
\arguments{
\item{DisplayParams}{Typed grouped-chart configuration from DisplayParams().}

\item{name, geojson}{Descriptive resource name and a supplied local GeoJSON FeatureCollection.}
\item{data}{Caller-prepared data.table, without implicit aggregation or estimation.}
\item{x, y, value, region, group, angle, radius, longitude, latitude, from_longitude, from_latitude, to_longitude, to_latitude, u, v}{Names of supplied columns in their declared coordinate, category, magnitude or vector roles.}
\item{theme, width, height}{Existing theme value/name and host dimensions.}
\item{SeriesParams, GeoParams, VisualMapParams, TitleParams, SingleAxisParams, LegendParams, XAxisParams, YAxisParams, MatrixParams, PolarParams, AngleAxisParams, RadiusAxisParams, AxisParams}{Matching typed native configuration. Partial configurations inherit constructor coordinate defaults.}
\item{symbol, symbolRepeat, symbolSize, symbolMargin, symbolClip}{Native pictorial/point symbol presentation. GeoBubbles symbolSize is a diameter range.}
\item{particleDensity, particleSpeed}{Native continuous particle display settings; no scientific field is estimated.}
\item{keys, selection_group}{Existing supplied-identity contracts for delegated Bars/Areas/Lines variants.}
\item{barGap, stack, step, smooth}{Native shared-family presentation variants; no normalization or statistical fitting.}
}
\value{A retained chart, or for MapDefinition a detached local map resource.}
\examples{
library(data.table)
d <- data.table(angle=c(0,90,180,270), radius=c(1,3,2,4))
chart <- PolarLines(data=d, angle="angle", radius="radius")
}
