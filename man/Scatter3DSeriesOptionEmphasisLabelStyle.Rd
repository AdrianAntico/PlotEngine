\name{Scatter3DSeriesOptionEmphasisLabelStyle}
\alias{Scatter3DSeriesOptionEmphasisLabelStyle}
\title{Scatter3DSeriesOptionEmphasisLabelStyle native ECharts configuration}
\description{Typed configuration for Scatter3DSeriesOption.emphasis.label. Omission inherits existing values; explicit NULL clears a value.}
\usage{Scatter3DSeriesOptionEmphasisLabelStyle(`distance` = .pe_missing, `formatter` = .pe_missing, `position` = .pe_missing, `show` = .pe_missing, `textStyle` = .pe_missing)}
\arguments{
\item{distance}{Distance to the host graphic element.

The distance from the label to the graphic. In a 3D Scatter, this distance is the pixel value of the screen space. In other figures, this distance is the relative 3D distance. Native path: distance. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{formatter}{The formatter of the label content, which supports the string template and the callback function. In either form, `\eqn{\backslash}n` is supported to represent a new line.

**String template:**

The model variation includes:

*   `\{a\}`: series name.
*   `\{b\}`: the name of a data item.
*   `\{c\}`: the value of a data item.

**Example:**

```
formatter: '\{b\}: \{c\}'
```

**Callback function:** Callback function is in form of:

```
(params: Object|Array) => string
```

The `params` is the single data set needed by formatter, which is formed as:

```
\{
    componentType: 'series',
    // Series type
    seriesType: string,
    // Series index in option.series
    seriesIndex: number,
    // Series name
    seriesName: string,
    // Data name, or category name
    name: string,
    // Data index in input data array
    dataIndex: number,
    // Original data as input
    data: Object,
    // Value of data. In most series it is the same as data.
    // But in some series it is some part of the data (e.g., in map, radar)
    value: number|Array|Object,
    // encoding info of coordinate system
    // Key: coord, like ('x' 'y' 'radius' 'angle')
    // value: Must be an array, not null/undefined. Contain dimension indices, like:
    // \{
    //     x: [2] // values on dimension index 2 are mapped to x axis.
    //     y: [0] // values on dimension index 0 are mapped to y axis.
    // \}
    encode: Object,
    // dimension names list
    dimensionNames: Array<String>,
    // data dimension index, for example 0 or 1 or 2 ...
    // Only work in `radar` series.
    dimensionIndex: number,
    // Color of data
    color: string,

\}
```

Note: the usage of encode and dimensionNames can be:

If data is:

```
dataset: \{
    source: [
        ['Matcha Latte', 43.3, 85.8, 93.7],
        ['Milk Tea', 83.1, 73.4, 55.1],
        ['Cheese Cocoa', 86.4, 65.2, 82.5],
        ['Walnut Brownie', 72.4, 53.9, 39.1]
    ]
\}
```

We can get values that corresponding to y axis by:

```
params.value[params.encode.y[0]]
```

If data is:

```
dataset: \{
    dimensions: ['product', '2015', '2016', '2017'],
    source: [
        \{product: 'Matcha Latte', '2015': 43.3, '2016': 85.8, '2017': 93.7\},
        \{product: 'Milk Tea', '2015': 83.1, '2016': 73.4, '2017': 55.1\},
        \{product: 'Cheese Cocoa', '2015': 86.4, '2016': 65.2, '2017': 82.5\},
        \{product: 'Walnut Brownie', '2015': 72.4, '2016': 53.9, '2017': 39.1\}
    ]
\}
```

We can get values that corresponding to y axis by:

```
params.value[params.dimensionNames[params.encode.y[0]]]
``` Native path: formatter. Native declaration: Function|string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{position}{The location of the label.

**Optional:**

*   'top'
*   'left'
*   'right'
*   'bottom' Native path: position. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{show}{Whether to show the label. Native path: show. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{textStyle}{The font style of the label. Native path: textStyle. Native declaration: Object. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
