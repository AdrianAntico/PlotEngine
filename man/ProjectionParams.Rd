\encoding{UTF-8}
\name{ProjectionParams}
\alias{ProjectionParams}
\title{ProjectionParams typed configuration}
\description{ProjectionParams authors native projection configuration. Its Params arguments match typed constructors recursively; JS arguments are explicit callbacks. This value has no observations or execution authority.}
\usage{ProjectionParams(`projectJS` = .pe_missing, `streamJS` = .pe_missing, `unprojectJS` = .pe_missing)}
\arguments{
\item{projectJS}{Explicit JS(...) callback or native host expression for project. Mutually exclusive with its ordinary/Params alternative. Existing Trust authorization is required; naming grants no execution permission. Ordered/named callback assignments require an explicit multiple SeriesParams target. Native declaration: (point: number[]) => number[]. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: GeoProjection.}
\item{streamJS}{Explicit JS(...) callback or native host expression for stream. Mutually exclusive with its ordinary/Params alternative. Existing Trust authorization is required; naming grants no execution permission. Ordered/named callback assignments require an explicit multiple SeriesParams target. Native declaration: (outStream: ProjectionStream) => ProjectionStream. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: GeoProjection.}
\item{unprojectJS}{Explicit JS(...) callback or native host expression for unproject. Mutually exclusive with its ordinary/Params alternative. Existing Trust authorization is required; naming grants no execution permission. Ordered/named callback assignments require an explicit multiple SeriesParams target. Native declaration: (point: number[]) => number[]. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: GeoProjection.}
}
\details{Native fields preserve their ECharts names after normalization. Multiple root components use documented ordered collections. SeriesParams targets exact identities; scalar leaves broadcast, positional assignments require complete coverage, and named assignments select exact targets. perTarget disambiguates native arrays/objects. Update preserves omission versus explicit clearing and the existing replacement contract. TitleParams.subtext prepends local text while retaining required scientific/source context; context visibility cannot be disabled.}
\value{An immutable typed configuration value.}
\examples{ProjectionParams()}
\seealso{\code{Update}, \code{Lines}}
