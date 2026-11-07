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
\title{Discoverable supplied-data native visualization domains}
\description{Named chart constructors reuse the installed native ECharts renderer, themes, typed configuration and retained lifecycle. No aggregation, geographic inference, correlation, density estimation, missing-cell replacement or statistical fitting is performed.}
\details{Choropleth consumes one supplied value per named GeoJSON feature. GeoPoints consumes longitude and latitude; GeoRoutes consumes explicitly directed endpoints. MapDefinition stores a detached local FeatureCollection with content-addressed native identity, without a network request or application-global registry. Polygon and MultiPolygon geometry is supported. The example geography is synthetic and CC0, not a real jurisdiction.

ThemeRiver requires a complete supplied x/category grid with nonnegative magnitudes; it never fills missing observations with zero. Polar constructors use supplied radius and angle, with a default angle domain of 0 to 360 degrees. MatrixHeatmap displays supplied labeled cells without computing a matrix. PictorialBar repeats native symbols. EffectScatter starts ripple effects on emphasis, allowing the initial native paint to finish.

GroupedBars, StackedBars, StackedAreas, StepLines and SmoothLines delegate to the existing Bars, Areas and Lines implementations. SmoothLines is graphical interpolation, not analytical estimation. Stacks do not normalize.

Use matching typed Params for customization, Update for presentation edits, Save/Open for editable persistence and Export for HTML. Source tables in new native domains are retained as supplied_data; existing delegated variants retain the established table representation. Native geographic selection is not a promise of linked observation identity across arbitrary maps.}
\value{A retained chart, or for MapDefinition a detached local map resource.}
\examples{
library(data.table)
d <- data.table(angle=c(0,90,180,270), radius=c(1,3,2,4))
chart <- PolarLines(data=d, angle="angle", radius="radius")
}
