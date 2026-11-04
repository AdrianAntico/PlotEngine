\name{ZRTextStyle}
\alias{ZRTextStyle}
\title{ZRTextStyle native ECharts configuration}
\description{Typed configuration for ZRText. Omission inherits existing values; explicit NULL clears a value.}
\usage{ZRTextStyle(`key` = .pe_missing, `loop` = .pe_missing, `stateName` = .pe_missing, `stateProxy` = .pe_missing, `states` = .pe_missing)}
\arguments{
\item{key}{Controls the native key setting of ZRText. Native path: key. Native declaration: 'style'. Literal alternatives: \{"string": ["style"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{loop}{Controls the native loop setting of ZRText. Native path: loop. Native declaration: boolean): Animator<this['style']>. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{stateName}{Controls the native state name setting of ZRText. Native path: stateName. Native declaration: string): TextState. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{stateProxy}{Controls the native state proxy setting of ZRText. Native path: stateProxy. Native declaration: (stateName: string) => TextState. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{states}{Controls the native states setting of ZRText. Native path: states. Native declaration: Dictionary<TextState>. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
