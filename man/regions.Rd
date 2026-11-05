\name{regions}
\alias{regions}
\title{regions native ECharts configuration}
\description{Typed configuration for PlotEngineField\_regions. Omission inherits existing values; explicit NULL clears a value.}
\usage{regions(`emphasis` = .pe_missing, `itemStyle` = .pe_missing, `label` = .pe_missing, `name` = .pe_missing, `regionHeight` = .pe_missing, `blur` = .pe_missing, `select` = .pe_missing, `selected` = .pe_missing, `silent` = .pe_missing, `tooltip` = .pe_missing)}
\arguments{
\item{emphasis}{Setting the highlight for labels and styles for a single area. Native path: emphasis. Native declaration: Object | (GeoStateOption) & (unknown) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}). Applicable native nodes: Geo3DOption.regions, RegionOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{itemStyle}{Style settings for a single area. Native path: itemStyle. Native declaration: Object | GeoItemStyleOption. Applicable native nodes: Geo3DOption.regions, RegionOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{label}{Label settings for a single area. Native path: label. Native declaration: Object | GeoLabelOption. Applicable native nodes: Geo3DOption.regions, RegionOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{name}{The name of the corresponding map area, such as `'Guangdong'`, `'Zhejiang'`. Native path: name. Native declaration: string. Applicable native nodes: Geo3DOption.regions, RegionOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{regionHeight}{The height of the area. Different heights can be set to express the size of the data. When GeoJSON is the data of the building, this value can also be used to represent the approximate height. As shown below：

![](../../documents/asset/gl/img/city-region-height.jpg) Native path: regionHeight. Native declaration: number. Applicable native nodes: Geo3DOption.regions. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{blur}{Blur states. Native path: blur. Native declaration: (GeoStateOption) & (unknown). Applicable native nodes: RegionOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{select}{Select states Native path: select. Native declaration: (GeoStateOption) & (unknown) & (\{
        disabled?: boolean;
    \}). Applicable native nodes: RegionOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{selected}{Controls the native selected setting of PlotEngineField_regions. Native path: selected. Native declaration: boolean. Applicable native nodes: RegionOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{silent}{Controls the native silent setting of PlotEngineField_regions. Native path: silent. Native declaration: boolean. Applicable native nodes: RegionOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{tooltip}{Controls the native tooltip setting of PlotEngineField_regions. Native path: tooltip. Native declaration: CommonTooltipOption<GeoTooltipFormatterParams>. Applicable native nodes: RegionOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
