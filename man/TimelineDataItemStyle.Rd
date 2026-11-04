\name{TimelineDataItemStyle}
\alias{TimelineDataItemStyle}
\title{TimelineDataItemStyle native ECharts configuration}
\description{Typed configuration for TimelineDataItemOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{TimelineDataItemStyle(`checkpointStyle` = .pe_missing, `emphasis` = .pe_missing, `itemStyle` = .pe_missing, `label` = .pe_missing, `progress` = .pe_missing, `symbol` = .pe_missing, `symbolKeepAspect` = .pe_missing, `symbolOffset` = .pe_missing, `symbolRotate` = .pe_missing, `symbolSize` = .pe_missing, `tooltip` = .pe_missing, `value` = .pe_missing)}
\arguments{
\item{checkpointStyle}{Controls the native checkpoint style setting of TimelineDataItemOption. Native path: checkpointStyle. Native declaration: TimelineCheckpointStyle. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{emphasis}{Controls the native emphasis setting of TimelineDataItemOption. Native path: emphasis. Native declaration: \{
        itemStyle?: ItemStyleOption;
        label?: TimelineLabelOption;
        checkpointStyle?: TimelineCheckpointStyle;
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{itemStyle}{Controls the native item style setting of TimelineDataItemOption. Native path: itemStyle. Native declaration: ItemStyleOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of TimelineDataItemOption. Native path: label. Native declaration: TimelineLabelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{progress}{Controls the native progress setting of TimelineDataItemOption. Native path: progress. Native declaration: \{
        lineStyle?: TimelineLineStyleOption;
        itemStyle?: ItemStyleOption;
        label?: TimelineLabelOption;
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbol}{type of symbol, like `cirlce`, `rect`, or custom path and image. Native path: symbol. Native declaration: (string) | (never). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolKeepAspect}{Controls the native symbol keep aspect setting of TimelineDataItemOption. Native path: symbolKeepAspect. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolOffset}{Controls the native symbol offset setting of TimelineDataItemOption. Native path: symbolOffset. Native declaration: (string) | (number) | ((string | number)[]) | (never). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolRotate}{Controls the native symbol rotate setting of TimelineDataItemOption. Native path: symbolRotate. Native declaration: (number) | (never). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolSize}{Size of symbol. Native path: symbolSize. Native declaration: (number) | (number[]) | (never). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{tooltip}{Controls the native tooltip setting of TimelineDataItemOption. Native path: tooltip. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{value}{Controls the native value setting of TimelineDataItemOption. Native path: value. Native declaration: OptionDataValue. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
