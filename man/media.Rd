\name{media}
\alias{media}
\title{media native ECharts configuration}
\description{Typed configuration for PlotEngineField\_media. Omission inherits existing values; explicit NULL clears a value.}
\usage{media(`option` = .pe_missing, `query` = .pe_missing)}
\arguments{
\item{option}{Controls the native option setting of PlotEngineField_media. Native path: option. Native declaration: ECUnitOption. Applicable native nodes: MediaUnit. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{query}{Controls the native query setting of PlotEngineField_media. Native path: query. Native declaration: MediaQuery. Applicable native nodes: MediaUnit. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
