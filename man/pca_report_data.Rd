\name{pca_report_data}
\alias{pca_report_data}
\title{Assemble a scientific report from a committed analysis}
\usage{pca_report_data(object, title = "Principal component analysis",
  profile = c("scientific", "teaching"), include_observations = FALSE)}
\arguments{
\item{object}{A pca_fit or pca_explorer_result from a trusted local analysis.}
\item{title}{Plain-text report title.}
\item{profile}{Scientific or teaching interpretation notes.}
\item{include_observations}{Include observation-level tables. Defaults to FALSE.}
}
\value{A pca_scientific_report with full selected tables, notes, fit and figure sources.}
\description{Assemble tables, experimental estimands, available results, stage ledger and reproduction context without refitting or rerunning bootstrap. Standalone fits can compute descriptive summaries from stored geometry.}
\details{Original source data are not explicitly exported as a table. Observation-level tables are optional; figures, labels and metadata may still reveal identities. The report object retains fit objects. Stored legacy inference is not revalidated.}
\examples{
f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=2)
a <- pca_report_data(f)
b <- pca_report_data(f, profile="teaching", include_observations=TRUE)
e <- pca_explorer_analyze(iris, list(variables=names(iris)[1:4]))
c <- pca_report_data(e, title="Iris analysis")
}
