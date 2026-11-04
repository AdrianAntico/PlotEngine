\name{ScatterDataItemStyle}
\alias{ScatterDataItemStyle}
\title{ScatterDataItemStyle native ECharts configuration}
\description{Typed configuration for ScatterDataItemOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{ScatterDataItemStyle(`blur` = .pe_missing, `childGroupId` = .pe_missing, `emphasis` = .pe_missing, `groupId` = .pe_missing, `id` = .pe_missing, `itemStyle` = .pe_missing, `label` = .pe_missing, `name` = .pe_missing, `select` = .pe_missing, `selected` = .pe_missing, `symbol` = .pe_missing, `symbolKeepAspect` = .pe_missing, `symbolOffset` = .pe_missing, `symbolRotate` = .pe_missing, `symbolSize` = .pe_missing, `value` = .pe_missing)}
\arguments{
\item{blur}{Blur states. Native path: blur. Native declaration: (ScatterStateOption) & ((ScatterStatesOptionMixin)['blur']). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{childGroupId}{Controls the native child group id setting of ScatterDataItemOption. Native path: childGroupId. Native declaration: OptionId. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{emphasis}{Emphasis states Native path: emphasis. Native declaration: (ScatterStateOption) & (\{
        focus?: DefaultEmphasisFocus;
        scale?: boolean | number;
    \}) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{groupId}{Controls the native group id setting of ScatterDataItemOption. Native path: groupId. Native declaration: OptionId. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{id}{Controls the native id setting of ScatterDataItemOption. Native path: id. Native declaration: OptionId. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{itemStyle}{Controls the native item style setting of ScatterDataItemOption. Native path: itemStyle. Native declaration: ItemStyleOption<(never)>. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of ScatterDataItemOption. Native path: label. Native declaration: SeriesLabelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{name}{Controls the native name setting of ScatterDataItemOption. Native path: name. Native declaration: OptionName. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{select}{Select states Native path: select. Native declaration: (ScatterStateOption) & ((ScatterStatesOptionMixin)['select']) & (\{
        disabled?: boolean;
    \}). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{selected}{Controls the native selected setting of ScatterDataItemOption. Native path: selected. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbol}{type of symbol, like `cirlce`, `rect`, or custom path and image. Native path: symbol. Native declaration: (string) | (never). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolKeepAspect}{Controls the native symbol keep aspect setting of ScatterDataItemOption. Native path: symbolKeepAspect. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolOffset}{Controls the native symbol offset setting of ScatterDataItemOption. Native path: symbolOffset. Native declaration: (string) | (number) | ((string | number)[]) | (never). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolRotate}{Controls the native symbol rotate setting of ScatterDataItemOption. Native path: symbolRotate. Native declaration: (number) | (never). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolSize}{Size of symbol. Native path: symbolSize. Native declaration: (number) | (number[]) | (never). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{value}{Controls the native value setting of ScatterDataItemOption. Native path: value. Native declaration: ((OptionDataValue)[]) | (OptionDataValue). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
