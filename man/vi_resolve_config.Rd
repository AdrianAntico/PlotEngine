\name{vi_resolve_config}
\alias{vi_resolve_config}
\alias{vi_null}
\alias{vi_clear}
\alias{vi_replace}
\alias{vi_config_theme}
\alias{vi_config_family}
\alias{vi_config_reuse}
\alias{vi_series_override}
\alias{vi_presentation_defaults}
\alias{vi_config_validate}
\alias{vi_config_keys}
\alias{vi_config_schema}
\title{Resolve native ECharts options}
\description{
Resolves one native Apache ECharts option from defaults, a theme, reusable
fragments, chart-family settings, series overrides, and explicit user values.
The result is passed to the existing renderer. Chart constructors are unchanged.
}
\usage{
vi_resolve_config(
  user = list(),
  series = NULL,
  family = NULL,
  reusable = NULL,
  theme = NULL,
  defaults = NULL,
  clear = NULL,
  on_conflict = c("refuse", "report"),
  on_invalid = c("refuse", "report"),
  allow_unknown = FALSE
)

vi_null()

vi_clear()

vi_replace(value)

vi_config_theme(option = list(), extends = NULL, name = NULL, axis = NULL, series = NULL)

vi_config_family(name = NULL, option = NULL, extends = NULL)

vi_config_reuse(id, option)

vi_series_override(target, option, by = c("auto", "index", "name", "id"))

vi_presentation_defaults()

vi_config_validate(option, allow_unknown = FALSE, on_invalid = c("refuse", "report"))

vi_config_keys(component = NULL, series_type = NULL)

vi_config_schema()
}
\arguments{
\item{user}{Explicit native option. A named NULL is JSON null.}

\item{series}{One series override, or a list of them.}

\item{family}{A built-in family name or a family object.}

\item{reusable}{One reusable fragment, or a list in application order.}

\item{theme}{A configuration theme, a \code{vi_theme()} object, or a named option list.}

\item{defaults}{\code{NULL} uses presentation defaults. \code{FALSE} uses none.}

\item{clear}{Option paths to remove. Indexes are 0-based.}

\item{on_conflict}{\code{refuse} or \code{report}.}

\item{on_invalid}{\code{refuse} or \code{report}.}

\item{allow_unknown}{Keep keys the schema does not list and report them.
Known fields still use their declared type.}

\item{value}{Replacement node for \code{vi_replace()}.}

\item{option}{Native option fields.}

\item{extends}{Parent theme or family.}

\item{name}{Theme or family name.}

\item{axis}{Axis role patch applied to axis components that exist.}

\item{id}{Reusable fragment id.}

\item{target}{0-based series index, series name, or series id.}

\item{by}{How \code{target} is matched.}

\item{component}{Root component name, or NULL for root keys.}

\item{series_type}{Series type used by \code{vi_config_keys()}.}
}
\value{
\code{vi_resolve_config()} returns a \code{vi_resolved_config} list with
\code{option} and \code{report}. The other helpers return sentinels, theme and
family objects, or schema metadata.
}
\seealso{
\code{inst/CONFIGURATION_0_3_0.md} for precedence and the Codex call.
}
