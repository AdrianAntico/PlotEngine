\name{AriaStyle}
\alias{AriaStyle}
\title{AriaStyle native ECharts configuration}
\description{Typed configuration for AriaOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{AriaStyle(`data` = .pe_missing, `decal` = .pe_missing, `description` = .pe_missing, `enabled` = .pe_missing, `general` = .pe_missing, `label` = .pe_missing, `mainType` = .pe_missing, `series` = .pe_missing)}
\arguments{
\item{data}{Controls the native data setting of AriaOption. Native path: data. Native declaration: \{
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
\item{decal}{Controls the native decal setting of AriaOption. Native path: decal. Native declaration: \{
        show?: boolean;
        decals?: DecalObject | DecalObject[];
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{description}{Controls the native description setting of AriaOption. Native path: description. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{enabled}{Controls the native enabled setting of AriaOption. Native path: enabled. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{general}{Controls the native general setting of AriaOption. Native path: general. Native declaration: \{
        withTitle?: string;
        withoutTitle?: string;
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of AriaOption. Native path: label. Native declaration: AriaLabelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{mainType}{Controls the native main type setting of AriaOption. Native path: mainType. Native declaration: 'aria'. Literal alternatives: \{"string": ["aria"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{series}{Controls the native series setting of AriaOption. Native path: series. Native declaration: \{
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
