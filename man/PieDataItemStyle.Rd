\name{PieDataItemStyle}
\alias{PieDataItemStyle}
\title{PieDataItemStyle native ECharts configuration}
\description{Typed configuration for PieDataItemOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{PieDataItemStyle(`blur` = .pe_missing, `childGroupId` = .pe_missing, `cursor` = .pe_missing, `emphasis` = .pe_missing, `groupId` = .pe_missing, `id` = .pe_missing, `itemStyle` = .pe_missing, `label` = .pe_missing, `labelLine` = .pe_missing, `name` = .pe_missing, `select` = .pe_missing, `selected` = .pe_missing, `value` = .pe_missing)}
\arguments{
\item{blur}{Blur states. Native path: blur. Native declaration: (PieStateOption) & ((ExtraStateOption)['blur']). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{childGroupId}{Controls the native child group id setting of PieDataItemOption. Native path: childGroupId. Native declaration: OptionId. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{cursor}{Controls the native cursor setting of PieDataItemOption. Native path: cursor. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{emphasis}{Emphasis states Native path: emphasis. Native declaration: (PieStateOption) & (\{
        focus?: DefaultEmphasisFocus;
        scale?: boolean;
        scaleSize?: number;
    \}) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{groupId}{Controls the native group id setting of PieDataItemOption. Native path: groupId. Native declaration: OptionId. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{id}{Controls the native id setting of PieDataItemOption. Native path: id. Native declaration: OptionId. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{itemStyle}{Controls the native item style setting of PieDataItemOption. Native path: itemStyle. Native declaration: PieItemStyleOption<(never)>. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of PieDataItemOption. Native path: label. Native declaration: PieLabelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{labelLine}{Controls the native label line setting of PieDataItemOption. Native path: labelLine. Native declaration: PieLabelLineOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{name}{Controls the native name setting of PieDataItemOption. Native path: name. Native declaration: OptionName. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{select}{Select states Native path: select. Native declaration: (PieStateOption) & ((ExtraStateOption)['select']) & (\{
        disabled?: boolean;
    \}). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{selected}{Controls the native selected setting of PieDataItemOption. Native path: selected. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{value}{Controls the native value setting of PieDataItemOption. Native path: value. Native declaration: ((OptionDataValueNumeric)[]) | (OptionDataValueNumeric). Literal alternatives: \{"string": ["-"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
