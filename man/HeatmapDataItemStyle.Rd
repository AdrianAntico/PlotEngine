\name{HeatmapDataItemStyle}
\alias{HeatmapDataItemStyle}
\title{HeatmapDataItemStyle native ECharts configuration}
\description{Typed configuration for HeatmapDataItemOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{HeatmapDataItemStyle(`blur` = .pe_missing, `emphasis` = .pe_missing, `itemStyle` = .pe_missing, `label` = .pe_missing, `select` = .pe_missing, `value` = .pe_missing)}
\arguments{
\item{blur}{Blur states. Native path: blur. Native declaration: (HeatmapStateOption) & ((HeatmapStatesMixin)['blur']). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{emphasis}{Emphasis states Native path: emphasis. Native declaration: (HeatmapStateOption) & (DefaultStatesMixinEmphasis) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{itemStyle}{Controls the native item style setting of HeatmapDataItemOption. Native path: itemStyle. Native declaration: (ItemStyleOption<(never)>) & (\{
        borderRadius?: number | number[];
    \}). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of HeatmapDataItemOption. Native path: label. Native declaration: SeriesLabelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{select}{Select states Native path: select. Native declaration: (HeatmapStateOption) & ((HeatmapStatesMixin)['select']) & (\{
        disabled?: boolean;
    \}). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{value}{Controls the native value setting of HeatmapDataItemOption. Native path: value. Native declaration: HeatmapDataValue. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
