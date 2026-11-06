\encoding{UTF-8}
\name{BloomParams}
\alias{BloomParams}
\title{BloomParams typed configuration}
\description{BloomParams authors native bloom configuration. Its Params arguments match typed constructors recursively; JS arguments are explicit callbacks. This value has no observations or execution authority.}
\usage{BloomParams(`bloomIntensity` = .pe_missing, `enable` = .pe_missing, `intensity` = .pe_missing)}
\arguments{
\item{bloomIntensity}{The intensity of the bloom. The default is 0.1. Ordinary value only; typed configurations and executable JS refuse in this argument. Native declaration: number. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: componentPostEffectMixinOption.postEffect.bloom.}
\item{enable}{Whether to enable the bloom effect. Ordinary value only; typed configurations and executable JS refuse in this argument. Native declaration: boolean. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: componentPostEffectMixinOption.postEffect.bloom.}
\item{intensity}{Authors the native intensity property. Ordinary value only; typed configurations and executable JS refuse in this argument. Omission inherits native/theme or retained values; explicit None/NULL clears. Arrays retain native ordering; no silent recycling. Enclosing native contexts validate applicability. Native contexts: componentPostEffectMixinOption.postEffect.bloom.}
}
\details{Native fields preserve their ECharts names after normalization. Multiple root components use documented ordered collections. SeriesParams targets exact identities; scalar leaves broadcast, positional assignments require complete coverage, and named assignments select exact targets. perTarget disambiguates native arrays/objects. Update preserves omission versus explicit clearing and the existing replacement contract. TitleParams.subtext prepends local text while retaining required scientific/source context; context visibility cannot be disabled.}
\value{An immutable typed configuration value.}
\examples{BloomParams(enable=TRUE)}
\seealso{\code{Update}, \code{Lines}}
