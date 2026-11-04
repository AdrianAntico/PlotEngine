\name{Lines3DSeriesStyle}
\alias{Lines3DSeriesStyle}
\title{Lines3DSeriesStyle native ECharts configuration}
\description{Typed configuration for Lines3DSeriesOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{Lines3DSeriesStyle(`animation` = .pe_missing, `animationDelay` = .pe_missing, `animationDelayUpdate` = .pe_missing, `animationDuration` = .pe_missing, `animationDurationUpdate` = .pe_missing, `animationEasing` = .pe_missing, `animationEasingUpdate` = .pe_missing, `animationThreshold` = .pe_missing, `blendMode` = .pe_missing, `blur` = .pe_missing, `color` = .pe_missing, `colorBy` = .pe_missing, `colorLayer` = .pe_missing, `coord` = .pe_missing, `coordinateSystem` = .pe_missing, `coordinateSystemUsage` = .pe_missing, `cursor` = .pe_missing, `data` = .pe_missing, `dataGroupId` = .pe_missing, `effect` = .pe_missing, `emphasis` = .pe_missing, `geo3DIndex` = .pe_missing, `globeIndex` = .pe_missing, `hoverLayerThreshold` = .pe_missing, `id` = .pe_missing, `labelLayout` = .pe_missing, `labelLine` = .pe_missing, `legendHoverLink` = .pe_missing, `lineStyle` = .pe_missing, `mainType` = .pe_missing, `name` = .pe_missing, `polyline` = .pe_missing, `progressive` = .pe_missing, `progressiveChunkMode` = .pe_missing, `progressiveThreshold` = .pe_missing, `select` = .pe_missing, `selectedMap` = .pe_missing, `selectedMode` = .pe_missing, `seriesLayoutBy` = .pe_missing, `silent` = .pe_missing, `stateAnimation` = .pe_missing, `type` = .pe_missing, `universalTransition` = .pe_missing, `z` = .pe_missing, `zlevel` = .pe_missing)}
\arguments{
\item{animation}{If enable animation Native path: animation. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationDelay}{Delay of initialize animation Can be a callback to specify duration of each element Native path: animationDelay. Native declaration: (number) | (AnimationDelayCallback). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationDelayUpdate}{Delay of data update animation. Can be a callback to specify duration of each element Native path: animationDelayUpdate. Native declaration: (number) | (AnimationDelayCallback). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationDuration}{Duration of initialize animation. Can be a callback to specify duration of each element Native path: animationDuration. Native declaration: (number) | (AnimationDurationCallback). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationDurationUpdate}{Delay of data update animation. Can be a callback to specify duration of each element Native path: animationDurationUpdate. Native declaration: (number) | (AnimationDurationCallback). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationEasing}{Easing of initialize animation Native path: animationEasing. Native declaration: AnimationEasing. Literal alternatives: \{"string": ["linear", "quadraticIn", "quadraticOut", "quadraticInOut", "cubicIn", "cubicOut", "cubicInOut", "quarticIn", "quarticOut", "quarticInOut", "quinticIn", "quinticOut", "quinticInOut", "sinusoidalIn", "sinusoidalOut", "sinusoidalInOut", "exponentialIn", "exponentialOut", "exponentialInOut", "circularIn", "circularOut", "circularInOut", "elasticIn", "elasticOut", "elasticInOut", "backIn", "backOut", "backInOut", "bounceIn", "bounceOut", "bounceInOut"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationEasingUpdate}{Easing of data update animation. Native path: animationEasingUpdate. Native declaration: AnimationEasing. Literal alternatives: \{"string": ["linear", "quadraticIn", "quadraticOut", "quadraticInOut", "cubicIn", "cubicOut", "cubicInOut", "quarticIn", "quarticOut", "quarticInOut", "quinticIn", "quinticOut", "quinticInOut", "sinusoidalIn", "sinusoidalOut", "sinusoidalInOut", "exponentialIn", "exponentialOut", "exponentialInOut", "circularIn", "circularOut", "circularInOut", "elasticIn", "elasticOut", "elasticInOut", "backIn", "backOut", "backInOut", "bounceIn", "bounceOut", "bounceInOut"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{animationThreshold}{Disable animation when the number of elements exceeds the threshold Native path: animationThreshold. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{blendMode}{Sets the type of compositing operation to apply when drawing a new shape.

Currently supporting `'source-over'`, `'lighter'`. The default is `'source-over'` mode is blended by alpha. The `'lighter'` is overlap mode. In this mode, the area where the number of graphics is concentrated can be highlighted by the overlap. Native path: blendMode. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{blur}{Blur states. Native path: blur. Native declaration: (unknown) & (any). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{color}{Controls the native color setting of Lines3DSeriesOption. Native path: color. Native declaration: (ZRColor) | (ZRColor[]). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{colorBy}{Controls the native color by setting of Lines3DSeriesOption. Native path: colorBy. Native declaration: ColorBy. Literal alternatives: \{"string": ["series", "data"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{colorLayer}{Controls the native color layer setting of Lines3DSeriesOption. Native path: colorLayer. Native declaration: ZRColor[][]. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{coord}{Controls the native coord setting of Lines3DSeriesOption. Native path: coord. Native declaration: CoordinateSystemDataCoord. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{coordinateSystem}{The coordinate used in the series, whose options are:

*   `'geo3D'` Use 3D geographic coordinate, with [geoIndex](../option-gl.md#series-.geoIndex) to assign the corresponding 3D geographic coordinate components.

*   `'globe'`

    Use 3D globe coordinate, with [globeIndex](../option-gl.md#series-.globeIndex) to assign the corresponding 3D globe coordinate components. Native path: coordinateSystem. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{coordinateSystemUsage}{Controls the native coordinate system usage setting of Lines3DSeriesOption. Native path: coordinateSystemUsage. Native declaration: CoordinateSystemUsageOption. Literal alternatives: \{"string": ["data", "box"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{cursor}{Cursor when mouse on the elements Native path: cursor. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{data}{A data array of 3D lines. Usually, each item of data can be a set of coordinates containing the start point and end point.

More than two coordinates can be supported when [polyline](option-gl.series-lines3D.md#polyline) is set to `true`. as follows:

```
data: [
    [
        [120, 66, 1], // latitude, longitude and altitude coordinates of the start point
        [122, 67, 2]  // latitude, longitude and altitude coordinates of the end point
    ]
]
```

Sometimes you need to configure the name of the data item or a separate style. You need to write the latitude and longitude coordinates to the coords property, as follows:

```
data: [
    \{
        coords: [ [120, 66], [122, 67] ],
        // The value of data
        value: 10,
        // The name of data
        name: 'foo',
        // The style of line
        lineStyle: \{\}
    \}
]
``` Native path: data. Native declaration: Array. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{dataGroupId}{groupId of data. can be used for doing drilldown / up animation It will be ignored if: - groupId is specified in each data - encode.itemGroupId is given. Native path: dataGroupId. Native declaration: OptionId. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{effect}{The setting about the special effects of lines. Native path: effect. Native declaration: Object. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{emphasis}{Emphasis states Native path: emphasis. Native declaration: (unknown) & (any) & (\{









        blurScope?: BlurScope;



        disabled?: boolean;
    \}). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{geo3DIndex}{The index of the [geo3D](option-gl.geo3D.md) component used by the axis.The first [grid3D](option-gl.grid3D.md) component is used by default. Native path: geo3DIndex. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{globeIndex}{The index of the [globe](option-gl.globe.md) component used by the axis.The first [globe](option-gl.globe.md) component is used by default. Native path: globeIndex. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{hoverLayerThreshold}{Controls the native hover layer threshold setting of Lines3DSeriesOption. Native path: hoverLayerThreshold. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{id}{Controls the native id setting of Lines3DSeriesOption. Native path: id. Native declaration: OptionId. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{labelLayout}{Overall label layout option in label layout stage. Native path: labelLayout. Native declaration: (LabelLayoutOption) | (LabelLayoutOptionCallback). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{labelLine}{Controls the native label line setting of Lines3DSeriesOption. Native path: labelLine. Native declaration: LabelLineOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{legendHoverLink}{Controls the native legend hover link setting of Lines3DSeriesOption. Native path: legendHoverLink. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{lineStyle}{The line style of the lines. Native path: lineStyle. Native declaration: Object. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{mainType}{Controls the native main type setting of Lines3DSeriesOption. Native path: mainType. Native declaration: 'series'. Literal alternatives: \{"string": ["series"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{name}{Series name used for displaying in [tooltip](https://echarts.apache.org/zh/option.html#tooltip) and filtering with [legend](https://echarts.apache.org/zh/option.html#legend), or updating data and configuration with `setOption`. Native path: name. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{polyline}{If draw as a polyline.

Default to be `false`. Can only draw a two end straight line.

If it is set true, [data.coords](../option-gl.md#series-lines.data.coords) can have more than two coords to draw a polyline. It is useful when visualizing GPS track data. Native path: polyline. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{progressive}{Configurations about progressive rendering Native path: progressive. Native declaration: (number) | (false). Literal alternatives: \{"boolean": [false]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{progressiveChunkMode}{Controls the native progressive chunk mode setting of Lines3DSeriesOption. Native path: progressiveChunkMode. Native declaration: 'mod'. Literal alternatives: \{"string": ["mod"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{progressiveThreshold}{Controls the native progressive threshold setting of Lines3DSeriesOption. Native path: progressiveThreshold. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{select}{Select states Native path: select. Native declaration: (unknown) & (any) & (\{
        disabled?: boolean;
    \}). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{selectedMap}{Map of selected data key is name or index of data. Native path: selectedMap. Native declaration: (Dictionary<boolean>) | ('all'). Literal alternatives: \{"string": ["all"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{selectedMode}{Controls the native selected mode setting of Lines3DSeriesOption. Native path: selectedMode. Native declaration: ('single') | ('multiple') | ('series') | (boolean). Literal alternatives: \{"string": ["single", "multiple", "series"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{seriesLayoutBy}{When dataset is used, seriesLayoutBy specifies whether the column or the row of dataset is mapped to the series namely, the series is "layout" on columns or rows @default 'column' Native path: seriesLayoutBy. Native declaration: ('column') | ('row'). Literal alternatives: \{"string": ["column", "row"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{silent}{Whether the graph doesn\eqn{\backslash}`t respond and triggers a mouse event. The default is false, which is to respond to and trigger mouse events. Native path: silent. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{stateAnimation}{Animation config for state transition. Native path: stateAnimation. Native declaration: AnimationOption$1. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{type}{Controls the native type setting of Lines3DSeriesOption. Native path: type. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{universalTransition}{If enabled universal transition cross series. @example universalTransition: true universalTransition: \{ enabled: true \} Native path: universalTransition. Native declaration: (boolean) | (UniversalTransitionOption). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{z}{Controls the native z setting of Lines3DSeriesOption. Native path: z. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{zlevel}{The layer in which the component is located.

`zlevel` is used to make layers with Canvas. Graphical elements with different `zlevel` values will be placed in different Canvases, which is a common optimization technique. We can put those frequently changed elements (like those with animations) to a separate `zlevel`. Notice that too many Canvases will increase memory cost, and should be used carefully on mobile phones to avoid the crash.

Canvases with bigger `zlevel` will be placed on Canvases with smaller `zlevel`.

**Note:** The layers of the components in echarts-gl need to be separated from the layers of the components in echarts. The same `zlevel` cannot be used for both WebGL and Canvas drawing at the same time. Native path: zlevel. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
