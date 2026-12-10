\name{pca_explorer_analyze}
\alias{pca_explorer_analyze}
\title{Run a reproducible pcaLab Explorer analysis without a browser}
\usage{pca_explorer_analyze(data, settings = list())}
\arguments{
\item{data}{Data frame; selected responses must be complete finite numeric columns (numeric strings accepted).}
\item{settings}{Named list of Explorer settings. Required: variables (response names).}
}
\value{A list with committed settings, source data, fit, optional results, tables, stage ledger, RNG kind and session information.}
\description{Runs the research workflow independently of Shiny. Core failures stop; optional stages record errors and warnings.}
\details{Defaults: centered scaled classical PCA, two components, seed 123, no design, clustering or bootstrap. See the Explorer section of the integrated workflow vignette for settings. Adjusted means use fixed treatment-factor interactions and additive block effects, restricted to independent CRD, RCBD and factorial designs. No arbitrary formulas are evaluated. Bootstrap requires explicit confirmation.}
\examples{
a <- pca_explorer_analyze(iris, list(variables=names(iris)[1:4]))
b <- pca_explorer_analyze(iris, list(variables=names(iris)[1:4], cluster="kmeans"))
c <- pca_explorer_analyze(iris, list(variables=names(iris)[1:4],
  design="CRD", treatment="Species", level="means"))
}
