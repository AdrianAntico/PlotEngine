\name{SymbolOptionMixinStyle}
\alias{SymbolOptionMixinStyle}
\title{SymbolOptionMixinStyle native ECharts configuration}
\description{Typed configuration for SymbolOptionMixin. Omission inherits existing values; explicit NULL clears a value.}
\usage{SymbolOptionMixinStyle(`symbol` = .pe_missing, `symbolKeepAspect` = .pe_missing, `symbolOffset` = .pe_missing, `symbolRotate` = .pe_missing, `symbolSize` = .pe_missing)}
\arguments{
\item{symbol}{Native symbol. Schema types: \code{string}. Nested objects use the corresponding typed Style constructor. Inherits the engine/theme value when omitted. Invalid properties/types are refused.}
\item{symbolKeepAspect}{Native symbolKeepAspect. Schema types: \code{boolean}. Nested objects use the corresponding typed Style constructor. Inherits the engine/theme value when omitted. Invalid properties/types are refused.}
\item{symbolOffset}{Native symbolOffset. Schema types: \code{string,number}. Nested objects use the corresponding typed Style constructor. Inherits the engine/theme value when omitted. Invalid properties/types are refused.}
\item{symbolRotate}{Native symbolRotate. Schema types: \code{number}. Nested objects use the corresponding typed Style constructor. Inherits the engine/theme value when omitted. Invalid properties/types are refused.}
\item{symbolSize}{Native symbolSize. Schema types: \code{number}. Nested objects use the corresponding typed Style constructor. Inherits the engine/theme value when omitted. Invalid properties/types are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
