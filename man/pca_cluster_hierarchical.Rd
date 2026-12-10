\name{pca_cluster_hierarchical}
\alias{pca_cluster_hierarchical}
\title{Hierarchical clustering of fitted PCA rows or a numeric matrix}
\usage{
pca_cluster_hierarchical(x, k = NULL, dims = NULL,
  linkage = c("ward.D2", "average", "complete", "single", "mcquitty"),
  distance = c("euclidean", "manhattan", "maximum", "canberra", "minkowski"),
  minkowski_p = 2, height = NULL, space = c("scores", "preprocessed"),
  max_dist_bytes = 512 * 1024^2)
}
\arguments{
\item{x}{A pca_fit object or real numeric matrix/data frame.}
\item{k}{Number of groups (one through n). Defaults to min(3, n-1) if height is absent.}
\item{dims}{Distinct positive component indices for score space.}
\item{linkage}{Ward.D2, average (UPGMA), complete, single or mcquitty (WPGMA).}
\item{distance}{Euclidean, Manhattan, maximum, Canberra or Minkowski distance.}
\item{minkowski_p}{Minkowski exponent, at least one (default two).}
\item{height}{Optional finite nonnegative tree cut height, mutually exclusive with k.}
\item{space}{Scores (or supplied matrix), or the stored preprocessed variables of a classical fit.}
\item{max_dist_bytes}{Approximate workspace budget in bytes, four condensed distance vectors; not a guarantee of total process memory.}
}
\description{Agglomerative hierarchical clustering with explicit distance, linkage, target and cut.}
\details{Ward.D2 requires ordinary Euclidean distances. No extra scaling is performed. Experimental means and individual observations are separate targets. Supplementary projections are not assigned to clusters. Ties can depend on input order. The output is descriptive; silhouettes are NA if undefined or the optional cluster package is absent. The cophenetic correlation is NA for constant distances.}
\value{A pca_cluster object containing a tree, condensed distances, partition, cut, observation IDs, metadata when available, silhouette widths and cophenetic correlation.}
\examples{
f <- pca_fit(iris[, 1:4], ncomp = 2)
pca_cluster_hierarchical(f, k = 3)
pca_cluster_hierarchical(iris[, 1:4], k = 3,
  linkage = "average", distance = "manhattan")
z <- matrix(c(0, 1, 5, 7), ncol = 1)
pca_cluster_hierarchical(z, height = 2, linkage = "single")

# Synthetic agronomy: different active units, not equivalent partitions.
ex <- pca_example_agronomy(seed = 12)
md <- transform(ex$metadata, observation_id = rownames(ex$data))
d <- pca_data(ex$data, metadata = md)
g <- pca_design(d, "treatment", block = "block", design = "RCBD")
i <- pca_experiment(d, g, level = "individual", ncomp = 2)
m <- pca_experiment(d, g, level = "means", ncomp = 2)
pca_cluster_hierarchical(i, k = 3)
pca_cluster_hierarchical(m, k = 3)
}
\seealso{\code{\link{pca_cluster}}, \code{\link{pca_cluster_evaluate}}}
