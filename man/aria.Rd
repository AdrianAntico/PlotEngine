\name{aria}
\alias{aria}
\title{aria native ECharts configuration}
\description{Typed configuration for PlotEngineField\_aria. Omission inherits existing values; explicit NULL clears a value.}
\usage{aria(`data` = .pe_missing, `decal` = .pe_missing, `description` = .pe_missing, `enabled` = .pe_missing, `general` = .pe_missing, `label` = .pe_missing, `mainType` = .pe_missing, `series` = .pe_missing)}
\arguments{
\item{data}{Controls the native data setting of PlotEngineField_aria. Native path: data. Native declaration: \{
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
    \}. Applicable native nodes: AriaOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{decal}{Controls the native decal setting of PlotEngineField_aria. Native path: decal. Native declaration: \{
        show?: boolean;
        decals?: DecalObject | DecalObject[];
    \}. Applicable native nodes: AriaOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{description}{Controls the native description setting of PlotEngineField_aria. Native path: description. Native declaration: string. Applicable native nodes: AriaOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{enabled}{Controls the native enabled setting of PlotEngineField_aria. Native path: enabled. Native declaration: boolean. Applicable native nodes: AriaOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{general}{Controls the native general setting of PlotEngineField_aria. Native path: general. Native declaration: \{
        withTitle?: string;
        withoutTitle?: string;
    \}. Applicable native nodes: AriaOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of PlotEngineField_aria. Native path: label. Native declaration: AriaLabelOption. Applicable native nodes: AriaOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{mainType}{Controls the native main type setting of PlotEngineField_aria. Native path: mainType. Native declaration: 'aria'. Literal alternatives: \{"string": ["aria"]\}. Other declared type alternatives remain available. Applicable native nodes: AriaOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{series}{Controls the native series setting of PlotEngineField_aria. Native path: series. Native declaration: \{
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
    \}. Applicable native nodes: AriaOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
