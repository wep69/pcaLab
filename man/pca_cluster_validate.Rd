\name{pca_cluster_validate}
\alias{pca_cluster_validate}
\title{Validate a fitted clustering}
\usage{
pca_cluster_validate(clustering, max_dist_bytes = 512 * 1024^2)
}
\arguments{
\item{clustering}{A fitted pca_cluster object.}
\item{max_dist_bytes}{Approximate distance workspace budget in bytes.}
}
\description{Validate a fitted clustering.}
\value{List containing metrics, per-row silhouette, observation identifiers and grouped mask.}
\details{Dunn uses minimum intergroup distance divided by maximum intragroup diameter. Davies-Bouldin uses mean Euclidean centroid distances. WSS, CH and Davies-Bouldin are omitted for density methods and non-Euclidean distances. Noise label zero is excluded from silhouette and Dunn. Undefined metrics are NA. BIC and ICL use the maximization convention for Gaussian mixtures. Fuzzy indices describe membership degrees, not probabilities.}
\examples{
pca_cluster_validate(pca_cluster(iris[,1:4], k=3))$metrics
pca_cluster_validate(pca_cluster_hierarchical(iris[,1:4], k=3,
  linkage="average", distance="manhattan"))$metrics
if (requireNamespace("dbscan", quietly=TRUE))
  pca_cluster_validate(pca_cluster_density(iris[,1:4], eps=.4))$metrics
}
