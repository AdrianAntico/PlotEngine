\name{LinesDataItemStyle}
\alias{LinesDataItemStyle}
\title{LinesDataItemStyle native ECharts configuration}
\description{Typed configuration for LinesDataItemOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{LinesDataItemStyle(`blur` = .pe_missing, `coords` = .pe_missing, `effect` = .pe_missing, `emphasis` = .pe_missing, `fromName` = .pe_missing, `label` = .pe_missing, `lineStyle` = .pe_missing, `name` = .pe_missing, `select` = .pe_missing, `symbol` = .pe_missing, `symbolSize` = .pe_missing, `toName` = .pe_missing, `value` = .pe_missing)}
\arguments{
\item{blur}{Blur states. Native path: blur. Native declaration: (LinesStateOption) & ((LinesStatesMixin)['blur']). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{coords}{Controls the native coords setting of LinesDataItemOption. Native path: coords. Native declaration: LinesCoords. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{effect}{Controls the native effect setting of LinesDataItemOption. Native path: effect. Native declaration: \{
        show?: boolean;
        period?: number;
        delay?: number | ((idx: number) => number);




        constantSpeed?: number;
        symbol?: string;
        symbolSize?: number | number[];
        loop?: boolean;
        roundTrip?: boolean;



        trailLength?: number;



        color?: ColorString;
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{emphasis}{Emphasis states Native path: emphasis. Native declaration: (LinesStateOption) & (DefaultStatesMixinEmphasis) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{fromName}{Controls the native from name setting of LinesDataItemOption. Native path: fromName. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of LinesDataItemOption. Native path: label. Native declaration: SeriesLineLabelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{lineStyle}{Controls the native line style setting of LinesDataItemOption. Native path: lineStyle. Native declaration: LinesLineStyleOption<((never) extends never ? never : (params: (never)) => ZRColor) | ZRColor>. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{name}{Controls the native name setting of LinesDataItemOption. Native path: name. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{select}{Select states Native path: select. Native declaration: (LinesStateOption) & ((LinesStatesMixin)['select']) & (\{
        disabled?: boolean;
    \}). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbol}{Controls the native symbol setting of LinesDataItemOption. Native path: symbol. Native declaration: (string[]) | (string). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolSize}{Controls the native symbol size setting of LinesDataItemOption. Native path: symbolSize. Native declaration: (number[]) | (number). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{toName}{Controls the native to name setting of LinesDataItemOption. Native path: toName. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{value}{Controls the native value setting of LinesDataItemOption. Native path: value. Native declaration: LinesValue. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
