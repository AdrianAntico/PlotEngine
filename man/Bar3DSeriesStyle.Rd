\name{Bar3DSeriesStyle}
\alias{Bar3DSeriesStyle}
\title{Bar3DSeriesStyle native ECharts configuration}
\description{Typed configuration for Bar3DSeriesOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{Bar3DSeriesStyle(`animation` = .pe_missing, `animationDelay` = .pe_missing, `animationDelayUpdate` = .pe_missing, `animationDuration` = .pe_missing, `animationDurationUpdate` = .pe_missing, `animationEasing` = .pe_missing, `animationEasingUpdate` = .pe_missing, `animationThreshold` = .pe_missing, `bevelSize` = .pe_missing, `bevelSmoothness` = .pe_missing, `blendMode` = .pe_missing, `blur` = .pe_missing, `color` = .pe_missing, `colorBy` = .pe_missing, `colorLayer` = .pe_missing, `colorMaterial` = .pe_missing, `coord` = .pe_missing, `coordinateSystem` = .pe_missing, `coordinateSystemUsage` = .pe_missing, `cursor` = .pe_missing, `data` = .pe_missing, `dataGroupId` = .pe_missing, `emphasis` = .pe_missing, `geo3DIndex` = .pe_missing, `globeIndex` = .pe_missing, `grid3DIndex` = .pe_missing, `hatchingMaterial` = .pe_missing, `hoverLayerThreshold` = .pe_missing, `id` = .pe_missing, `itemStyle` = .pe_missing, `label` = .pe_missing, `labelLayout` = .pe_missing, `labelLine` = .pe_missing, `lambertMaterial` = .pe_missing, `legendHoverLink` = .pe_missing, `mainType` = .pe_missing, `minHeight` = .pe_missing, `name` = .pe_missing, `onGridPlane` = .pe_missing, `progressive` = .pe_missing, `progressiveChunkMode` = .pe_missing, `progressiveThreshold` = .pe_missing, `realisticMaterial` = .pe_missing, `select` = .pe_missing, `selectedMap` = .pe_missing, `selectedMode` = .pe_missing, `seriesLayoutBy` = .pe_missing, `shading` = .pe_missing, `silent` = .pe_missing, `stack` = .pe_missing, `stackOrder` = .pe_missing, `stackStrategy` = .pe_missing, `stateAnimation` = .pe_missing, `type` = .pe_missing, `universalTransition` = .pe_missing, `z` = .pe_missing, `zlevel` = .pe_missing)}
\arguments{
\item{animation}{Whether to enable animation. Native path: animation. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationDelay}{Delay of initialize animation Can be a callback to specify duration of each element Native path: animationDelay. Native declaration: (number) | (AnimationDelayCallback). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationDelayUpdate}{Delay of data update animation. Can be a callback to specify duration of each element Native path: animationDelayUpdate. Native declaration: (number) | (AnimationDelayCallback). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationDuration}{Duration of initialize animation. Can be a callback to specify duration of each element Native path: animationDuration. Native declaration: (number) | (AnimationDurationCallback). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationDurationUpdate}{The duration time for update the transition animation. Native path: animationDurationUpdate. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationEasing}{Easing of initialize animation Native path: animationEasing. Native declaration: AnimationEasing. Literal alternatives: \{"string": ["linear", "quadraticIn", "quadraticOut", "quadraticInOut", "cubicIn", "cubicOut", "cubicInOut", "quarticIn", "quarticOut", "quarticInOut", "quinticIn", "quinticOut", "quinticInOut", "sinusoidalIn", "sinusoidalOut", "sinusoidalInOut", "exponentialIn", "exponentialOut", "exponentialInOut", "circularIn", "circularOut", "circularInOut", "elasticIn", "elasticOut", "elasticInOut", "backIn", "backOut", "backInOut", "bounceIn", "bounceOut", "bounceInOut"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationEasingUpdate}{The easing effect for update transition animation. Native path: animationEasingUpdate. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationThreshold}{Disable animation when the number of elements exceeds the threshold Native path: animationThreshold. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{bevelSize}{The size of the bevel. Support for setting values from 0 to 1. The default is 0, which means there is no bevel.

Below are the differences between beveling and no beveling.

![](../../documents/asset/gl/img/bar3D-no-bevel.png "bevelSize: 0") ![](../../documents/asset/gl/img/bar3D-bevel.png "bevelSize: 0.3") Native path: bevelSize. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{bevelSmoothness}{The smoothness of the bevel, the larger the value, the smoother. Native path: bevelSmoothness. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{blendMode}{Controls the native blend mode setting of Bar3DSeriesOption. Native path: blendMode. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{blur}{Blur states. Native path: blur. Native declaration: (unknown) & (any). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{color}{Controls the native color setting of Bar3DSeriesOption. Native path: color. Native declaration: (ZRColor) | (ZRColor[]). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{colorBy}{Controls the native color by setting of Bar3DSeriesOption. Native path: colorBy. Native declaration: ColorBy. Literal alternatives: \{"string": ["series", "data"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{colorLayer}{Controls the native color layer setting of Bar3DSeriesOption. Native path: colorLayer. Native declaration: ZRColor[][]. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{colorMaterial}{The color material related configuration item is valid when [shading](option-gl.series-bar3D.md#shading) is `'color'`. Native path: colorMaterial. Native declaration: Object. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{coord}{Controls the native coord setting of Bar3DSeriesOption. Native path: coord. Native declaration: CoordinateSystemDataCoord. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{coordinateSystem}{The coordinate used in the series, whose options are:

*   `'cartesian3D'`

    Use a 3D rectangular coordinate (also known as Cartesian coordinate), with [xAxisIndex](../option-gl.md#series-.xAxisIndex) and [yAxisIndex](../option-gl.md#series-.yAxisIndex) to assign the corresponding axis component.


*   `'geo3D'` Use 3D geographic coordinate, with [geoIndex](../option-gl.md#series-.geoIndex) to assign the corresponding 3D geographic coordinate components.

*   `'globe'`

    Use 3D globe coordinate, with [globeIndex](../option-gl.md#series-.globeIndex) to assign the corresponding 3D globe coordinate components. Native path: coordinateSystem. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{coordinateSystemUsage}{Controls the native coordinate system usage setting of Bar3DSeriesOption. Native path: coordinateSystemUsage. Native declaration: CoordinateSystemUsageOption. Literal alternatives: \{"string": ["data", "box"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{cursor}{Cursor when mouse on the elements Native path: cursor. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{data}{A data array of 3D bar. Each item of the array is a piece of data. Usually this data is an array to store each attribute/dimension of the data. For example below:

```
data: [
    [[12, 14, 10], [34, 50, 15], [56, 30, 20], [10, 15, 12], [23, 10, 14]]
]
```

For each item in the array:

1.  In \eqn{\backslash}[grid3D\eqn{\backslash}] (~grid3D), the first three values of each item are `x`, `y`, `z`.
2.  In [geo3D](option-gl.geo3D.md) and [globe](option-gl.globe.md), the first two values of each item are longitude `lng`, latitude `lat`, and the third value indicates the size of the value, such as the number of people. This value will be mapped to the range of [minHeight](option-gl.series-bar3D.md#minHeight) ~ [maxHeight](option-gl.series-bar3D.md#maxHeight).

In addition to the three values used by default for the coordinate system, each item can be added with any number of values for mapping the [visualMap](../option-gl.md#visualMap) component to other graphical properties such as color.

More likely, we need to assign name to each data item, in which case each item should be an object:

```
[\{
    // name of date item
    name: 'data1',
    // value of date item is 8
    value: [12, 14, 10]
\}, \{
    name: 'data2',
    value: 20
\}]
```

Each data item can be further customized:

```
[\{
    name: 'data1',
    value: [12, 14, 10]
\}, \{
    // name of data item
    name: 'data2',
    value : [34, 50, 15],
    // user-defined special itemStyle that only useful for this data item
    itemStyle:\{\}
\}]
``` Native path: data. Native declaration: Array. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{dataGroupId}{groupId of data. can be used for doing drilldown / up animation It will be ignored if: - groupId is specified in each data - encode.itemGroupId is given. Native path: dataGroupId. Native declaration: OptionId. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{emphasis}{Configure labels and styles for bar highlighting. Native path: emphasis. Native declaration: Object. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{geo3DIndex}{The index of the [geo3D](option-gl.geo3D.md) component used by the axis.The first [grid3D](option-gl.grid3D.md) component is used by default. Native path: geo3DIndex. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{globeIndex}{The index of the [globe](option-gl.globe.md) component used by the axis.The first [globe](option-gl.globe.md) component is used by default. Native path: globeIndex. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{grid3DIndex}{Use the index of the [grid3D](option-gl.grid3D.md) component. The first [grid3D](option-gl.grid3D.md) component is used by default. Native path: grid3DIndex. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{hatchingMaterial}{Controls the native hatching material setting of Bar3DSeriesOption. Native path: hatchingMaterial. Native declaration: Typed nested option, target selector, or native open value as declared.. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{hoverLayerThreshold}{Controls the native hover layer threshold setting of Bar3DSeriesOption. Native path: hoverLayerThreshold. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{id}{Controls the native id setting of Bar3DSeriesOption. Native path: id. Native declaration: OptionId. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{itemStyle}{The style of the bar, including color and opacity. Native path: itemStyle. Native declaration: Object. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Configure the label of the bar. Native path: label. Native declaration: Object. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{labelLayout}{Overall label layout option in label layout stage. Native path: labelLayout. Native declaration: (LabelLayoutOption) | (LabelLayoutOptionCallback). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{labelLine}{Controls the native label line setting of Bar3DSeriesOption. Native path: labelLine. Native declaration: LabelLineOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{lambertMaterial}{The configuration item of the lambert material is valid when [shading](option-gl.series-bar3D.md#shading) is `'lambert'`. Native path: lambertMaterial. Native declaration: Object. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{legendHoverLink}{Controls the native legend hover link setting of Bar3DSeriesOption. Native path: legendHoverLink. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{mainType}{Controls the native main type setting of Bar3DSeriesOption. Native path: mainType. Native declaration: 'series'. Literal alternatives: \{"string": ["series"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{minHeight}{The minimum width of the bar. Native path: minHeight. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{name}{Series name used for displaying in [tooltip](https://echarts.apache.org/zh/option.html#tooltip) and filtering with [legend](https://echarts.apache.org/zh/option.html#legend), or updating data and configuration with `setOption`. Native path: name. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{onGridPlane}{Controls the native on grid plane setting of Bar3DSeriesOption. Native path: onGridPlane. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{progressive}{Configurations about progressive rendering Native path: progressive. Native declaration: (number) | (false). Literal alternatives: \{"boolean": [false]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{progressiveChunkMode}{Controls the native progressive chunk mode setting of Bar3DSeriesOption. Native path: progressiveChunkMode. Native declaration: 'mod'. Literal alternatives: \{"string": ["mod"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{progressiveThreshold}{Controls the native progressive threshold setting of Bar3DSeriesOption. Native path: progressiveThreshold. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{realisticMaterial}{The configuration item of the realistic material is valid when [shading](option-gl.series-bar3D.md#shading) is `'realistic'`. Native path: realisticMaterial. Native declaration: Object. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{select}{Select states Native path: select. Native declaration: (unknown) & (any) & (\{
        disabled?: boolean;
    \}). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{selectedMap}{Map of selected data key is name or index of data. Native path: selectedMap. Native declaration: (Dictionary<boolean>) | ('all'). Literal alternatives: \{"string": ["all"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{selectedMode}{Controls the native selected mode setting of Bar3DSeriesOption. Native path: selectedMode. Native declaration: ('single') | ('multiple') | ('series') | (boolean). Literal alternatives: \{"string": ["single", "multiple", "series"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{seriesLayoutBy}{When dataset is used, seriesLayoutBy specifies whether the column or the row of dataset is mapped to the series namely, the series is "layout" on columns or rows @default 'column' Native path: seriesLayoutBy. Native declaration: ('column') | ('row'). Literal alternatives: \{"string": ["column", "row"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{shading}{The coloring effect of 3D graphics in 3D Bar. The following three coloring methods are supported in echarts-gl:

*   `'color'` Only display colors, not affected by other factors such as lighting.

*   `'lambert'` Through the classic \eqn{\backslash}[lambert\eqn{\backslash}] coloring, can express the light and dark that the light shows.

*   `'realistic'` Realistic rendering, combined with [light.ambientCubemap](option-gl.globe.md#light.ambientCubemap) and [postEffect](option-gl.globe.md#postEffect), can improve the quality and texture of the display. \eqn{\backslash}[Physical Based Rendering (PBR)\eqn{\backslash}] ([https://www.marmoset.co/posts/physically-based-rendering-and-you-can-too/](https://www.marmoset.co/posts/physically-based-rendering-and-you-can-too/)) is used in ECharts GL to represent realistic materials. Native path: shading. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{silent}{Whether the graph doesn\eqn{\backslash}`t respond and triggers a mouse event. The default is false, which is to respond to and trigger mouse events. Native path: silent. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{stack}{Name of the stack group. Series with the same `stack` name on the **same category axis** will be stacked on top of each other. See [stackStrategy](option-gl.series-bar3D.md#stackStrategy) for customizing how values are stacked.

**Notice:** Stacking **only supports the stacked axis being of type** `'value'` or `'log'`. Axes of type `'time'` and `'category'` are **not supported** as the stacked axis. Native path: stack. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{stackOrder}{Since ECharts `v6.0.0`

Stack order. Optional values:

*   `'seriesAsc'` Stack in series order. **(Default)**
*   `'seriesDesc'` Stack in reversed series order.

**Notice:**

*   `stackOrder` should be defined for all series with the same `stack` name. If `stackOrder` is defined for only some of the series, the stack order may change unexpectedly when certain series are hidden (e.g., through legend toggle). Native path: stackOrder. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{stackStrategy}{Since ECharts `v5.3.3`

Strategy for stacking values, only effective when [stack](option-gl.series-bar3D.md#stack) is set. Optional values:

*   `'samesign'` Only stack values if the value to be stacked has the **same sign** as the currently cumulated stacked value. **(Default)**
*   `'all'` Stack all values regardless of positive or negative.
*   `'positive'` Only stack positive values.
*   `'negative'` Only stack negative values. Native path: stackStrategy. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{stateAnimation}{Animation config for state transition. Native path: stateAnimation. Native declaration: AnimationOption$1. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{type}{Controls the native type setting of Bar3DSeriesOption. Native path: type. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{universalTransition}{If enabled universal transition cross series. @example universalTransition: true universalTransition: \{ enabled: true \} Native path: universalTransition. Native declaration: (boolean) | (UniversalTransitionOption). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{z}{Controls the native z setting of Bar3DSeriesOption. Native path: z. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{zlevel}{The layer in which the component is located.

`zlevel` is used to make layers with Canvas. Graphical elements with different `zlevel` values will be placed in different Canvases, which is a common optimization technique. We can put those frequently changed elements (like those with animations) to a separate `zlevel`. Notice that too many Canvases will increase memory cost, and should be used carefully on mobile phones to avoid the crash.

Canvases with bigger `zlevel` will be placed on Canvases with smaller `zlevel`.

**Note:** The layers of the components in echarts-gl need to be separated from the layers of the components in echarts. The same `zlevel` cannot be used for both WebGL and Canvas drawing at the same time. Native path: zlevel. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
