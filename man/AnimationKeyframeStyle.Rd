\name{AnimationKeyframeStyle}
\alias{AnimationKeyframeStyle}
\title{AnimationKeyframeStyle native ECharts configuration}
\description{Typed configuration for AnimationKeyframe. Omission inherits existing values; explicit NULL clears a value.}
\usage{AnimationKeyframeStyle(`easing` = .pe_missing, `percent` = .pe_missing)}
\arguments{
\item{easing}{Controls the native easing setting of AnimationKeyframe. Native path: easing. Native declaration: AnimationEasing. Literal alternatives: \{"string": ["linear", "quadraticIn", "quadraticOut", "quadraticInOut", "cubicIn", "cubicOut", "cubicInOut", "quarticIn", "quarticOut", "quarticInOut", "quinticIn", "quinticOut", "quinticInOut", "sinusoidalIn", "sinusoidalOut", "sinusoidalInOut", "exponentialIn", "exponentialOut", "exponentialInOut", "circularIn", "circularOut", "circularInOut", "elasticIn", "elasticOut", "elasticInOut", "backIn", "backOut", "backInOut", "bounceIn", "bounceOut", "bounceInOut"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{percent}{Controls the native percent setting of AnimationKeyframe. Native path: percent. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
