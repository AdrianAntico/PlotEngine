\name{PictorialBarDataItemStyle}
\alias{PictorialBarDataItemStyle}
\title{PictorialBarDataItemStyle native ECharts configuration}
\description{Typed configuration for PictorialBarDataItemOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{PictorialBarDataItemStyle(`animation` = .pe_missing, `animationDelay` = .pe_missing, `animationDelayUpdate` = .pe_missing, `animationDuration` = .pe_missing, `animationDurationUpdate` = .pe_missing, `animationEasing` = .pe_missing, `animationEasingUpdate` = .pe_missing, `animationThreshold` = .pe_missing, `blur` = .pe_missing, `childGroupId` = .pe_missing, `cursor` = .pe_missing, `emphasis` = .pe_missing, `groupId` = .pe_missing, `id` = .pe_missing, `itemStyle` = .pe_missing, `label` = .pe_missing, `name` = .pe_missing, `select` = .pe_missing, `selected` = .pe_missing, `symbol` = .pe_missing, `symbolBoundingData` = .pe_missing, `symbolClip` = .pe_missing, `symbolMargin` = .pe_missing, `symbolOffset` = .pe_missing, `symbolPatternSize` = .pe_missing, `symbolPosition` = .pe_missing, `symbolRepeat` = .pe_missing, `symbolRepeatDirection` = .pe_missing, `symbolRotate` = .pe_missing, `symbolSize` = .pe_missing, `value` = .pe_missing, `z` = .pe_missing)}
\arguments{
\item{animation}{If enable animation Native path: animation. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationDelay}{Delay of initialize animation Can be a callback to specify duration of each element Native path: animationDelay. Native declaration: (number) | (AnimationDelayCallback). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationDelayUpdate}{Delay of data update animation. Can be a callback to specify duration of each element Native path: animationDelayUpdate. Native declaration: (number) | (AnimationDelayCallback). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationDuration}{Duration of initialize animation. Can be a callback to specify duration of each element Native path: animationDuration. Native declaration: (number) | (AnimationDurationCallback). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationDurationUpdate}{Delay of data update animation. Can be a callback to specify duration of each element Native path: animationDurationUpdate. Native declaration: (number) | (AnimationDurationCallback). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationEasing}{Easing of initialize animation Native path: animationEasing. Native declaration: AnimationEasing. Literal alternatives: \{"string": ["linear", "quadraticIn", "quadraticOut", "quadraticInOut", "cubicIn", "cubicOut", "cubicInOut", "quarticIn", "quarticOut", "quarticInOut", "quinticIn", "quinticOut", "quinticInOut", "sinusoidalIn", "sinusoidalOut", "sinusoidalInOut", "exponentialIn", "exponentialOut", "exponentialInOut", "circularIn", "circularOut", "circularInOut", "elasticIn", "elasticOut", "elasticInOut", "backIn", "backOut", "backInOut", "bounceIn", "bounceOut", "bounceInOut"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationEasingUpdate}{Easing of data update animation. Native path: animationEasingUpdate. Native declaration: AnimationEasing. Literal alternatives: \{"string": ["linear", "quadraticIn", "quadraticOut", "quadraticInOut", "cubicIn", "cubicOut", "cubicInOut", "quarticIn", "quarticOut", "quarticInOut", "quinticIn", "quinticOut", "quinticInOut", "sinusoidalIn", "sinusoidalOut", "sinusoidalInOut", "exponentialIn", "exponentialOut", "exponentialInOut", "circularIn", "circularOut", "circularInOut", "elasticIn", "elasticOut", "elasticInOut", "backIn", "backOut", "backInOut", "bounceIn", "bounceOut", "bounceInOut"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationThreshold}{Disable animation when the number of elements exceeds the threshold Native path: animationThreshold. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{blur}{Blur states. Native path: blur. Native declaration: (PictorialBarStateOption) & ((ExtraStateOption$5)['blur']). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{childGroupId}{Controls the native child group id setting of PictorialBarDataItemOption. Native path: childGroupId. Native declaration: OptionId. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{cursor}{Controls the native cursor setting of PictorialBarDataItemOption. Native path: cursor. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{emphasis}{Emphasis states Native path: emphasis. Native declaration: (PictorialBarStateOption) & (\{
        focus?: DefaultEmphasisFocus;
        scale?: boolean;
    \}) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{groupId}{Controls the native group id setting of PictorialBarDataItemOption. Native path: groupId. Native declaration: OptionId. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{id}{Controls the native id setting of PictorialBarDataItemOption. Native path: id. Native declaration: OptionId. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{itemStyle}{Controls the native item style setting of PictorialBarDataItemOption. Native path: itemStyle. Native declaration: ItemStyleOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of PictorialBarDataItemOption. Native path: label. Native declaration: SeriesLabelOption<CallbackDataParams, \{
        positionExtra: 'outside';
    \}>. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{name}{Controls the native name setting of PictorialBarDataItemOption. Native path: name. Native declaration: OptionName. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{select}{Select states Native path: select. Native declaration: (PictorialBarStateOption) & ((ExtraStateOption$5)['select']) & (\{
        disabled?: boolean;
    \}). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{selected}{Controls the native selected setting of PictorialBarDataItemOption. Native path: selected. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbol}{Customized bar shape Native path: symbol. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolBoundingData}{It will define the size of graphic elements. Native path: symbolBoundingData. Native declaration: (number) | (number[]). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolClip}{Controls the native symbol clip setting of PictorialBarDataItemOption. Native path: symbolClip. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolMargin}{start margin and end margin. Can be a number or a percent string relative to symbolSize. Auto margin by default. Native path: symbolMargin. Native declaration: ((number | string)[]) | (number) | (string). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolOffset}{Can be percent offset relative to the symbolSize Native path: symbolOffset. Native declaration: ((number | string)[]) | (number) | (string). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolPatternSize}{Controls the native symbol pattern size setting of PictorialBarDataItemOption. Native path: symbolPatternSize. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolPosition}{Default to be auto Native path: symbolPosition. Native declaration: ('start') | ('end') | ('center'). Literal alternatives: \{"string": ["start", "end", "center"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolRepeat}{true: means auto calculate repeat times and cut by data. a number: specifies repeat times, and do not cut by data. 'fixed': means auto calculate repeat times but do not cut by data. Otherwise means no repeat Native path: symbolRepeat. Native declaration: (boolean) | (number) | ('fixed'). Literal alternatives: \{"string": ["fixed"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolRepeatDirection}{From start to end or end to start. Native path: symbolRepeatDirection. Native declaration: ('start') | ('end'). Literal alternatives: \{"string": ["start", "end"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolRotate}{Controls the native symbol rotate setting of PictorialBarDataItemOption. Native path: symbolRotate. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolSize}{Can be ['100\%', '100\%'], null means auto. The percent will be relative to category width. If no repeat. Will be relative to symbolBoundingData. Native path: symbolSize. Native declaration: ((number | string)[]) | (number) | (string). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{value}{Controls the native value setting of PictorialBarDataItemOption. Native path: value. Native declaration: ((OptionDataValue)[]) | (OptionDataValue). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{z}{Controls the native z setting of PictorialBarDataItemOption. Native path: z. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
