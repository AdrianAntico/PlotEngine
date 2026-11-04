\name{SymbolOptionMixinStyle}
\alias{SymbolOptionMixinStyle}
\title{SymbolOptionMixinStyle native ECharts configuration}
\description{Typed configuration for SymbolOptionMixin. Omission inherits existing values; explicit NULL clears a value.}
\usage{SymbolOptionMixinStyle(`symbol` = .pe_missing, `symbolKeepAspect` = .pe_missing, `symbolOffset` = .pe_missing, `symbolRotate` = .pe_missing, `symbolSize` = .pe_missing)}
\arguments{
\item{symbol}{type of symbol, like `cirlce`, `rect`, or custom path and image. Native path: symbol. Native declaration: (string) | ((never) extends never ? never : SymbolCallback<(never)>). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolKeepAspect}{Controls the native symbol keep aspect setting of SymbolOptionMixin. Native path: symbolKeepAspect. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolOffset}{Controls the native symbol offset setting of SymbolOptionMixin. Native path: symbolOffset. Native declaration: (string) | (number) | ((string | number)[]) | ((never) extends never ? never : SymbolOffsetCallback<(never)>). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolRotate}{Controls the native symbol rotate setting of SymbolOptionMixin. Native path: symbolRotate. Native declaration: (number) | ((never) extends never ? never : SymbolRotateCallback<(never)>). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolSize}{Size of symbol. Native path: symbolSize. Native declaration: (number) | (number[]) | ((never) extends never ? never : SymbolSizeCallback<(never)>). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
