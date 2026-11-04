\name{SankeyEdgeItemOptionEmphasisStyle}
\alias{SankeyEdgeItemOptionEmphasisStyle}
\title{SankeyEdgeItemOptionEmphasisStyle native ECharts configuration}
\description{Typed configuration for SankeyEdgeItemOption.emphasis. Omission inherits existing values; explicit NULL clears a value.}
\usage{SankeyEdgeItemOptionEmphasisStyle(`blurScope` = .pe_missing, `disabled` = .pe_missing, `focus` = .pe_missing, `lineStyle` = .pe_missing)}
\arguments{
\item{blurScope}{Controls the native blur scope setting of SankeyEdgeItemOption.emphasis. Native path: blurScope. Native declaration: BlurScope. Literal alternatives: \{"string": ["coordinateSystem", "series", "global"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{disabled}{Controls the native disabled setting of SankeyEdgeItemOption.emphasis. Native path: disabled. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{focus}{Controls the native focus setting of SankeyEdgeItemOption.emphasis. Native path: focus. Native declaration: (DefaultEmphasisFocus) | ('adjacency') | ('trajectory'). Literal alternatives: \{"string": ["none", "self", "series", "adjacency", "trajectory"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{lineStyle}{Controls the native line style setting of SankeyEdgeItemOption.emphasis. Native path: lineStyle. Native declaration: SankeyEdgeStyleOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
