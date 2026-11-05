\name{levels}
\alias{levels}
\title{levels native ECharts configuration}
\description{Typed configuration for PlotEngineField\_levels. Omission inherits existing values; explicit NULL clears a value.}
\usage{levels(`levelSize` = .pe_missing, `depth` = .pe_missing, `itemStyle` = .pe_missing, `label` = .pe_missing, `lineStyle` = .pe_missing, `blur` = .pe_missing, `emphasis` = .pe_missing, `highlight` = .pe_missing, `r` = .pe_missing, `r0` = .pe_missing, `radius` = .pe_missing, `select` = .pe_missing, `childrenVisibleMin` = .pe_missing, `color` = .pe_missing, `colorAlpha` = .pe_missing, `colorMappingBy` = .pe_missing, `colorSaturation` = .pe_missing, `decal` = .pe_missing, `upperLabel` = .pe_missing, `visibleMin` = .pe_missing, `visualDimension` = .pe_missing, `visualMax` = .pe_missing, `visualMin` = .pe_missing)}
\arguments{
\item{levelSize}{Controls the native level size setting of PlotEngineField_levels. Native path: levelSize. Native declaration: PositionSizeOption. Applicable native nodes: MatrixDimensionLevelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{depth}{Controls the native depth setting of PlotEngineField_levels. Native path: depth. Native declaration: number. Applicable native nodes: SankeyLevelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{itemStyle}{Controls the native item style setting of PlotEngineField_levels. Native path: itemStyle. Native declaration: ItemStyleOption<(never)> | SunburstItemStyleOption<(SunburstDataParams)> | TreemapSeriesItemStyleOption<(never)>. Applicable native nodes: SankeyLevelOption, SunburstSeriesLevelOption, TreemapSeriesLevelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of PlotEngineField_levels. Native path: label. Native declaration: SeriesLabelOption | SunburstLabelOption | TreemapSeriesLabelOption. Applicable native nodes: SankeyLevelOption, SunburstSeriesLevelOption, TreemapSeriesLevelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{lineStyle}{Controls the native line style setting of PlotEngineField_levels. Native path: lineStyle. Native declaration: SankeyEdgeStyleOption. Applicable native nodes: SankeyLevelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{blur}{Blur states. Native path: blur. Native declaration: (SunburstStateOption<SunburstDataParams>) & ((SunburstStatesMixin)['blur']) | (TreemapStateOption) & ((ExtraStateOption$1)['blur']). Applicable native nodes: SunburstSeriesLevelOption, TreemapSeriesLevelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{emphasis}{Emphasis states Native path: emphasis. Native declaration: (SunburstStateOption<SunburstDataParams>) & (\{
        focus?: DefaultEmphasisFocus | 'descendant' | 'ancestor' | 'relative';
    \}) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}) | (TreemapStateOption) & (\{
        focus?: DefaultEmphasisFocus | 'descendant' | 'ancestor';
    \}) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}). Applicable native nodes: SunburstSeriesLevelOption, TreemapSeriesLevelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{highlight}{Controls the native highlight setting of PlotEngineField_levels. Native path: highlight. Native declaration: \{
        itemStyle?: SunburstItemStyleOption;
        label?: SunburstLabelOption;
    \}. Applicable native nodes: SunburstSeriesLevelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{r}{@deprecated use radius instead Native path: r. Native declaration: (number) | (string). Applicable native nodes: SunburstSeriesLevelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{r0}{@deprecated use radius instead Native path: r0. Native declaration: (number) | (string). Applicable native nodes: SunburstSeriesLevelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{radius}{Controls the native radius setting of PlotEngineField_levels. Native path: radius. Native declaration: (number | string)[]. Applicable native nodes: SunburstSeriesLevelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{select}{Select states Native path: select. Native declaration: (SunburstStateOption<SunburstDataParams>) & ((SunburstStatesMixin)['select']) & (\{
        disabled?: boolean;
    \}) | (TreemapStateOption) & ((ExtraStateOption$1)['select']) & (\{
        disabled?: boolean;
    \}). Applicable native nodes: SunburstSeriesLevelOption, TreemapSeriesLevelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{childrenVisibleMin}{Children will not be shown when area size of a node is smaller than this value (unit: px square). Native path: childrenVisibleMin. Native declaration: number. Applicable native nodes: TreemapSeriesLevelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{color}{Controls the native color setting of PlotEngineField_levels. Native path: color. Native declaration: (ColorString[]) | ('none'). Literal alternatives: \{"string": ["none"]\}. Other declared type alternatives remain available. Applicable native nodes: TreemapSeriesLevelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{colorAlpha}{Controls the native color alpha setting of PlotEngineField_levels. Native path: colorAlpha. Native declaration: (number[]) | ('none'). Literal alternatives: \{"string": ["none"]\}. Other declared type alternatives remain available. Applicable native nodes: TreemapSeriesLevelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{colorMappingBy}{@deprecated Use colorBy instead Native path: colorMappingBy. Native declaration: ('value') | ('index') | ('id'). Literal alternatives: \{"string": ["value", "index", "id"]\}. Other declared type alternatives remain available. Applicable native nodes: TreemapSeriesLevelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{colorSaturation}{Controls the native color saturation setting of PlotEngineField_levels. Native path: colorSaturation. Native declaration: (number[]) | ('none'). Literal alternatives: \{"string": ["none"]\}. Other declared type alternatives remain available. Applicable native nodes: TreemapSeriesLevelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{decal}{Controls the native decal setting of PlotEngineField_levels. Native path: decal. Native declaration: (DecalObject[]) | ('none'). Literal alternatives: \{"string": ["none"]\}. Other declared type alternatives remain available. Applicable native nodes: TreemapSeriesLevelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{upperLabel}{Controls the native upper label setting of PlotEngineField_levels. Native path: upperLabel. Native declaration: TreemapSeriesLabelOption. Applicable native nodes: TreemapSeriesLevelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{visibleMin}{A node will not be shown when its area size is smaller than this value (unit: px square). Native path: visibleMin. Native declaration: number. Applicable native nodes: TreemapSeriesLevelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{visualDimension}{Which dimension will be applied with the visual properties. Native path: visualDimension. Native declaration: (number) | (string). Applicable native nodes: TreemapSeriesLevelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{visualMax}{Controls the native visual max setting of PlotEngineField_levels. Native path: visualMax. Native declaration: number. Applicable native nodes: TreemapSeriesLevelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{visualMin}{Controls the native visual min setting of PlotEngineField_levels. Native path: visualMin. Native declaration: number. Applicable native nodes: TreemapSeriesLevelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
