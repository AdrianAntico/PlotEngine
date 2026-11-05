\name{zAxis3D}
\alias{zAxis3D}
\title{zAxis3D native ECharts configuration}
\description{Typed configuration for PlotEngineField\_zAxis3D. Omission inherits existing values; explicit NULL clears a value.}
\usage{zAxis3D(`axisLabel` = .pe_missing, `axisLine` = .pe_missing, `axisPointer` = .pe_missing, `axisTick` = .pe_missing, `data` = .pe_missing, `grid3DIndex` = .pe_missing, `interval` = .pe_missing, `logBase` = .pe_missing, `max` = .pe_missing, `min` = .pe_missing, `minInterval` = .pe_missing, `name` = .pe_missing, `nameGap` = .pe_missing, `nameTextStyle` = .pe_missing, `scale` = .pe_missing, `show` = .pe_missing, `splitArea` = .pe_missing, `splitLine` = .pe_missing, `splitNumber` = .pe_missing, `type` = .pe_missing)}
\arguments{
\item{axisLabel}{Settings related to axis label. Native path: axisLabel. Native declaration: Object. Applicable native nodes: ZAxis3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{axisLine}{Settings related to axis line. Native path: axisLine. Native declaration: Object. Applicable native nodes: ZAxis3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{axisPointer}{Configurations for axis pointer. Native path: axisPointer. Native declaration: Object. Applicable native nodes: ZAxis3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{axisTick}{Settings related to axis tick. Native path: axisTick. Native declaration: Object. Applicable native nodes: ZAxis3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{data}{Category data, available in [type](option-gl.zAxis3D.md#type): 'category' axis.

If [type](option-gl.zAxis3D.md#type) is specified as `'category'`, but `axis.data` is not specified, `axis.data` will be auto collected from [series.data](../option-gl.md#series.data). It brings convenience, but we should notice that `axis.data` provides then value range of the `'category'` axis. If it is auto collected from [series.data](../option-gl.md#series.data), Only the values appearing in [series.data](../option-gl.md#series.data) can be collected. For example, if [series.data](../option-gl.md#series.data) is empty, nothing will be collected.

Example:

```
// Name list of all categories
data: ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday']
// Each item could also be a specific configuration item.
// In this case, `value` is used as the category name.
data: [\{
    value: 'Monday',
    // Highlight Monday
    textStyle: \{
        fontSize: 20,
        color: 'red'
    \}
\}, 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday']
``` Native path: data. Native declaration: Array. Applicable native nodes: ZAxis3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{grid3DIndex}{The index of the [grid3D](option-gl.grid3D.md) component used by the axis. The default is to use the first [grid3D](option-gl.grid3D.md) component. Native path: grid3DIndex. Native declaration: number. Applicable native nodes: ZAxis3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{interval}{Compulsively set segmentation interval for axis.

As [splitNumber](option-gl.zAxis3D.md#splitNumber) is a recommendation value, the calculated tick may not be the same as expected. In this case, interval should be used along with [min](option-gl.zAxis3D.md#min) and [max](option-gl.zAxis3D.md#max) to compulsively set tickings. But in most cases, we do not suggest using this, out automatic calculation is enough for most situations.

This is unavailable for 'category' and 'time' axes. Logged value should be passed for [type](option-gl.zAxis3D.md#type): 'log' axis. Native path: interval. Native declaration: number. Applicable native nodes: ZAxis3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{logBase}{Base of logarithm, which is valid only for numeric axes with [type](option-gl.zAxis3D.md#type): 'log'. Native path: logBase. Native declaration: number. Applicable native nodes: ZAxis3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{max}{The maximum value of the axis.

It can be set to a special value `'dataMax'` so that the maximum value on this axis is set to be the maximum label.

It will be automatically computed to make sure the axis tick is equally distributed when not set.

In the category axis, it can also be set as the ordinal number. For example, if a category axis has `data: ['categoryA', 'categoryB', 'categoryC']`, and the ordinal `2` represents `'categoryC'`. Moreover, it can be set as a negative number, like `-3`. Native path: max. Native declaration: number|string. Applicable native nodes: ZAxis3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{min}{The minimum value of axis.

It can be set to a special value `'dataMin'` so that the minimum value on this axis is set to be the minimum label.

It will be automatically computed to make sure the axis tick is equally distributed when not set.

In the category axis, it can also be set as the ordinal number. For example, if a category axis has `data: ['categoryA', 'categoryB', 'categoryC']`, and the ordinal `2` represents `'categoryC'`. Moreover, it can be set as a negative number, like `-3`. Native path: min. Native declaration: number|string. Applicable native nodes: ZAxis3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{minInterval}{Minimum gap between split lines.

For example, it can be set to be `1` to make sure the axis label is shown as an integer.

```
\{
    minInterval: 1
\}
```

It is available only for axis of [type](option-gl.zAxis3D.md#type) 'value' or 'time'. Native path: minInterval. Native declaration: number. Applicable native nodes: ZAxis3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{name}{The name of the axis. Native path: name. Native declaration: string. Applicable native nodes: ZAxis3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{nameGap}{The gap between the axis name and axis line. Note the distance is in 3D space, not the screen pixel value. Native path: nameGap. Native declaration: number. Applicable native nodes: ZAxis3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{nameTextStyle}{Text style of axis name. Native path: nameTextStyle. Native declaration: Object. Applicable native nodes: ZAxis3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{scale}{It is available only in numerical axis, i.e., [type](option-gl.zAxis3D.md#type): 'value'.

It specifies whether not to contain zero position of axis compulsively. When it is set to be `true`, the axis may not contain zero position, which is useful in the scatter chart for both value axes.

This configuration item is unavailable when the [min](option-gl.zAxis3D.md#min) and [max](option-gl.zAxis3D.md#max) are set. Native path: scale. Native declaration: boolean. Applicable native nodes: ZAxis3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{show}{Whether to display the z-axis. Native path: show. Native declaration: boolean. Applicable native nodes: ZAxis3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{splitArea}{Split area of axis in [grid](../option-gl.md#grid) area. Native path: splitArea. Native declaration: Object. Applicable native nodes: ZAxis3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{splitLine}{Settings related to axis line. Native path: splitLine. Native declaration: Object. Applicable native nodes: ZAxis3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{splitNumber}{The number of segments that the axis is split into. Note that this number serves only as a recommendation, and the true segments may be adjusted based on readability.

This is unavailable for the category axis. Native path: splitNumber. Native declaration: number. Applicable native nodes: ZAxis3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
\item{type}{The type of the axis.

Optional:

*   `'value'` The value axis. Suitable for continuous data.

*   `'category'` The category axis. Suitable for the discrete category data. For this type, the category data must be set through [data](option-gl.zAxis3D.md#data).

*   `'time'` The timeline. Suitable for the continuous timing data. The time axis has a time format compared to the value axis, and the scale calculation is also different. For example, the scale of the month, week, day, and hour ranges can be determined according to the range of the span.

*   `'log'` Logarithmic axis. Suitable for the logarithmic data. Native path: type. Native declaration: string. Applicable native nodes: ZAxis3DOption. Omission inherits the engine/theme value; explicit NULL clears. Within series(target=c(...)), scalar leaves broadcast, complete positional values map in target order, and named values select exact targets. Native arrays remain atomic; perTarget(values=...) explicitly assigns array/object values or selective NULL. Nested options use identically named typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
