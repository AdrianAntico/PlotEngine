\name{BoxplotDataItemStyle}
\alias{BoxplotDataItemStyle}
\title{BoxplotDataItemStyle native ECharts configuration}
\description{Typed configuration for BoxplotDataItemOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{BoxplotDataItemStyle(`blur` = .pe_missing, `emphasis` = .pe_missing, `itemStyle` = .pe_missing, `label` = .pe_missing, `select` = .pe_missing, `value` = .pe_missing)}
\arguments{
\item{blur}{Blur states. Native path: blur. Native declaration: (BoxplotStateOption) & ((ExtraStateOption$3)['blur']). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{emphasis}{Emphasis states Native path: emphasis. Native declaration: (BoxplotStateOption) & (\{
        focus?: DefaultEmphasisFocus;
        scale?: boolean;
    \}) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{itemStyle}{Controls the native item style setting of BoxplotDataItemOption. Native path: itemStyle. Native declaration: ItemStyleOption<(never)>. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of BoxplotDataItemOption. Native path: label. Native declaration: SeriesLabelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{select}{Select states Native path: select. Native declaration: (BoxplotStateOption) & ((ExtraStateOption$3)['select']) & (\{
        disabled?: boolean;
    \}). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{value}{Controls the native value setting of BoxplotDataItemOption. Native path: value. Native declaration: BoxplotDataValue. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
