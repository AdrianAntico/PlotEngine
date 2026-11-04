\name{Line3DSeriesOptionLineStyle}
\alias{Line3DSeriesOptionLineStyle}
\title{Line3DSeriesOptionLineStyle native ECharts configuration}
\description{Typed configuration for Line3DSeriesOption.lineStyle. Omission inherits existing values; explicit NULL clears a value.}
\usage{Line3DSeriesOptionLineStyle(`color` = .pe_missing, `lineStyle` = .pe_missing, `opacity` = .pe_missing, `width` = .pe_missing)}
\arguments{
\item{color}{The color of the line.

In addition to color strings, RGBA values represented by arrays are supported, for example:

```
// pure white
[1, 1, 1, 1]
```

When using an array representation, each channel can set a value greater than 1 to represent the color value of HDR. Native path: color. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{lineStyle}{Controls the native line style setting of Line3DSeriesOption.lineStyle. Native path: lineStyle. Native declaration: Typed nested option, target selector, or native open value as declared.. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{opacity}{The opacity of the line. Native path: opacity. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{width}{The width of the line. Native path: width. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
