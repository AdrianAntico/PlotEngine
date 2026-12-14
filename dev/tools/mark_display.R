# Run from an empty output directory with all four packages installed.
library(PlotEngine)
library(DiagramEngine)

data <- data.table::data.table(
  Minutes = c(3, 6, 15, 4, 8, 12, 11), Region = c("North", "South", "West", "South", "North", "West", "South"),
  Store = c("Lake", "Port", "Hill", "Park", "Bay", "Cove", "Vale"),
  Orders = c(12, 18, 23, 9, 10, 15, 14)
)
data[, Load := Orders*2]
chart <- PlotEngine::Points(data, x = "Minutes", y = "Orders", keys = "Store")
detail <- PlotEngine::Bars(data, x = "Store", y = "Orders", TitleParams = PlotEngine::TitleParams(text = "Matching orders"))
tbl <- TableEngine::Table(data[.N:1], ColumnStyleParams = TableEngine::ColumnStyleParams("Orders", align = "right"))
note <- TextEngine::Text(
  TextEngine::Heading("{{sum:Orders}} orders to dispatch", level = 2),
  TextEngine::Paragraph(paste("Stores: {{count}}. Locations: {{keys}}.",
                              "The first chart keeps every store available.")),
  TextEngine::Paragraph("Select stores in any chart. Click again to remove a store."),
  ThemeParams = TextEngine::ThemeParams(mode = "ink"),
  TypographyParams = TextEngine::TypographyParams(font_family = "sans-serif")
)
nodes <- Map(function(key, label, pos) {
  Node(key, label, NodeParams = NodeParams(x = pos, y = 100, width = 140, height = 72))
}, letters[1:3], c("Pack {{sum:Orders}}", "Load vans", "Stops: {{count}}"), c(20, 200, 380), USE.NAMES = FALSE)
route <- Diagram(nodes, list(Edge("ab", "a", "b"), Edge("bc", "b", "c")),
                 title = "Dispatch {{sum:Orders}} orders", ThemeParams = DiagramEngine::ThemeParams(mode = "ink"))

edges <- data.table::data.table(source="Lake", target=data$Store[-1], value=1)
stores <- data[, .(id=Store, label=Store, parent=c(NA,rep("Lake",6)))]
labels <- list(Store=data$Store)
geo <- jsonlite::fromJSON(system.file("examples/plotengine/domains/regions.geojson",
                                      package="PlotEngine"), simplifyVector=FALSE)
area <- MapDefinition("Dispatch",geo)
zones <- data.table::data.table(Zone=c("West","East","North"),Orders=c(12,18,23),
                                lon=c(5,17,11),lat=c(5,5,17))
areas <- list(Store=c("Lake","Port","Hill"))
stores[,value := c(101,18,23,9,10,15,14)]
spread <- data[, .(Store,low=Orders,open=Orders+1,mid=Orders+2,close=Orders+3,high=Orders+4)]
bins <- data.table::data.table(start=0:6,end=1:7,count=data$Orders)
days <- data.table::data.table(day=paste0("2026-03-0",1:7),Orders=data$Orders)
mix <- data.table::data.table(a=c(.1,.2,.3,.4,.5,.6,.7),b=c(.3,.4,.2,.1,.3,.2,.1),
                             c=c(.6,.4,.5,.5,.2,.2,.2))
heat <- Heatmap(data, x="Store", y="Region", value="Orders")
for (bad in list(list(), list(list(Store="Port")), list(list(Store=rep("unknown",7))))) {
  message <- tryCatch({
    PlotEngine::Display(list(heat,tbl),link_by="Store",link_marks=bad)
    ""
  },error=conditionMessage)
  stopifnot(grepl("link_marks",message))
}
display <- PlotEngine::Display(list(
  Pie(data, label="Store", value="Orders"),
  Funnel(data, label="Store", value="Orders"), tbl, detail, note, route,
  heat,
  Network(stores, edges),
  Sankey(edges, source="source", target="target", value="value"),
  Tree(stores, id="id", parent="parent", label="label"),
  Points3D(data, x="Minutes", y="Orders", z="Load"),
  Bar3D(data, x="Minutes", y="Orders", z="Load"), chart,
  Choropleth(zones,"Zone","Orders",area), GeoPoints(zones,"lon","lat",area),
  Treemap(stores,roots="Lake",label="label"), Sunburst(stores,roots="Lake",label="label"),
  Radar(data,variables=c("Minutes","Orders","Load"),
        bounds=list(Minutes=c(0,50),Orders=c(0,50),Load=c(0,50)),label="Store"),
  PolarScatter(data,"Load","Minutes"),
  Boxes(spread,label="Store",lower="low",q1="open",median="mid",q3="close",upper="high"),
  Candles(spread,x="Store"),
  Chord(stores,edges),Transitions(stores,edges,source="source",target="target",value="value"),
  Histogram(bins,lower="start",upper="end",count="count"),
  Forest(spread,label="Store",estimate="mid",lower="low",upper="high"),
  Parallel(data,variables=c("Minutes","Orders","Load"),id="Store"),
  Calendar(days,date="day",value="Orders"),
  Ternary(mix,a="a",b="b",c="c"),
  Vectors(spread,x="low",y="open",xend="mid",yend="high"),
  Distribution(data,x="Minutes",y="Orders",kind="qq"),
  Lines(data,x="Store",y="Orders", SeriesParams=PlotEngine::SeriesParams(showSymbol=TRUE,symbolSize=10)),Areas(data,x="Store",y="Orders", SeriesParams=PlotEngine::SeriesParams(showSymbol=TRUE,symbolSize=10))),
  columns=2, link_by="Store", link_selection="multiple",
  link_marks=list(NULL,NULL,NULL,labels,NULL,NULL,NULL,labels,labels,NULL,areas,areas,NULL,NULL,NULL,labels,
                  labels,labels,NULL,NULL,labels,labels,NULL,labels,labels,labels,labels,NULL,NULL),
  titles=c("Orders","Volume","Store detail","Matching orders","Selected stores",
           "Dispatch","Regions","Network","Flow","Hierarchy","Points","Heights","Brush",
           "Service areas","Locations","Treemap","Rings","Profiles","Polar",
           "Ranges","Sessions","Transfers","Steps","Bins","Intervals","Measures","Days",
           "Fractions","Vectors","Quantiles","Trend","Area"))
PlotEngine::Save(display,"r.rds")
PlotEngine::Export(PlotEngine::Open("r.rds"),"r")
