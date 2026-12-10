\name{pca_cluster_stability}
\alias{pca_cluster_stability}
\alias{print.pca_cluster_stability}
\title{Conditional clustering stability on fixed input geometry}
\usage{
pca_cluster_stability(x, method = "kmeans", k = NULL, dims = NULL,
  nboot = 999, seed = NULL, ..., control = NULL)

\method{print}{pca_cluster_stability}(x, ...)
}
\arguments{
\item{x}{For the print method, an object returned by \code{pca_cluster_stability()}. For the fitting function: A nonexperimental PCA fit or numeric matrix.}
\item{method}{Clustering method.}
\item{k}{Fixed number of groups; omit for density or height cuts.}
\item{dims}{Selected dimensions.}
\item{nboot}{Number of iid row bootstrap attempts.}
\item{seed}{Optional local RNG seed.}
\item{...}{Named engine options, plus space, min_pair_count and max_consensus_bytes.}
\item{control}{Optional execution settings from \code{pca_boot_control}; use a named argument after \code{...}.}
}
\value{A pca_cluster_stability object. Experimental fits require pca_boot_cluster.}
\description{Conditional clustering stability on fixed input geometry.}
\details{Sequential execution is the default. Use an explicit execution control for local PSOCK workers, batch sizing, and approximate task-result storage limits. See \code{pca_boot_control}. Resamples rows of fixed geometry, not the original PCA pipeline. The historical cophenetic_correlation field is a correlation of original Euclidean distances and supported consensus dissimilarities, not a tree cophenetic coefficient. Undefined pairs and singleton peer stability are NA. Use pca_boot_cluster for design-aware refits.}
\examples{
pca_cluster_stability(iris[,1:4],k=3,nboot=5,seed=1)
pca_cluster_stability(iris[,1:4],method="hclust",k=2,nboot=5,seed=2)
if(requireNamespace("dbscan",quietly=TRUE))
  pca_cluster_stability(iris[,1:4],method="dbscan",eps=.5,nboot=5,seed=3)
}
