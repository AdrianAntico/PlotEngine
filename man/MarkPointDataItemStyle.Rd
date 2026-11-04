\name{MarkPointDataItemStyle}
\alias{MarkPointDataItemStyle}
\title{MarkPointDataItemStyle native ECharts configuration}
\description{Typed configuration for MarkPointDataItemOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{MarkPointDataItemStyle(`angleAxis` = .pe_missing, `blur` = .pe_missing, `coord` = .pe_missing, `emphasis` = .pe_missing, `itemStyle` = .pe_missing, `label` = .pe_missing, `name` = .pe_missing, `radiusAxis` = .pe_missing, `relativeTo` = .pe_missing, `select` = .pe_missing, `symbol` = .pe_missing, `symbolKeepAspect` = .pe_missing, `symbolOffset` = .pe_missing, `symbolRotate` = .pe_missing, `symbolSize` = .pe_missing, `type` = .pe_missing, `value` = .pe_missing, `valueDim` = .pe_missing, `valueIndex` = .pe_missing, `x` = .pe_missing, `xAxis` = .pe_missing, `y` = .pe_missing, `yAxis` = .pe_missing, `z2` = .pe_missing)}
\arguments{
\item{angleAxis}{Controls the native angle axis setting of MarkPointDataItemOption. Native path: angleAxis. Native declaration: ScaleDataValue. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{blur}{Blur states. Native path: blur. Native declaration: StateOption & StatesMixin['blur']. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{coord}{Coord on any coordinate system Native path: coord. Native declaration: (ScaleDataValue | MarkerStatisticType)[]. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{emphasis}{Emphasis states Native path: emphasis. Native declaration: StateOption & StatesMixin['emphasis'] & \{
           
                                               
          
                                                                     
                                                 
                                  
          
                                           
           
        blurScope?: BlurScope;
           
                                         
           
        disabled?: boolean;
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{itemStyle}{Controls the native item style setting of MarkPointDataItemOption. Native path: itemStyle. Native declaration: ItemStyleOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{label}{Controls the native label setting of MarkPointDataItemOption. Native path: label. Native declaration: SeriesLabelOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{name}{Controls the native name setting of MarkPointDataItemOption. Native path: name. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{radiusAxis}{Controls the native radius axis setting of MarkPointDataItemOption. Native path: radiusAxis. Native declaration: ScaleDataValue. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{relativeTo}{Controls the native relative to setting of MarkPointDataItemOption. Native path: relativeTo. Native declaration: 'container' | 'coordinate'. Literal alternatives: \{"string": ["container", "coordinate"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{select}{Select states Native path: select. Native declaration: StateOption & StatesMixin['select'] & \{
        disabled?: boolean;
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbol}{type of symbol, like `cirlce`, `rect`, or custom path and image. Native path: symbol. Native declaration: string | (T extends never ? never : SymbolCallback<T>). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolKeepAspect}{Controls the native symbol keep aspect setting of MarkPointDataItemOption. Native path: symbolKeepAspect. Native declaration: boolean. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolOffset}{Controls the native symbol offset setting of MarkPointDataItemOption. Native path: symbolOffset. Native declaration: string | number | (string | number)[] | (T extends never ? never : SymbolOffsetCallback<T>). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolRotate}{Controls the native symbol rotate setting of MarkPointDataItemOption. Native path: symbolRotate. Native declaration: number | (T extends never ? never : SymbolRotateCallback<T>). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{symbolSize}{Size of symbol. Native path: symbolSize. Native declaration: number | number[] | (T extends never ? never : SymbolSizeCallback<T>). Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{type}{Controls the native type setting of MarkPointDataItemOption. Native path: type. Native declaration: MarkerStatisticType. Literal alternatives: \{"string": ["average", "min", "max", "median"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{value}{Value to be displayed as label. Totally optional Native path: value. Native declaration: string | number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{valueDim}{Controls the native value dim setting of MarkPointDataItemOption. Native path: valueDim. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{valueIndex}{When using statistic method with type. valueIndex and valueDim can be specify which dim the statistic is used on. Native path: valueIndex. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{x}{Controls the native x setting of MarkPointDataItemOption. Native path: x. Native declaration: number | string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{xAxis}{Controls the native x axis setting of MarkPointDataItemOption. Native path: xAxis. Native declaration: ScaleDataValue. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{y}{Controls the native y setting of MarkPointDataItemOption. Native path: y. Native declaration: number | string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{yAxis}{Controls the native y axis setting of MarkPointDataItemOption. Native path: yAxis. Native declaration: ScaleDataValue. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{z2}{Controls the native z2 setting of MarkPointDataItemOption. Native path: z2. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
