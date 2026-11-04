\name{Scatter3DSeriesStyle}
\alias{Scatter3DSeriesStyle}
\title{Scatter3DSeriesStyle native ECharts configuration}
\description{Typed configuration for Scatter3DSeriesOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{Scatter3DSeriesStyle(`animation` = .pe_missing, `animationDelay` = .pe_missing, `animationDelayUpdate` = .pe_missing, `animationDuration` = .pe_missing, `animationDurationUpdate` = .pe_missing, `animationEasing` = .pe_missing, `animationEasingUpdate` = .pe_missing, `animationThreshold` = .pe_missing, `blendMode` = .pe_missing, `blur` = .pe_missing, `color` = .pe_missing, `colorBy` = .pe_missing, `colorLayer` = .pe_missing, `coord` = .pe_missing, `coordinateSystem` = .pe_missing, `coordinateSystemUsage` = .pe_missing, `cursor` = .pe_missing, `data` = .pe_missing, `dataGroupId` = .pe_missing, `emphasis` = .pe_missing, `geo3DIndex` = .pe_missing, `globeIndex` = .pe_missing, `grid3DIndex` = .pe_missing, `hoverLayerThreshold` = .pe_missing, `id` = .pe_missing, `itemStyle` = .pe_missing, `label` = .pe_missing, `labelLayout` = .pe_missing, `labelLine` = .pe_missing, `legendHoverLink` = .pe_missing, `mainType` = .pe_missing, `name` = .pe_missing, `progressive` = .pe_missing, `progressiveChunkMode` = .pe_missing, `progressiveThreshold` = .pe_missing, `select` = .pe_missing, `selectedMap` = .pe_missing, `selectedMode` = .pe_missing, `seriesLayoutBy` = .pe_missing, `silent` = .pe_missing, `stateAnimation` = .pe_missing, `symbol` = .pe_missing, `symbolSize` = .pe_missing, `type` = .pe_missing, `universalTransition` = .pe_missing, `z` = .pe_missing, `zlevel` = .pe_missing)}
\arguments{
\item{animation}{Whether to enable animation. Native path: animation. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationDelay}{Controls the native animation delay setting of Scatter3DSeriesOption. Native path: animationDelay. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationDelayUpdate}{Controls the native animation delay update setting of Scatter3DSeriesOption. Native path: animationDelayUpdate. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationDuration}{Controls the native animation duration setting of Scatter3DSeriesOption. Native path: animationDuration. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationDurationUpdate}{The duration time for update the transition animation. Native path: animationDurationUpdate. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationEasing}{Controls the native animation easing setting of Scatter3DSeriesOption. Native path: animationEasing. Native declaration: Typed nested option, target selector, or native open value as declared.. Literal alternatives: \{"string": ["linear", "quadraticIn", "quadraticOut", "quadraticInOut", "cubicIn", "cubicOut", "cubicInOut", "quarticIn", "quarticOut", "quarticInOut", "quinticIn", "quinticOut", "quinticInOut", "sinusoidalIn", "sinusoidalOut", "sinusoidalInOut", "exponentialIn", "exponentialOut", "exponentialInOut", "circularIn", "circularOut", "circularInOut", "elasticIn", "elasticOut", "elasticInOut", "backIn", "backOut", "backInOut", "bounceIn", "bounceOut", "bounceInOut"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationEasingUpdate}{The easing effect for update transition animation. Native path: animationEasingUpdate. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationThreshold}{Controls the native animation threshold setting of Scatter3DSeriesOption. Native path: animationThreshold. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{blendMode}{Sets the type of compositing operation to apply when drawing a new shape.

Currently supporting `'source-over'`, `'lighter'`. The default is `'source-over'` mode is blended by alpha. The `'lighter'` is overlap mode. In this mode, the area where the number of graphics is concentrated can be highlighted by the overlap. Native path: blendMode. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{blur}{Controls the native blur setting of Scatter3DSeriesOption. Native path: blur. Native declaration: Typed nested option, target selector, or native open value as declared.. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{color}{Controls the native color setting of Scatter3DSeriesOption. Native path: color. Native declaration: Typed nested option, target selector, or native open value as declared.. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{colorBy}{Controls the native color by setting of Scatter3DSeriesOption. Native path: colorBy. Native declaration: Typed nested option, target selector, or native open value as declared.. Literal alternatives: \{"string": ["series", "data"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{colorLayer}{Controls the native color layer setting of Scatter3DSeriesOption. Native path: colorLayer. Native declaration: Typed nested option, target selector, or native open value as declared.. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{coord}{Controls the native coord setting of Scatter3DSeriesOption. Native path: coord. Native declaration: Typed nested option, target selector, or native open value as declared.. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{coordinateSystem}{The coordinate used in the series, whose options are:

*   `'cartesian3D'`

    Use a 3D rectangular coordinate (also known as Cartesian coordinate), with [xAxisIndex](../option-gl.md#series-.xAxisIndex) and [yAxisIndex](../option-gl.md#series-.yAxisIndex) to assign the corresponding axis component.


*   `'geo3D'` Use 3D geographic coordinate, with [geoIndex](../option-gl.md#series-.geoIndex) to assign the corresponding 3D geographic coordinate components.

*   `'globe'`

    Use 3D globe coordinate, with [globeIndex](../option-gl.md#series-.globeIndex) to assign the corresponding 3D globe coordinate components. Native path: coordinateSystem. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{coordinateSystemUsage}{Controls the native coordinate system usage setting of Scatter3DSeriesOption. Native path: coordinateSystemUsage. Native declaration: Typed nested option, target selector, or native open value as declared.. Literal alternatives: \{"string": ["data", "box"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{cursor}{Controls the native cursor setting of Scatter3DSeriesOption. Native path: cursor. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{data}{The data array of scatter3D. Each item in the array is a piece of data. Usually, this data stores each attribute/dimension of the data in an array. As Follows:

```
data: [
    [[12, 14, 10], [34, 50, 15], [56, 30, 20], [10, 15, 12], [23, 10, 14]]
]
```

For each item in the array：

1.  In [grid3D](option-gl.grid3D.md) ,the first three values of each item are`x`, `y`, `z`.
2.  In [geo3D](option-gl.geo3D.md) and [globe](globe) ,the first two values of each item are longitude `lng`, latitude `lat`,

In addition to the default values for the coordinates, each item can be added with any number of values to [visualMap](../option-gl.md#visualMap) the component for any other graphical property, such as color, etc.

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
\item{dataGroupId}{Controls the native data group id setting of Scatter3DSeriesOption. Native path: dataGroupId. Native declaration: Typed nested option, target selector, or native open value as declared.. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{emphasis}{Graphics and labels are highlighted. Native path: emphasis. Native declaration: Object. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{geo3DIndex}{The index of the [geo3D](option-gl.geo3D.md) component used by the axis.The first [grid3D](option-gl.grid3D.md) component is used by default. Native path: geo3DIndex. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{globeIndex}{The index of the [globe](option-gl.globe.md) component used by the axis.The first [globe](option-gl.globe.md) component is used by default. Native path: globeIndex. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{grid3DIndex}{Use the index of the [grid3D](option-gl.grid3D.md) component. The first [grid3D](option-gl.grid3D.md) component is used by default. Native path: grid3DIndex. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{hoverLayerThreshold}{Controls the native hover layer threshold setting of Scatter3DSeriesOption. Native path: hoverLayerThreshold. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{id}{Controls the native id setting of Scatter3DSeriesOption. Native path: id. Native declaration: Typed nested option, target selector, or native open value as declared.. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{itemStyle}{Sets the style of scatter such as colors, strokes, etc. Native path: itemStyle. Native declaration: Object. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Sets the style of label. Native path: label. Native declaration: Object. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{labelLayout}{Controls the native label layout setting of Scatter3DSeriesOption. Native path: labelLayout. Native declaration: Typed nested option, target selector, or native open value as declared.. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{labelLine}{Controls the native label line setting of Scatter3DSeriesOption. Native path: labelLine. Native declaration: Typed nested option, target selector, or native open value as declared.. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{legendHoverLink}{Controls the native legend hover link setting of Scatter3DSeriesOption. Native path: legendHoverLink. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{mainType}{Controls the native main type setting of Scatter3DSeriesOption. Native path: mainType. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{name}{Series name used for displaying in [tooltip](https://echarts.apache.org/zh/option.html#tooltip) and filtering with [legend](https://echarts.apache.org/zh/option.html#legend), or updating data and configuration with `setOption`. Native path: name. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{progressive}{Controls the native progressive setting of Scatter3DSeriesOption. Native path: progressive. Native declaration: Typed nested option, target selector, or native open value as declared.. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{progressiveChunkMode}{Controls the native progressive chunk mode setting of Scatter3DSeriesOption. Native path: progressiveChunkMode. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{progressiveThreshold}{Controls the native progressive threshold setting of Scatter3DSeriesOption. Native path: progressiveThreshold. Native declaration: Typed nested option, target selector, or native open value as declared.. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{select}{Controls the native select setting of Scatter3DSeriesOption. Native path: select. Native declaration: Typed nested option, target selector, or native open value as declared.. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{selectedMap}{Controls the native selected map setting of Scatter3DSeriesOption. Native path: selectedMap. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{selectedMode}{Controls the native selected mode setting of Scatter3DSeriesOption. Native path: selectedMode. Native declaration: string, boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{seriesLayoutBy}{Controls the native series layout by setting of Scatter3DSeriesOption. Native path: seriesLayoutBy. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{silent}{Whether the graph doesn\eqn{\backslash}`t respond and triggers a mouse event. The default is false, which is to respond to and trigger mouse events. Native path: silent. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{stateAnimation}{Controls the native state animation setting of Scatter3DSeriesOption. Native path: stateAnimation. Native declaration: Typed nested option, target selector, or native open value as declared.. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbol}{The shape of the scatter. The default is a circle.

Icon types provided by ECharts includes `'circle'`, `'rect'`, `'roundRect'`, `'triangle'`, `'diamond'`, `'pin'`, `'arrow'`, `'none'`

Icons can be set to arbitrary vector path via `'path://'` in ECharts. As compared with a raster image, vector paths prevent jagging and blurring when scaled, and have better control over changing colors. The size of the vector icon will be adapted automatically. Refer to [SVG PathData](http://www.w3.org/TR/SVG/paths.html#PathData) for more information about the format of the path. You may export vector paths from tools like Adobe Native path: symbol. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolSize}{symbol size. It can be set to single numbers like `10`, or use an array to represent width and height. For example, `[20, 10]` means symbol width is `20`, and height is`10`.

If size of symbols needs to be different, you can set with callback function in the following format:

```
(value: Array|number, params: Object) => number|Array
```

The first parameter `value` is the value in [data](../option-gl.md#series-.data), and the second parameter `params` is the rest parameters of data item. Native path: symbolSize. Native declaration: number|Array|Function. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{type}{Controls the native type setting of Scatter3DSeriesOption. Native path: type. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{universalTransition}{Controls the native universal transition setting of Scatter3DSeriesOption. Native path: universalTransition. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{z}{Controls the native z setting of Scatter3DSeriesOption. Native path: z. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{zlevel}{The layer in which the component is located.

`zlevel` is used to make layers with Canvas. Graphical elements with different `zlevel` values will be placed in different Canvases, which is a common optimization technique. We can put those frequently changed elements (like those with animations) to a separate `zlevel`. Notice that too many Canvases will increase memory cost, and should be used carefully on mobile phones to avoid the crash.

Canvases with bigger `zlevel` will be placed on Canvases with smaller `zlevel`.

**Note:** The layers of the components in echarts-gl need to be separated from the layers of the components in echarts. The same `zlevel` cannot be used for both WebGL and Canvas drawing at the same time. Native path: zlevel. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
