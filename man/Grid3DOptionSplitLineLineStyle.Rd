\name{Grid3DOptionSplitLineLineStyle}
\alias{Grid3DOptionSplitLineLineStyle}
\title{Grid3DOptionSplitLineLineStyle native ECharts configuration}
\description{Typed configuration for Grid3DOption.splitLine.lineStyle. Omission inherits existing values; explicit NULL clears a value.}
\usage{Grid3DOptionSplitLineLineStyle(`color` = .pe_missing, `opacity` = .pe_missing, `type` = .pe_missing, `width` = .pe_missing)}
\arguments{
\item{color}{The color of the line.

In addition to color strings, RGBA values represented by arrays are supported, for example:

```
// pure white
[1, 1, 1, 1]
```

When using an array representation, each channel can set a value greater than 1 to represent the color value of HDR. Native path: color. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{opacity}{The opacity of the line. Native path: opacity. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{type}{Controls the native type setting of Grid3DOption.splitLine.lineStyle. Native path: type. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{width}{The width of the line. Native path: width. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
