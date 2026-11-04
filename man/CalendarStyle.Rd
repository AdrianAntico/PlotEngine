\name{CalendarStyle}
\alias{CalendarStyle}
\title{CalendarStyle native ECharts configuration}
\description{Typed configuration for CalendarOption. Omission inherits existing values; explicit NULL clears a value.}
\usage{CalendarStyle(`bottom` = .pe_missing, `cellSize` = .pe_missing, `coord` = .pe_missing, `coordinateSystem` = .pe_missing, `coordinateSystemUsage` = .pe_missing, `dayLabel` = .pe_missing, `height` = .pe_missing, `id` = .pe_missing, `itemStyle` = .pe_missing, `left` = .pe_missing, `mainType` = .pe_missing, `monthLabel` = .pe_missing, `name` = .pe_missing, `orient` = .pe_missing, `range` = .pe_missing, `right` = .pe_missing, `splitLine` = .pe_missing, `top` = .pe_missing, `type` = .pe_missing, `width` = .pe_missing, `yearLabel` = .pe_missing, `z` = .pe_missing, `zlevel` = .pe_missing)}
\arguments{
\item{bottom}{Controls the native bottom setting of CalendarOption. Native path: bottom. Native declaration: PositionSizeOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{cellSize}{Controls the native cell size setting of CalendarOption. Native path: cellSize. Native declaration: number | 'auto' | (number | 'auto')[]. Literal alternatives: \{"string": ["auto"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{coord}{Controls the native coord setting of CalendarOption. Native path: coord. Native declaration: CoordinateSystemDataCoord. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{coordinateSystem}{Controls the native coordinate system setting of CalendarOption. Native path: coordinateSystem. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{coordinateSystemUsage}{Controls the native coordinate system usage setting of CalendarOption. Native path: coordinateSystemUsage. Native declaration: CoordinateSystemUsageOption. Literal alternatives: \{"string": ["data", "box"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{dayLabel}{Controls the native day label setting of CalendarOption. Native path: dayLabel. Native declaration: Omit<LabelOption, 'position'> & \{
           
                             
           
        firstDay?: number;
           
                                                  
                                              
           
        margin?: number | string;
           
                                                                  
           
        position?: 'start' | 'end';
           
                            
          
                                                                                                              
                                                                                       
                                       
           
        nameMap?: string | string[];
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{height}{Controls the native height setting of CalendarOption. Native path: height. Native declaration: PositionSizeOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{id}{Controls the native id setting of CalendarOption. Native path: id. Native declaration: OptionId. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{itemStyle}{Controls the native item style setting of CalendarOption. Native path: itemStyle. Native declaration: ItemStyleOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{left}{Controls the native left setting of CalendarOption. Native path: left. Native declaration: PositionSizeOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{mainType}{Controls the native main type setting of CalendarOption. Native path: mainType. Native declaration: 'calendar'. Literal alternatives: \{"string": ["calendar"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{monthLabel}{Controls the native month label setting of CalendarOption. Native path: monthLabel. Native declaration: Omit<LabelOption, 'position'> & \{
           
                                                    
           
        margin?: number;
           
                                                                         
           
        position?: 'start' | 'end';
           
                             
          
                                                                                                              
                                                                                       
                                    
           
        nameMap?: string | string[];
        formatter?: string | ((params: CalendarMonthLabelFormatterCallbackParams) => string);
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{name}{Controls the native name setting of CalendarOption. Native path: name. Native declaration: OptionName. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{orient}{Controls the native orient setting of CalendarOption. Native path: orient. Native declaration: LayoutOrient. Literal alternatives: \{"string": ["vertical", "horizontal"]\}. Other declared type alternatives remain available. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{range}{// one year range: 2017 // one month range: '2017-02' //  a range range: ['2017-01-02', '2017-02-23'] // note: they will be identified as ['2017-01-01', '2017-02-01'] range: ['2017-01', '2017-02'] Native path: range. Native declaration: OptionDataValueDate | (OptionDataValueDate)[]. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{right}{Controls the native right setting of CalendarOption. Native path: right. Native declaration: PositionSizeOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{splitLine}{Controls the native split line setting of CalendarOption. Native path: splitLine. Native declaration: \{
        show?: boolean;
        lineStyle?: LineStyleOption;
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{top}{Controls the native top setting of CalendarOption. Native path: top. Native declaration: PositionSizeOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{type}{Controls the native type setting of CalendarOption. Native path: type. Native declaration: string. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{width}{Controls the native width setting of CalendarOption. Native path: width. Native declaration: PositionSizeOption. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{yearLabel}{Controls the native year label setting of CalendarOption. Native path: yearLabel. Native declaration: Omit<LabelOption, 'position'> & \{
           
                                                   
           
        margin?: number;
           
                                                                        
           
        position?: 'top' | 'bottom' | 'left' | 'right';
        formatter?: string | ((params: CalendarYearLabelFormatterCallbackParams) => string);
    \}. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{z}{Controls the native z setting of CalendarOption. Native path: z. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
\item{zlevel}{Controls the native zlevel setting of CalendarOption. Native path: zlevel. Native declaration: number. Omission inherits the engine/theme value; explicit NULL clears. Nested options use typed constructors. Invalid authored values are refused.}
}
\value{An immutable typed PlotEngine configuration value.}
\seealso{\code{Update}, \code{Lines}}
