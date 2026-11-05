\name{categorySortInfo}
\alias{categorySortInfo}
\title{categorySortInfo native ECharts configuration}
\description{Typed configuration for PlotEngineField\_categorySortInfo. Omission inherits existing values; explicit NULL clears a value.}
\usage{categorySortInfo(`ordinalNumbers` = .pe_missing)}
\arguments{
\item{ordinalNumbers}{Controls the native ordinal numbers setting of PlotEngineField_categorySortInfo. Native path: ordinalNumbers. Native declaration: OrdinalNumber[]. Applicable native nodes: OrdinalSortInfo. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
