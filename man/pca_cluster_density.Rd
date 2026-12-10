\name{pca_cluster_density}
\alias{pca_cluster_density}
\title{Density clustering of active PCA rows}
\usage{
pca_cluster_density(x, method = c("dbscan", "hdbscan"), eps = NULL,
    minPts = 5L, dims = NULL, space = c("scores", "preprocessed"),
    borderPoints = TRUE, silhouette = TRUE, max_dist_bytes = 512 * 1024^2)
}
\arguments{
\item{x}{A pca_fit or numeric matrix/data frame.}
\item{method}{DBSCAN or HDBSCAN.}
\item{eps}{Positive finite radius, required only for DBSCAN.}
\item{minPts}{Minimum points parameter, including the point itself.}
\item{dims}{Distinct positive component indices.}
\item{space}{Scores or stored preprocessed classical PCA variables.}
\item{borderPoints}{Include DBSCAN border points; FALSE requests DBSCAN*. Omit for HDBSCAN.}
\item{silhouette}{Compute exact silhouette for non-noise rows when feasible.}
\item{max_dist_bytes}{Approximate distance workspace budget; not a total memory bound.}
}
\description{Detect density-based groups in the active input geometry using optional package dbscan.}
\details{Euclidean distances only. The detected k excludes label zero (noise).
Noise has NA silhouette; conditional silhouette must be interpreted together with coverage. All-noise and one-group results are valid but silhouettes are undefined. HDBSCAN membership strength is not a calibrated posterior probability. No extra scaling or supplementary assignment. A conservative memory guard is applied to HDBSCAN. Results are descriptive.}
\value{A pca_cluster object with engine, keyed membership, number of groups, noise count, coverage and diagnostic status.}
\examples{
if (requireNamespace("dbscan", quietly = TRUE)) {
  z <- rbind(cbind(0:4/20, 0), cbind(3 + 0:4/20, 3), c(10, 10))
  pca_cluster_density(z, eps = 0.3, minPts = 3)
  pca_cluster_density(z, eps = 0.001, minPts = 3)
  pca_cluster_density(z, method = "hdbscan", minPts = 3)
}
}
\seealso{\code{\link{pca_cluster_partition}}, \code{\link{pca_cluster_hierarchical}}}
