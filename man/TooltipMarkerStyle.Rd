\name{TooltipMarkerStyle}
\alias{TooltipMarkerStyle}
\title{TooltipMarkerStyle native ECharts configuration}
\description{Typed configuration for TooltipMarker. Omission inherits existing values; explicit NULL clears a value.}
\usage{TooltipMarkerStyle(`content` = .pe_missing, `renderMode` = .pe_missing, `style` = .pe_missing)}
\arguments{
\item{content}{Controls the native content setting of TooltipMarker. Native path: content. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{renderMode}{Controls the native render mode setting of TooltipMarker. Native path: renderMode. Native declaration: TooltipRenderMode. Literal alternatives: \{"string": ["html", "richText"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{style}{Controls the native style setting of TooltipMarker. Native path: style. Native declaration: Dictionary<unknown>. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
