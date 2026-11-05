\name{keyframeAnimation}
\alias{keyframeAnimation}
\title{keyframeAnimation native ECharts configuration}
\description{Typed configuration for PlotEngineField\_keyframeAnimation. Omission inherits existing values; explicit NULL clears a value.}
\usage{keyframeAnimation(`delay` = .pe_missing, `duration` = .pe_missing, `easing` = .pe_missing, `keyframes` = .pe_missing, `loop` = .pe_missing)}
\arguments{
\item{delay}{Controls the native delay setting of PlotEngineField_keyframeAnimation. Native path: delay. Native declaration: number. Applicable native nodes: ElementKeyframeAnimationOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{duration}{Controls the native duration setting of PlotEngineField_keyframeAnimation. Native path: duration. Native declaration: number. Applicable native nodes: ElementKeyframeAnimationOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{easing}{Controls the native easing setting of PlotEngineField_keyframeAnimation. Native path: easing. Native declaration: AnimationEasing. Literal alternatives: \{"string": ["linear", "quadraticIn", "quadraticOut", "quadraticInOut", "cubicIn", "cubicOut", "cubicInOut", "quarticIn", "quarticOut", "quarticInOut", "quinticIn", "quinticOut", "quinticInOut", "sinusoidalIn", "sinusoidalOut", "sinusoidalInOut", "exponentialIn", "exponentialOut", "exponentialInOut", "circularIn", "circularOut", "circularInOut", "elasticIn", "elasticOut", "elasticInOut", "backIn", "backOut", "backInOut", "bounceIn", "bounceOut", "bounceInOut"]\}. Other declared type alternatives remain available. Applicable native nodes: ElementKeyframeAnimationOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{keyframes}{Controls the native keyframes setting of PlotEngineField_keyframeAnimation. Native path: keyframes. Native declaration: AnimationKeyframe<(Record<string, any>)>[]. Applicable native nodes: ElementKeyframeAnimationOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{loop}{Controls the native loop setting of PlotEngineField_keyframeAnimation. Native path: loop. Native declaration: boolean. Applicable native nodes: ElementKeyframeAnimationOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
