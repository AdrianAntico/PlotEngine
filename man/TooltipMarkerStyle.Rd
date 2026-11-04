\name{TooltipMarkerStyle}
\alias{TooltipMarkerStyle}
\title{TooltipMarkerStyle native ECharts configuration}
\description{Typed configuration for TooltipMarker. Omission inherits existing values; explicit NULL clears a value.}
\usage{TooltipMarkerStyle(`content` = .pe_missing, `renderMode` = .pe_missing, `style` = .pe_missing)}
\arguments{
\item{content}{Native content. Schema types: \code{string}. Nested objects use the corresponding typed Style constructor. Inherits the engine/theme value when omitted. Invalid properties/types are refused.}
\item{renderMode}{Native renderMode. Schema types: \code{}. Nested objects use the corresponding typed Style constructor. Inherits the engine/theme value when omitted. Invalid properties/types are refused.}
\item{style}{Native style. Schema types: \code{}. Nested objects use the corresponding typed Style constructor. Inherits the engine/theme value when omitted. Invalid properties/types are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
