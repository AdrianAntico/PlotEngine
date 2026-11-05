\name{seriesTargets}
\alias{seriesTargets}
\title{seriesTargets native ECharts configuration}
\description{Typed configuration for PlotEngineField\_seriesTargets. Omission inherits existing values; explicit NULL clears a value.}
\usage{seriesTargets(`dimension` = .pe_missing, `seriesId` = .pe_missing, `seriesIndex` = .pe_missing)}
\arguments{
\item{dimension}{Controls the native dimension setting of PlotEngineField_seriesTargets. Native path: dimension. Native declaration: number. Applicable native nodes: VisualMapOption.seriesTargets. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{seriesId}{Controls the native series id setting of PlotEngineField_seriesTargets. Native path: seriesId. Native declaration: OptionId. Applicable native nodes: VisualMapOption.seriesTargets. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{seriesIndex}{Controls the native series index setting of PlotEngineField_seriesTargets. Native path: seriesIndex. Native declaration: number. Applicable native nodes: VisualMapOption.seriesTargets. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
