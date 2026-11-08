\encoding{UTF-8}
\name{EquationParams}
\alias{EquationParams}
\title{EquationParams typed configuration}
\description{EquationParams authors native equation configuration. Its Params arguments match typed constructors recursively; JS arguments are explicit callbacks. This value has no observations or execution authority.}
\usage{EquationParams(`zJS` = .pe_missing, `XParams` = .pe_missing, `YParams` = .pe_missing)}
\arguments{
\item{zJS}{Explicit JS(...) callback or native host expression for z. Mutually exclusive with its ordinary/Params alternative. Existing Trust authorization is required; naming grants no execution permission. Ordered/named callback assignments require an explicit multiple SeriesParams target. Native declaration: Function. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: SurfaceSeriesOption.equation.}
\item{XParams}{One XParams value. Independent variable x. Raw configuration dictionaries and a different Params type refuse. Native declaration: Object. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: SurfaceSeriesOption.equation.}
\item{YParams}{One YParams value. The independent variable y. Raw configuration dictionaries and a different Params type refuse. Native declaration: Object. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: SurfaceSeriesOption.equation.}
}
\details{Native fields preserve their ECharts names after normalization. Multiple root components use documented ordered collections. SeriesParams targets exact identities; scalar leaves broadcast, positional assignments require complete coverage, and named assignments select exact targets. perTarget disambiguates native arrays/objects. Update preserves omission versus explicit clearing and the existing replacement contract. TitleParams.subtext prepends local text while retaining required scientific/source context; context visibility cannot be disabled.}
\value{An immutable typed configuration value.}
\examples{EquationParams()}
\seealso{\code{Update}, \code{Lines}}
