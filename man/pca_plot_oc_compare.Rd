\name{pca_plot_oc_compare}
\alias{pca_plot_oc_compare}
\title{Compare Ovalles-Collins graphics}
\usage{
pca_plot_oc_compare(objects, ..., style = pca_plot_style(),
  draw = FALSE, ncol = 2L)
}
\arguments{
\item{objects}{Uniquely named list of at least two fits or bootstrap summaries.}
\item{...}{Common arguments to \code{pca_plot_oc()}.}
\item{style}{Editorial style.}
\item{draw}{Draw panels on the current device.}
\item{ncol}{Number of columns.}
}
\description{Compare original and bootstrap graphics or different PCA levels using independent panels.}
\details{Axes are not automatically matched; their scientific targets and scales may differ.}
\value{Named list of ggplots, invisibly if draw is TRUE.}
\examples{
if(requireNamespace("ggplot2",quietly=TRUE)) {
  f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
  g <- pca_fit(iris[1:100,1:4],scale=TRUE,ncomp=2)
  pca_plot_oc_compare(list(full=f,subset=g))
  pca_plot_oc_compare(list(full=f,subset=g),type="margin")
  pca_plot_oc_compare(list(full=f,subset=g),type="persistence")
}
}
