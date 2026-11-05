\name{bloom}
\alias{bloom}
\title{bloom native ECharts configuration}
\description{Typed configuration for PlotEngineField\_bloom. Omission inherits existing values; explicit NULL clears a value.}
\usage{bloom(`bloomIntensity` = .pe_missing, `enable` = .pe_missing, `intensity` = .pe_missing)}
\arguments{
\item{bloomIntensity}{The intensity of the bloom. The default is 0.1. Native path: bloomIntensity. Native declaration: number. Applicable native nodes: componentPostEffectMixinOption.postEffect.bloom. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{enable}{Whether to enable the bloom effect. Native path: enable. Native declaration: boolean. Applicable native nodes: componentPostEffectMixinOption.postEffect.bloom. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{intensity}{Controls the native intensity setting of PlotEngineField_bloom. Native path: intensity. Native declaration: number. Applicable native nodes: componentPostEffectMixinOption.postEffect.bloom. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
