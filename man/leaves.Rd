\name{leaves}
\alias{leaves}
\title{leaves native ECharts configuration}
\description{Typed configuration for PlotEngineField\_leaves. Omission inherits existing values; explicit NULL clears a value.}
\usage{leaves(`blur` = .pe_missing, `emphasis` = .pe_missing, `itemStyle` = .pe_missing, `label` = .pe_missing, `lineStyle` = .pe_missing, `select` = .pe_missing)}
\arguments{
\item{blur}{Blur states. Native path: blur. Native declaration: (TreeSeriesStateOption) & ((TreeStatesMixin)['blur']). Applicable native nodes: TreeSeriesLeavesOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{emphasis}{Emphasis states Native path: emphasis. Native declaration: (TreeSeriesStateOption) & (\{
        focus?: DefaultEmphasisFocus | 'ancestor' | 'descendant' | 'relative';
        scale?: boolean;
    \}) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}). Applicable native nodes: TreeSeriesLeavesOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{itemStyle}{Controls the native item style setting of PlotEngineField_leaves. Native path: itemStyle. Native declaration: ItemStyleOption<(never)>. Applicable native nodes: TreeSeriesLeavesOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of PlotEngineField_leaves. Native path: label. Native declaration: SeriesLabelOption. Applicable native nodes: TreeSeriesLeavesOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{lineStyle}{Line style of the edge between node and it's parent. Native path: lineStyle. Native declaration: CurveLineStyleOption. Applicable native nodes: TreeSeriesLeavesOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{select}{Select states Native path: select. Native declaration: (TreeSeriesStateOption) & ((TreeStatesMixin)['select']) & (\{
        disabled?: boolean;
    \}). Applicable native nodes: TreeSeriesLeavesOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
