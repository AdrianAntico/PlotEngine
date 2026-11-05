\name{ambient}
\alias{ambient}
\title{ambient native ECharts configuration}
\description{Typed configuration for PlotEngineField\_ambient. Omission inherits existing values; explicit NULL clears a value.}
\usage{ambient(`color` = .pe_missing, `intensity` = .pe_missing)}
\arguments{
\item{color}{The color of ambient light. Native path: color. Native declaration: string. Applicable native nodes: GlobeOption.light.ambient, Grid3DOption.light.ambient, Mapbox3DOption.light.ambient, componentLightMixinOption.light.ambient. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{intensity}{The intensity of ambient light. Native path: intensity. Native declaration: number. Applicable native nodes: GlobeOption.light.ambient, Grid3DOption.light.ambient, Mapbox3DOption.light.ambient, componentLightMixinOption.light.ambient. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
