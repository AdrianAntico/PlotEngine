\name{vi_designs}
\alias{vi_designs}
\title{Curated native-backed VI designs}
\usage{vi_designs()}
\description{Return the existing portable design registry populated with studio, nocturne, editorial, aurora, copper and ink. These profiles control typography, palettes, axes, tooltips and native themes.}
\value{A vi design registry, suitable for inspection, registration, import and export.}
\examples{
registry <- vi_designs()
vi_design_inspect(registry, "studio")
custom <- vi_design_register(registry, "my-lab",
  settings = list(colors = c("#FFB454", "#67D4BF")),
  extends = "nocturne")
chart <- Bars(data.frame(month=c("Jan","Feb"), value=c(4,7)),
  XVar="month", YVar="value", design="my-lab", registry=custom)
}
