\name{depthOfField}
\alias{depthOfField}
\title{depthOfField native ECharts configuration}
\description{Typed configuration for PlotEngineField\_depthOfField. Omission inherits existing values; explicit NULL clears a value.}
\usage{depthOfField(`blurRadius` = .pe_missing, `enable` = .pe_missing, `focalDistance` = .pe_missing, `focalRange` = .pe_missing, `fstop` = .pe_missing, `quality` = .pe_missing)}
\arguments{
\item{blurRadius}{Blur radius outside the focus.

The difference blur effect between the different radius.

![](../../documents/asset/gl/img/geo-dof-small.png "blurSize: 3") ![](../../documents/asset/gl/img/geo-dof-large.png "blurSize: 10") Native path: blurRadius. Native declaration: number. Applicable native nodes: componentPostEffectMixinOption.postEffect.depthOfField. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{enable}{Whether to enable the depth of field. Native path: enable. Native declaration: boolean. Applicable native nodes: componentPostEffectMixinOption.postEffect.depthOfField. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{focalDistance}{The initial focus distance. The user can click on the area to automatically focus. Native path: focalDistance. Native declaration: boolean. Applicable native nodes: componentPostEffectMixinOption.postEffect.depthOfField. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{focalRange}{The size of the in-focus area. The objects in this range are completely clear and there is no blurring. Native path: focalRange. Native declaration: boolean. Applicable native nodes: componentPostEffectMixinOption.postEffect.depthOfField. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{fstop}{\eqn{\backslash}[F value\eqn{\backslash}] of the lens ([https://zh.wikipedia.org/wiki/\%E7\%84\%A6\%E6\%AF\%94)](https://zh.wikipedia.org/wiki/\%E7\%84\%A6\%E6\%AF\%94\eqn{\backslash})), the smaller the value, the shallower the depth of field. Native path: fstop. Native declaration: number. Applicable native nodes: componentPostEffectMixinOption.postEffect.depthOfField. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{quality}{Controls the native quality setting of PlotEngineField_depthOfField. Native path: quality. Native declaration: string. Applicable native nodes: componentPostEffectMixinOption.postEffect.depthOfField. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
