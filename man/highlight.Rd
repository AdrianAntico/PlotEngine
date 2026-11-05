\name{highlight}
\alias{highlight}
\title{highlight native ECharts configuration}
\description{Typed configuration for PlotEngineField\_highlight. Omission inherits existing values; explicit NULL clears a value.}
\usage{highlight(`itemStyle` = .pe_missing, `label` = .pe_missing)}
\arguments{
\item{itemStyle}{Controls the native item style setting of PlotEngineField_highlight. Native path: itemStyle. Native declaration: SunburstItemStyleOption. Applicable native nodes: SunburstSeriesLevelOption.highlight. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of PlotEngineField_highlight. Native path: label. Native declaration: SunburstLabelOption. Applicable native nodes: SunburstSeriesLevelOption.highlight. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
