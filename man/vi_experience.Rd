\name{vi_experience}
\alias{Bars}
\alias{Lines}
\alias{Areas}
\alias{Points}
\alias{Forest}
\alias{Ternary}
\alias{Surface3D}
\alias{vi_design}
\alias{vi_design_apply}
\alias{vi_design_registry}
\alias{vi_design_register}
\alias{vi_design_inspect}
\alias{vi_design_import}
\alias{vi_design_export}
\alias{vi_spec}
\alias{vi_spec_validate}
\alias{vi_spec_render}
\alias{vi_spec_inspect}
\alias{vi_spec_modify}
\alias{vi_spec_update}
\alias{Heatmap}
\alias{Candles}
\alias{Funnel}
\alias{Gauge}
\alias{Diagnostics}
\alias{Boxes}
\alias{Scene}
\alias{Transitions}
\alias{Parallel}
\alias{Evolution}
\alias{vi_design_modify}
\alias{vi_design_update}
\alias{vi_design_combine}
\alias{Display}
\alias{Pie}
\alias{Histogram}
\alias{SurfaceViews}
\alias{Vectors}
\alias{print.vi_display_chart}
\alias{vi_spec_patch}
\title{One-call charts, portable designs and declarative visualization}
\description{Named high-level constructors retain the existing VI chart lifecycle and render when printed. Specifications refer to external prepared datasets and compile through the same public constructors. Design registries are explicit immutable JSON-compatible values.}
\details{The recommended path is Create, Customize, Save. Bars, Lines, Areas and Points accept data/x/y aliases and a curated name or reusable value as theme. Old dt/XVar/YVar and design/registry arguments remain available; conflicting aliases refuse. Derive a reusable value with vi_theme("research", extends="nocturne", colors=c("#FFB454", "#67D4BF"), font_size=15), inspect it by printing, save with vi_save(value,"research.json"), and reopen with vi_theme("research.json"). Named vi_layer styling and vi_customize(chart,series="Plan",line_width=4) avoid positional native arrays. Curated native-backed profiles are available through vi_designs(). vi_design_apply(chart, reusable_theme) applies a vi_theme value to any existing supported family, including native scientific and 3D charts. vi_design_register accepts extends as a trailing argument for flattened, immutable theme inheritance. Explicit named and native choices retain precedence. See the installed \file{HUMAN_AGENT_EXPERIENCE.md} and \file{examples/human-agent-experience.R} for runnable examples. Existing vi_* interfaces remain compatible. Ordinary Bars, Lines, Areas and Points accept a named description for caller-authored accessible text, consistent with scientific views and vi_customize. Use args for constructor parameters and mapping for supplied column roles. Validation checks structure and column existence only; upstream consumers own analytical preparation. Registry import never evaluates code. JavaScript remains available through ordinary native R interfaces; portable specifications deliberately contain no executable callbacks.}
\value{Constructors return retained charts. Registry operations return new lists or JSON text. Specification rendering returns a widget, composition or retained chart with render=FALSE. Specification modification changes the R specification only; vi_spec_update delegates actual browser updates to vi_update and its existing acknowledgement protocol.}
\seealso{\code{vi_bar}, \code{vi_layer}, \code{vi_evolution}, \code{vi_update}}
