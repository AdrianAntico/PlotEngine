\name{ElementKeyframeAnimationStyle}
\alias{ElementKeyframeAnimationStyle}
\title{ElementKeyframeAnimationStyle native ECharts configuration}
\description{Typed configuration for ElementKeyframeAnimationOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{ElementKeyframeAnimationStyle(`delay` = .pe_missing, `duration` = .pe_missing, `easing` = .pe_missing, `keyframes` = .pe_missing, `loop` = .pe_missing)}
\arguments{
\item{delay}{Controls the native delay setting of ElementKeyframeAnimationOption. Native path: delay. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{duration}{Controls the native duration setting of ElementKeyframeAnimationOption. Native path: duration. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{easing}{Controls the native easing setting of ElementKeyframeAnimationOption. Native path: easing. Native declaration: AnimationEasing. Literal alternatives: \{"string": ["linear", "quadraticIn", "quadraticOut", "quadraticInOut", "cubicIn", "cubicOut", "cubicInOut", "quarticIn", "quarticOut", "quarticInOut", "quinticIn", "quinticOut", "quinticInOut", "sinusoidalIn", "sinusoidalOut", "sinusoidalInOut", "exponentialIn", "exponentialOut", "exponentialInOut", "circularIn", "circularOut", "circularInOut", "elasticIn", "elasticOut", "elasticInOut", "backIn", "backOut", "backInOut", "bounceIn", "bounceOut", "bounceInOut"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{keyframes}{Controls the native keyframes setting of ElementKeyframeAnimationOption. Native path: keyframes. Native declaration: AnimationKeyframe<(Record<string, any>)>[]. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{loop}{Controls the native loop setting of ElementKeyframeAnimationOption. Native path: loop. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
