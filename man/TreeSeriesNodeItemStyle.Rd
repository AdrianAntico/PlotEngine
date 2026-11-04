\name{TreeSeriesNodeItemStyle}
\alias{TreeSeriesNodeItemStyle}
\title{TreeSeriesNodeItemStyle native ECharts configuration}
\description{Typed configuration for TreeSeriesNodeItemOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{TreeSeriesNodeItemStyle(`blur` = .pe_missing, `childGroupId` = .pe_missing, `children` = .pe_missing, `collapsed` = .pe_missing, `emphasis` = .pe_missing, `groupId` = .pe_missing, `id` = .pe_missing, `itemStyle` = .pe_missing, `label` = .pe_missing, `lineStyle` = .pe_missing, `link` = .pe_missing, `name` = .pe_missing, `select` = .pe_missing, `selected` = .pe_missing, `symbol` = .pe_missing, `symbolKeepAspect` = .pe_missing, `symbolOffset` = .pe_missing, `symbolRotate` = .pe_missing, `symbolSize` = .pe_missing, `target` = .pe_missing, `value` = .pe_missing)}
\arguments{
\item{blur}{Blur states. Native path: blur. Native declaration: (TreeSeriesStateOption<CallbackDataParams>) & ((TreeStatesMixin)['blur']). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{childGroupId}{Controls the native child group id setting of TreeSeriesNodeItemOption. Native path: childGroupId. Native declaration: OptionId. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{children}{Controls the native children setting of TreeSeriesNodeItemOption. Native path: children. Native declaration: TreeSeriesNodeItemOption[]. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{collapsed}{Controls the native collapsed setting of TreeSeriesNodeItemOption. Native path: collapsed. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{emphasis}{Emphasis states Native path: emphasis. Native declaration: (TreeSeriesStateOption<CallbackDataParams>) & (\{
        focus?: DefaultEmphasisFocus | 'ancestor' | 'descendant' | 'relative';
        scale?: boolean;
    \}) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{groupId}{Controls the native group id setting of TreeSeriesNodeItemOption. Native path: groupId. Native declaration: OptionId. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{id}{Controls the native id setting of TreeSeriesNodeItemOption. Native path: id. Native declaration: OptionId. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{itemStyle}{Controls the native item style setting of TreeSeriesNodeItemOption. Native path: itemStyle. Native declaration: ItemStyleOption<(CallbackDataParams)>. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of TreeSeriesNodeItemOption. Native path: label. Native declaration: SeriesLabelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{lineStyle}{Line style of the edge between node and it's parent. Native path: lineStyle. Native declaration: CurveLineStyleOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{link}{Controls the native link setting of TreeSeriesNodeItemOption. Native path: link. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{name}{Controls the native name setting of TreeSeriesNodeItemOption. Native path: name. Native declaration: OptionName. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{select}{Select states Native path: select. Native declaration: (TreeSeriesStateOption<CallbackDataParams>) & ((TreeStatesMixin)['select']) & (\{
        disabled?: boolean;
    \}). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{selected}{Controls the native selected setting of TreeSeriesNodeItemOption. Native path: selected. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbol}{type of symbol, like `cirlce`, `rect`, or custom path and image. Native path: symbol. Native declaration: (string) | ((CallbackDataParams) extends never ? never : SymbolCallback<(CallbackDataParams)>). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolKeepAspect}{Controls the native symbol keep aspect setting of TreeSeriesNodeItemOption. Native path: symbolKeepAspect. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolOffset}{Controls the native symbol offset setting of TreeSeriesNodeItemOption. Native path: symbolOffset. Native declaration: (string) | (number) | ((string | number)[]) | ((CallbackDataParams) extends never ? never : SymbolOffsetCallback<(CallbackDataParams)>). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolRotate}{Controls the native symbol rotate setting of TreeSeriesNodeItemOption. Native path: symbolRotate. Native declaration: (number) | ((CallbackDataParams) extends never ? never : SymbolRotateCallback<(CallbackDataParams)>). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolSize}{Size of symbol. Native path: symbolSize. Native declaration: (number) | (number[]) | ((CallbackDataParams) extends never ? never : SymbolSizeCallback<(CallbackDataParams)>). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{target}{Controls the native target setting of TreeSeriesNodeItemOption. Native path: target. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{value}{Controls the native value setting of TreeSeriesNodeItemOption. Native path: value. Native declaration: ((OptionDataValue)[]) | (OptionDataValue). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
