\name{vi_spec_export}
\alias{vi_spec_export}
\alias{vi_spec_import}
\title{Export and reopen portable visualization specifications}
\usage{
vi_spec_export(spec, file = NULL)
vi_spec_import(text = NULL, file = NULL)
}
\arguments{
\item{spec}{An existing shared VI specification.}
\item{file}{Optional JSON file. Export refuses existing files.}
\item{text}{JSON text, or NULL when file is supplied.}
}
\value{Export returns JSON text; import returns a validated specification.}
\description{The existing shared contract retains external data references. No observation tables or executable R expressions are embedded. Rendering and updating use vi_spec_render() and vi_spec_update().}
