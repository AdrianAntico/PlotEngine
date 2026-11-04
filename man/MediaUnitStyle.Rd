\name{MediaUnitStyle}
\alias{MediaUnitStyle}
\title{MediaUnitStyle native ECharts configuration}
\description{Typed configuration for MediaUnit. Omission inherits existing values; explicit NULL clears a value.}
\usage{MediaUnitStyle(`option` = .pe_missing, `query` = .pe_missing)}
\arguments{
\item{option}{Controls the native option setting of MediaUnit. Native path: option. Native declaration: ECUnitOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{query}{Controls the native query setting of MediaUnit. Native path: query. Native declaration: MediaQuery. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
