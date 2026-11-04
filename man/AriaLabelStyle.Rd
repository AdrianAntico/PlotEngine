\name{AriaLabelStyle}
\alias{AriaLabelStyle}
\title{AriaLabelStyle native ECharts configuration}
\description{Typed configuration for AriaLabelOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{AriaLabelStyle(`data` = .pe_missing, `description` = .pe_missing, `enabled` = .pe_missing, `general` = .pe_missing, `series` = .pe_missing)}
\arguments{
\item{data}{Controls the native data setting of AriaLabelOption. Native path: data. Native declaration: \{
        maxCount?: number;
        allData?: string;
        partialData?: string;
        withName?: string;
        withoutName?: string;
        separator?: \{
            middle?: string;
            end?: string;
        \};
        excludeDimensionId?: number[];
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{description}{Controls the native description setting of AriaLabelOption. Native path: description. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{enabled}{Controls the native enabled setting of AriaLabelOption. Native path: enabled. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{general}{Controls the native general setting of AriaLabelOption. Native path: general. Native declaration: \{
        withTitle?: string;
        withoutTitle?: string;
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{series}{Controls the native series setting of AriaLabelOption. Native path: series. Native declaration: \{
        maxCount?: number;
        single?: \{
            prefix?: string;
            withName?: string;
            withoutName?: string;
        \};
        multiple?: \{
            prefix?: string;
            withName?: string;
            withoutName?: string;
            separator?: \{
                middle?: string;
                end?: string;
            \};
        \};
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
