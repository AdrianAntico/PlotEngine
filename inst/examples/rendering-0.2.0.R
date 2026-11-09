# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Rendering and presentation 0.2.0.
# library(PlotEngine)
invisible(vi_config(trust = TRUE))

rain <- list(
  title = list(text = "Rain"),
  tooltip = list(trigger = "axis"),
  legend = list(data = list("Rain", "Evap")),
  xAxis = list(type = "category", data = list("Jan", "Feb", "Mar", "Apr")),
  yAxis = list(type = "value", name = "mm"),
  series = list(
    list(type = "bar", name = "Rain", data = c(12, 18, 9, 15)),
    list(type = "line", name = "Evap", data = c(5, 7, 6, 8))
  )
)
temp <- list(
  title = list(text = "Temp"),
  xAxis = list(type = "category", data = list("Jan", "Feb", "Mar", "Apr")),
  yAxis = list(type = "value", name = "C"),
  dataZoom = list(list(type = "inside")),
  series = list(list(type = "line", name = "Temp", data = c(2.2, 3.1, 4.0, 3.4)))
)

# connect = TRUE calls echarts.connect for this group.
linked <- vi_controls(group = "compare", connect = TRUE, update = "merge")

# Irregular placement. row and col are 1-based CSS cells.
board <- vi_board(list(
  vi_panel(vi_chart(rain, linked), row = 1, col = 1, rowspan = 2, height = "520px"),
  vi_panel(vi_chart(temp, linked), row = 1, col = 2, height = "250px"),
  vi_panel(
    list(
      title = list(text = "Note"),
      xAxis = list(type = "value"),
      yAxis = list(type = "value"),
      series = list(list(
        type = "scatter",
        data = list(list(1, 4), list(2, 7), list(3, 5))
      ))
    ),
    row = 2, col = 2, height = "250px"
  )
), link = "compare")

# Brush stays an ECharts option. The handler receives the chart as this.
brush <- vi_render(vi_chart(
  list(
    brush = list(toolbox = list("rect", "clear")),
    toolbox = list(feature = list(brush = list(type = list("rect", "clear")))),
    xAxis = list(type = "category", data = list("Jan", "Feb", "Mar", "Apr")),
    yAxis = list(type = "value"),
    series = list(list(type = "bar", data = c(10, 22, 28, 43)))
  ),
  vi_controls(on = vi_on(
    "brushSelected",
    "function(params){this.__viBrushBatch = params.batch ? params.batch.length : 0;}"
  ))
))

# Drill-down is this.setOption inside the handler.
drill <- vi_render(vi_chart(
  rain,
  vi_controls(on = vi_on(
    "click",
    "function(params){this.setOption({title:{text:'drilled '+params.name}},{notMerge:false});}"
  ))
))
