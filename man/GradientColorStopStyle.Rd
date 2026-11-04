\name{GradientColorStopStyle}
\alias{GradientColorStopStyle}
\title{GradientColorStopStyle native ECharts configuration}
\description{Typed configuration for GradientColorStop. Omission inherits existing values; explicit NULL clears a value.}
\usage{GradientColorStopStyle(`color` = .pe_missing, `offset` = .pe_missing)}
\arguments{
\item{color}{Native color. Schema types: \code{string}. Nested objects use the corresponding typed Style constructor. Inherits the engine/theme value when omitted. Invalid properties/types are refused.}
\item{offset}{Native offset. Schema types: \code{number}. Nested objects use the corresponding typed Style constructor. Inherits the engine/theme value when omitted. Invalid properties/types are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
