\name{parametricEquation}
\alias{parametricEquation}
\title{parametricEquation native ECharts configuration}
\description{Typed configuration for PlotEngineField\_parametricEquation. Omission inherits existing values; explicit NULL clears a value.}
\usage{parametricEquation(`u` = .pe_missing, `v` = .pe_missing, `x` = .pe_missing, `y` = .pe_missing, `z` = .pe_missing)}
\arguments{
\item{u}{The argument u. Native path: u. Native declaration: Object. Applicable native nodes: SurfaceSeriesOption.parametricEquation. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{v}{Independent variable v. Native path: v. Native declaration: Object. Applicable native nodes: SurfaceSeriesOption.parametricEquation. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{x}{x is a function for [u](option-gl.series-surface.md#equation.u), [v](option-gl.series-surface.md#equation.v).

```
(u: number, v: number) => number
``` Native path: x. Native declaration: Function. Applicable native nodes: SurfaceSeriesOption.parametricEquation. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{y}{y is a function for [u](option-gl.series-surface.md#equation.u), [v](option-gl.series-surface.md#equation.v).

```
(u: number, v: number) => number
``` Native path: y. Native declaration: Function. Applicable native nodes: SurfaceSeriesOption.parametricEquation. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{z}{z is a function for [u](option-gl.series-surface.md#equation.u), [v](option-gl.series-surface.md#equation.v).

```
(u: number, v: number) => number
``` Native path: z. Native declaration: Function. Applicable native nodes: SurfaceSeriesOption.parametricEquation. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
