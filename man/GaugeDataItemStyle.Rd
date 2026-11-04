\name{GaugeDataItemStyle}
\alias{GaugeDataItemStyle}
\title{GaugeDataItemStyle native ECharts configuration}
\description{Typed configuration for GaugeDataItemOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{GaugeDataItemStyle(`blur` = .pe_missing, `detail` = .pe_missing, `emphasis` = .pe_missing, `itemStyle` = .pe_missing, `name` = .pe_missing, `pointer` = .pe_missing, `progress` = .pe_missing, `select` = .pe_missing, `title` = .pe_missing, `value` = .pe_missing)}
\arguments{
\item{blur}{Blur states. Native path: blur. Native declaration: (GaugeStateOption<CallbackDataParams>) & ((GaugeStatesMixin)['blur']). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{detail}{Controls the native detail setting of GaugeDataItemOption. Native path: detail. Native declaration: DetailOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{emphasis}{Emphasis states Native path: emphasis. Native declaration: (GaugeStateOption<CallbackDataParams>) & (DefaultStatesMixinEmphasis) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{itemStyle}{Controls the native item style setting of GaugeDataItemOption. Native path: itemStyle. Native declaration: ItemStyleOption<(never)>. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{name}{Controls the native name setting of GaugeDataItemOption. Native path: name. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{pointer}{Controls the native pointer setting of GaugeDataItemOption. Native path: pointer. Native declaration: PointerOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{progress}{Controls the native progress setting of GaugeDataItemOption. Native path: progress. Native declaration: ProgressOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{select}{Select states Native path: select. Native declaration: (GaugeStateOption<CallbackDataParams>) & ((GaugeStatesMixin)['select']) & (\{
        disabled?: boolean;
    \}). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{title}{Controls the native title setting of GaugeDataItemOption. Native path: title. Native declaration: TitleOption$1. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{value}{Controls the native value setting of GaugeDataItemOption. Native path: value. Native declaration: OptionDataValueNumeric. Literal alternatives: \{"string": ["-"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
