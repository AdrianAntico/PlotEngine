\name{temporalSuperSampling}
\alias{temporalSuperSampling}
\title{temporalSuperSampling native ECharts configuration}
\description{Typed configuration for PlotEngineField\_temporalSuperSampling. Omission inherits existing values; explicit NULL clears a value.}
\usage{temporalSuperSampling(`enable` = .pe_missing)}
\arguments{
\item{enable}{Whether to enable temporal supersampling. By default, temporal supersampling is also turned on synchronously when [postEffect](option-gl.series-map3D.md#postEffect) is turned on. Native path: enable. Native declaration: boolean. Applicable native nodes: componentPostEffectMixinOption.temporalSuperSampling. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
