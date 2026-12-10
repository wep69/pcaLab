\name{pca_cluster_compare}
\alias{pca_cluster_compare}
\alias{print.pca_cluster_compare}
\title{Compare clustering methods in a common input space}
\usage{
pca_cluster_compare(x, methods = c("kmeans", "pam", "hclust"), k = NULL,
  dims = NULL, nstart = 25, indices = c("silhouette", "ch", "wss"), ...)

\method{print}{pca_cluster_compare}(x, ...)
}
\arguments{
\item{x}{For the print method, an object returned by \code{pca_cluster_compare()}. For the fitting function: A pca_fit or numeric matrix.}
\item{methods}{Distinct supported method names.}
\item{k}{Fixed k for non-density candidates; density methods detect k.}
\item{dims}{Selected PC indices.}
\item{nstart}{Random starts for k-means and fuzzy c-means.}
\item{indices}{Metric names, including dunn, davies_bouldin, bic, icl and fuzzy indices. BIC is an alias for bic.}
\item{...}{Common space, seed, max_dist_bytes, named options or method_options (named list of per-method argument lists).}
}
\description{Compare clustering methods in a common input space.}
\value{A pca_cluster_compare object with comparison, fits, errors and pairwise Rand/ARI.}
\details{Pairwise agreement uses jointly grouped observations and reports common coverage. No overall ranking across geometries or noise coverages is imposed.}
\examples{
pca_cluster_compare(iris[,1:4], methods=c("kmeans","hclust"), k=3, seed=7)
pca_cluster_compare(iris[,1:4], methods="hclust", k=2, indices=c("dunn","davies_bouldin"))
if (requireNamespace("dbscan",quietly=TRUE))
  pca_cluster_compare(iris[,1:4], methods=c("kmeans","dbscan"),
    method_options=list(dbscan=list(eps=.4,minPts=4)))
}
