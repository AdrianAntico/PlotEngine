# Historical record. Not current instructions.
# Current calls are Discover(), the exported constructors, typed *Params, Update(), Display(), World(), Save(), Open(), and Export().
# This file keeps an earlier unexported interface as evidence. It is not an active example.

# Presentation readings from the installed package.
# The loadings are the StructuralIntelligence returns in structural-decomposition.R.
# A default bar label reads the returned number. The series keeps that number.
# The reading uses at least four significant digits and adds digits, up to twelve,
# when nearby values would otherwise collapse. tooltip_digits = 6 keeps six
# digits in the tooltip. Each design is applied to its own chart. An explicit
# chart palette is not set on those panels, so the registered design colors
# are the ones that paint.
library(PlotEngine)

structural_path <- system.file("examples", "structural-decomposition.R", package = "PlotEngine")
structural_env <- new.env(parent = globalenv())
sys.source(structural_path, structural_env)

presentation_loadings <- Bars(
  dt = structural_env$structural_loadings,
  XVar = "indicator",
  YVar = "loading",
  group = "scenario",
  TitleParams = TitleParams(text = "Returned loadings"),
  x_label = "Indicator",
  y_label = "Loading",
  legend = "bottom",
  palette = c("#1d4e89", "#0e8f7a"),
  tooltip_digits = 6L,
  native = list(animation = FALSE)
)

presentation_style <- function(title, design) {
  vi_design_apply(
    Bars(
      dt = structural_env$structural_loadings,
      XVar = "indicator",
      YVar = "loading",
      group = "scenario",
      TitleParams = TitleParams(text = title),
      legend = "bottom",
      tooltip_digits = 6L,
      native = list(animation = FALSE)
    ),
    design
  )
}

presentation_board <- vi_board(list(
  vi_panel(presentation_style("Professional", vi_design(style = "professional")), row = 1L, col = 1L, height = "420px"),
  vi_panel(presentation_style("Scientific", vi_design(style = "scientific", harmony = "analogous", colors = "#1d4e89")), row = 1L, col = 2L, height = "420px"),
  vi_panel(presentation_style("Minimal", vi_design(style = "minimal", harmony = "monochromatic", colors = "#1d4e89")), row = 2L, col = 1L, height = "420px"),
  vi_panel(presentation_style("Presentation", vi_design(mode = "dark", style = "presentation", harmony = "complementary", colors = "#7cb4ff")), row = 2L, col = 2L, height = "420px")
), columns = 2L)

presentation_relations <- vi_scene(
  list(
    list(id = "A", x = 0, y = 40, width = 18, height = 9, label = "Need", fill = "#1d4e89"),
    list(id = "B", x = 0, y = 20, width = 18, height = 9, label = "Claim", fill = "#0e8f7a"),
    list(id = "C", x = 0, y = 0, width = 18, height = 9, label = "Repair", fill = "#c4962c"),
    list(id = "D", x = 78, y = 20, width = 20, height = 9, label = "Result", fill = "#c43b52")
  ),
  edges = list(
    list(id = "one", source = "A", target = "D", label = "NECESSARY_FOR"),
    list(id = "two", source = "B", target = "D", label = "REALIZES"),
    list(id = "three", source = "C", target = "D", label = "REPAIRS")
  ),
  annotations = list(list(
    id = "key", text = "Navy needs, teal realizes, gold repairs",
    x = 8, y = -8, color = "#334155"
  )),
  title = "Relationship labels",
  x_range = c(-24, 120), y_range = c(-18, 62)
)

if (sys.nframe() == 0L) {
  print(presentation_loadings)
  print(vi_board_html(presentation_board))
  print(presentation_relations)
}
