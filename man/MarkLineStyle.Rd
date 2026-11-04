\name{MarkLineStyle}
\alias{MarkLineStyle}
\title{MarkLineStyle native ECharts configuration}
\description{Typed configuration for MarkLineOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{MarkLineStyle(`animation` = .pe_missing, `animationDelay` = .pe_missing, `animationDelayUpdate` = .pe_missing, `animationDuration` = .pe_missing, `animationDurationUpdate` = .pe_missing, `animationEasing` = .pe_missing, `animationEasingUpdate` = .pe_missing, `animationThreshold` = .pe_missing, `blur` = .pe_missing, `coord` = .pe_missing, `coordinateSystem` = .pe_missing, `coordinateSystemUsage` = .pe_missing, `data` = .pe_missing, `emphasis` = .pe_missing, `id` = .pe_missing, `itemStyle` = .pe_missing, `label` = .pe_missing, `lineStyle` = .pe_missing, `mainType` = .pe_missing, `name` = .pe_missing, `precision` = .pe_missing, `select` = .pe_missing, `silent` = .pe_missing, `symbol` = .pe_missing, `symbolOffset` = .pe_missing, `symbolRotate` = .pe_missing, `symbolSize` = .pe_missing, `tooltip` = .pe_missing, `type` = .pe_missing, `z` = .pe_missing, `z2` = .pe_missing, `zlevel` = .pe_missing)}
\arguments{
\item{animation}{If enable animation Native path: animation. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationDelay}{Delay of initialize animation Can be a callback to specify duration of each element Native path: animationDelay. Native declaration: (number) | (AnimationDelayCallback). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationDelayUpdate}{Delay of data update animation. Can be a callback to specify duration of each element Native path: animationDelayUpdate. Native declaration: (number) | (AnimationDelayCallback). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationDuration}{Duration of initialize animation. Can be a callback to specify duration of each element Native path: animationDuration. Native declaration: (number) | (AnimationDurationCallback). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationDurationUpdate}{Delay of data update animation. Can be a callback to specify duration of each element Native path: animationDurationUpdate. Native declaration: (number) | (AnimationDurationCallback). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationEasing}{Easing of initialize animation Native path: animationEasing. Native declaration: AnimationEasing. Literal alternatives: \{"string": ["linear", "quadraticIn", "quadraticOut", "quadraticInOut", "cubicIn", "cubicOut", "cubicInOut", "quarticIn", "quarticOut", "quarticInOut", "quinticIn", "quinticOut", "quinticInOut", "sinusoidalIn", "sinusoidalOut", "sinusoidalInOut", "exponentialIn", "exponentialOut", "exponentialInOut", "circularIn", "circularOut", "circularInOut", "elasticIn", "elasticOut", "elasticInOut", "backIn", "backOut", "backInOut", "bounceIn", "bounceOut", "bounceInOut"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationEasingUpdate}{Easing of data update animation. Native path: animationEasingUpdate. Native declaration: AnimationEasing. Literal alternatives: \{"string": ["linear", "quadraticIn", "quadraticOut", "quadraticInOut", "cubicIn", "cubicOut", "cubicInOut", "quarticIn", "quarticOut", "quarticInOut", "quinticIn", "quinticOut", "quinticInOut", "sinusoidalIn", "sinusoidalOut", "sinusoidalInOut", "exponentialIn", "exponentialOut", "exponentialInOut", "circularIn", "circularOut", "circularInOut", "elasticIn", "elasticOut", "elasticInOut", "backIn", "backOut", "backInOut", "bounceIn", "bounceOut", "bounceInOut"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationThreshold}{Disable animation when the number of elements exceeds the threshold Native path: animationThreshold. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{blur}{Blur states. Native path: blur. Native declaration: (MarkLineStateOption) & (unknown). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{coord}{Controls the native coord setting of MarkLineOption. Native path: coord. Native declaration: CoordinateSystemDataCoord. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{coordinateSystem}{Controls the native coordinate system setting of MarkLineOption. Native path: coordinateSystem. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{coordinateSystemUsage}{Controls the native coordinate system usage setting of MarkLineOption. Native path: coordinateSystemUsage. Native declaration: CoordinateSystemUsageOption. Literal alternatives: \{"string": ["data", "box"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{data}{Controls the native data setting of MarkLineOption. Native path: data. Native declaration: (MarkLine1DDataItemOption | MarkLine2DDataItemOption)[]. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{emphasis}{Emphasis states Native path: emphasis. Native declaration: (MarkLineStateOption) & (unknown) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{id}{Controls the native id setting of MarkLineOption. Native path: id. Native declaration: OptionId. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{itemStyle}{itemStyle for symbol Native path: itemStyle. Native declaration: ItemStyleOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of MarkLineOption. Native path: label. Native declaration: SeriesLineLabelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{lineStyle}{Controls the native line style setting of MarkLineOption. Native path: lineStyle. Native declaration: LineStyleOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{mainType}{Controls the native main type setting of MarkLineOption. Native path: mainType. Native declaration: 'markLine'. Literal alternatives: \{"string": ["markLine"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{name}{Controls the native name setting of MarkLineOption. Native path: name. Native declaration: OptionName. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{precision}{Precision used on statistic method Native path: precision. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{select}{Select states Native path: select. Native declaration: (MarkLineStateOption) & (unknown) & (\{
        disabled?: boolean;
    \}). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{silent}{Controls the native silent setting of MarkLineOption. Native path: silent. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbol}{Controls the native symbol setting of MarkLineOption. Native path: symbol. Native declaration: (string[]) | (string). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolOffset}{Controls the native symbol offset setting of MarkLineOption. Native path: symbolOffset. Native declaration: (number) | (string) | ((number | string)[]) | ((number | string)[][]). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolRotate}{Controls the native symbol rotate setting of MarkLineOption. Native path: symbolRotate. Native declaration: (number[]) | (number). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolSize}{Controls the native symbol size setting of MarkLineOption. Native path: symbolSize. Native declaration: (number[]) | (number). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{tooltip}{Controls the native tooltip setting of MarkLineOption. Native path: tooltip. Native declaration: (CommonTooltipOption<unknown>) & (\{
        trigger?: 'item' | 'axis' | boolean | 'none';
    \}). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{type}{Controls the native type setting of MarkLineOption. Native path: type. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{z}{Controls the native z setting of MarkLineOption. Native path: z. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{z2}{Controls the native z2 setting of MarkLineOption. Native path: z2. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{zlevel}{Controls the native zlevel setting of MarkLineOption. Native path: zlevel. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
