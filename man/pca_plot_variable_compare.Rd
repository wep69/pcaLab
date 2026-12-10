\name{pca_plot_variable_compare}
\alias{pca_plot_variable_compare}
\title{Compare variable graphics in separate panels}
\usage{
pca_plot_variable_compare(objects, ..., style = pca_plot_style(),
  draw = FALSE, ncol = 2L)
}
\arguments{
\item{objects}{Uniquely named list of at least two fits or bootstrap summaries.}
\item{...}{Common arguments passed to \code{pca_plot_variable()}.}
\item{style}{Local editorial style.}
\item{draw}{Draw a grid of panels on the current device.}
\item{ncol}{Number of panel columns.}
}
\description{Compare figures across distinct PCA fits or bootstrap summaries.}
\details{Separate panels retain their own scales and geometry. No component matching or inference across fits is performed.}
\value{Named list of ggplots; invisible when draw is TRUE.}
\examples{
if (requireNamespace("ggplot2", quietly=TRUE)) {
  a <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
  b <- pca_fit(iris[,1:4],scale=FALSE,ncomp=2)
  pca_plot_variable_compare(list(scaled=a,raw=b))
  pca_plot_variable_compare(list(scaled=a,raw=b),type="heatmap",metric="cos2")
  pca_plot_variable_compare(list(scaled=a,raw=b),scope="subspace",components=2)
}
}
