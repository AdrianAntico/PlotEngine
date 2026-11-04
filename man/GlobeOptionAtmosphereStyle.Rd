\name{GlobeOptionAtmosphereStyle}
\alias{GlobeOptionAtmosphereStyle}
\title{GlobeOptionAtmosphereStyle native ECharts configuration}
\description{Typed configuration for GlobeOption.atmosphere. Omission inherits existing values; explicit NULL clears a value.}
\usage{GlobeOptionAtmosphereStyle(`color` = .pe_missing, `glowPower` = .pe_missing, `innerGlowPower` = .pe_missing, `offset` = .pe_missing, `show` = .pe_missing)}
\arguments{
\item{color}{The color of the outer atmosphere. Native path: color. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{glowPower}{The outer atmosphere luminous power. Native path: glowPower. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{innerGlowPower}{Luminous power in the outer atmosphere. Native path: innerGlowPower. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{offset}{The offset of the outer atmosphere from the default position. Native path: offset. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{show}{Whether to display the outer atmosphere, not displayed by default. Native path: show. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
