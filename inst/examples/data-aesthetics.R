library(VisualizationIntelligence)
points <- data.frame(name=c("A","B","C"),x=c(1,2,3),response=c(2,4,3),weight=c(1,4,9),region=c("East","West","East"))
chart <- vi_scatter(points,"x","response",color_by="region",size_by="weight",
                    label_by="name",tooltip_fields=c("name","response","weight"),
                    size_range=c(6,30),color_scale=c("#1763b1","#ed8b2c"))
chart
# Common mappings also work with mixed layers through vi_create().
# These are native visual encodings; the supplied analytical values are unchanged.
vi_customize(chart,label_by=NULL,tooltip_fields=c("region","response"))
