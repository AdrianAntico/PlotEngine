\name{SurfaceSeriesOptionEquationStyle}
\alias{SurfaceSeriesOptionEquationStyle}
\title{SurfaceSeriesOptionEquationStyle native ECharts configuration}
\description{Typed configuration for SurfaceSeriesOption.equation. Omission inherits existing values; explicit NULL clears a value.}
\usage{SurfaceSeriesOptionEquationStyle(`x` = .pe_missing, `y` = .pe_missing, `z` = .pe_missing)}
\arguments{
\item{x}{Independent variable x. Native path: x. Native declaration: Object. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{y}{The independent variable y. Native path: y. Native declaration: Object. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{z}{The dependent variable z.

z is a function for [x](option-gl.series-surface.md#equation.x), [y](option-gl.series-surface.md#equation.y).

```
(x: number, y: number) => number
``` Native path: z. Native declaration: Function. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
