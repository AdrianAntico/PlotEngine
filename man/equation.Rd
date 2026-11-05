\name{equation}
\alias{equation}
\title{equation native ECharts configuration}
\description{Typed configuration for PlotEngineField\_equation. Omission inherits existing values; explicit NULL clears a value.}
\usage{equation(`x` = .pe_missing, `y` = .pe_missing, `z` = .pe_missing)}
\arguments{
\item{x}{Independent variable x. Native path: x. Native declaration: Object. Applicable native nodes: SurfaceSeriesOption.equation. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{y}{The independent variable y. Native path: y. Native declaration: Object. Applicable native nodes: SurfaceSeriesOption.equation. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{z}{The dependent variable z.

z is a function for [x](option-gl.series-surface.md#equation.x), [y](option-gl.series-surface.md#equation.y).

```
(x: number, y: number) => number
``` Native path: z. Native declaration: Function. Applicable native nodes: SurfaceSeriesOption.equation. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
