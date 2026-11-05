\name{SSAO}
\alias{SSAO}
\title{SSAO native ECharts configuration}
\description{Typed configuration for PlotEngineField\_SSAO. Omission inherits existing values; explicit NULL clears a value.}
\usage{SSAO(`enable` = .pe_missing, `intensity` = .pe_missing, `quality` = .pe_missing, `radius` = .pe_missing)}
\arguments{
\item{enable}{Whether to enable SSAO (screen space ambient occlusion). Not enabled by default. Native path: enable. Native declaration: boolean. Applicable native nodes: componentPostEffectMixinOption.postEffect.SSAO. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{intensity}{The intensity of SSAO (screen space ambient occlusion). The larger the value, the darker the color. Native path: intensity. Native declaration: number. Applicable native nodes: componentPostEffectMixinOption.postEffect.SSAO. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{quality}{The quality of SSAO (screen space ambient occlusion). Supporting`'low'`, `'medium'`, `'high'`, `'ultra'` Native path: quality. Native declaration: string. Applicable native nodes: componentPostEffectMixinOption.postEffect.SSAO. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{radius}{The radius of the SSAO (screen space ambient occlusion). The larger the radius, the more natural the effect, but you need to set a higher `'quality'`.

The following example is the difference between a smaller and larger radius:

![](../../documents/asset/gl/img/geo-ssao-small-radius.png "Radius: 1") ![](../../documents/asset/gl/img/geo-ssao-large-radius.png "Radius: 10") Native path: radius. Native declaration: number. Applicable native nodes: componentPostEffectMixinOption.postEffect.SSAO. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
