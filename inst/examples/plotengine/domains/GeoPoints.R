library(PlotEngine)
library(data.table)
args <- commandArgs(trailingOnly = FALSE)
file_arg <- args[grepl("^--file=", args)]
here <- if (length(file_arg)) dirname(sub("^--file=", "", file_arg[[1]])) else getwd()
local <- file.path(here, "ne_110m_admin_0_countries.geojson")
bundled <- system.file(
  "examples/plotengine/domains/ne_110m_admin_0_countries.geojson",
  package = "PlotEngine"
)
path <- if (file.exists(local)) local else bundled
if (!nzchar(path) || !file.exists(path)) stop("Natural Earth resource is not available")
root <- dirname(path)
world <- jsonlite::fromJSON(path, simplifyVector = FALSE)
resource <- MapDefinition("Natural Earth 110m countries", world)
cities <- fread(file.path(root, "cities.csv"))
chart <- GeoPoints(
  data = cities,
  longitude = "longitude",
  latitude = "latitude",
  name = "city",
  symbolSize = 9,
  height = 620,
  map = resource,
  TitleParams = TitleParams(
    text = "Cities on a local world map",
    subtext = "Natural Earth 110m. Supplied city centers."
  )
)
cat(nrow(cities), "cities\n")
