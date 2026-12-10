\name{pca_plot_cluster_compare}
\alias{pca_plot_cluster_compare}
\title{Separate panels of fitted clustering results}
\usage{
pca_plot_cluster_compare(objects, ..., style = pca_plot_style(), draw = FALSE,
  ncol = 2L)
}
\arguments{
\item{objects}{Uniquely named list of at least two compatible clustering results.}
\item{...}{Common arguments to pca_plot_cluster.}
\item{style}{Local editorial style.}
\item{draw}{Draw a grid of panels on the current device.}
\item{ncol}{Number of columns in the drawn layout.}
}
\description{Compare stored clustering results in separate panels, including distinct experimental levels.}
\details{No common geometry or label matching is imposed. Cluster colours do not imply cross-panel correspondence. Numerical comparison of partitions requires a common set of row identities.}
\value{Named list of ggplot objects; invisible when draw is TRUE.}
\examples{
if (requireNamespace("ggplot2", quietly = TRUE)) {
  z <- iris[seq(1,150,by=5),1:4]
  a <- pca_cluster_hierarchical(z,k=2)
  b <- pca_cluster_hierarchical(z,k=3,linkage="average")
  pca_plot_cluster_compare(list(two=a,three=b))
  pca_plot_cluster_compare(list(two=a,three=b),type="dendrogram")
  pca_plot_cluster_compare(list(two=a,three=b),type="distance",order="tree")
}
}
