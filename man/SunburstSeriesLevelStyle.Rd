\name{SunburstSeriesLevelStyle}
\alias{SunburstSeriesLevelStyle}
\title{SunburstSeriesLevelStyle native ECharts configuration}
\description{Typed configuration for SunburstSeriesLevelOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{SunburstSeriesLevelStyle(`blur` = .pe_missing, `emphasis` = .pe_missing, `highlight` = .pe_missing, `itemStyle` = .pe_missing, `label` = .pe_missing, `r` = .pe_missing, `r0` = .pe_missing, `radius` = .pe_missing, `select` = .pe_missing)}
\arguments{
\item{blur}{Blur states. Native path: blur. Native declaration: StateOption & StatesMixin['blur']. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{emphasis}{Emphasis states Native path: emphasis. Native declaration: StateOption & StatesMixin['emphasis'] & \{
           
                                               
          
                                                                     
                                                 
                                  
          
                                           
           
        blurScope?: BlurScope;
           
                                         
           
        disabled?: boolean;
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{highlight}{Controls the native highlight setting of SunburstSeriesLevelOption. Native path: highlight. Native declaration: \{
        itemStyle?: SunburstItemStyleOption;
        label?: SunburstLabelOption;
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{itemStyle}{Controls the native item style setting of SunburstSeriesLevelOption. Native path: itemStyle. Native declaration: SunburstItemStyleOption<TCbParams>. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of SunburstSeriesLevelOption. Native path: label. Native declaration: SunburstLabelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{r}{@deprecated use radius instead Native path: r. Native declaration: number | string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{r0}{@deprecated use radius instead Native path: r0. Native declaration: number | string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{radius}{Controls the native radius setting of SunburstSeriesLevelOption. Native path: radius. Native declaration: (number | string)[]. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{select}{Select states Native path: select. Native declaration: StateOption & StatesMixin['select'] & \{
        disabled?: boolean;
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
