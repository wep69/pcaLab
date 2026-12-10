\name{pca_boot_cluster}
\alias{pca_boot_cluster}
\title{Cluster stability after design-aware PCA refitting}
\usage{
pca_boot_cluster(boot, method = "kmeans", k = NULL, dims = NULL,
  space = c("scores", "preprocessed"), seed = NULL, min_pair_count = 1L,
  max_consensus_bytes = 512 * 1024^2, ..., control = NULL)
}
\arguments{
\item{boot}{A pca_design_bootstrap from pca_boot_design.}
\item{method}{Clustering method accepted by pca_cluster.}
\item{k}{Fixed number of groups; omit for density or height cuts.}
\item{dims}{Selected spectral-order score indices.}
\item{space}{Scores or preprocessed variables (requires keep_fits=TRUE).}
\item{seed}{Optional local RNG seed for clustering starts.}
\item{min_pair_count}{Minimum jointly grouped attempts for consensus.}
\item{max_consensus_bytes}{Approximate workspace budget.}
\item{...}{Named clustering options, fixed across attempts.}
\item{control}{Optional execution settings from \code{pca_boot_control}; use a named argument after \code{...}.}
}
\value{A pca_cluster_stability with conditional consensus and per-attempt ledger.}
\description{Cluster stability after design-aware PCA refitting.}
\details{Sequential execution is the default. Use an explicit execution control for local PSOCK workers, batch sizing, and approximate task-result storage limits. See \code{pca_boot_control}. Uses raw spectral-order scores, not matched axes, and recalculated PCA geometry. Non-Euclidean metrics or axis-dependent covariance models may be sensitive to rotations. For repeated copies with conflicting labels, membership is unknown. Failed PCA or clustering draws are not retried. Presence counts refer to successful clustering attempts. Jaccard and ARI/VI are descriptive; no out-of-bag prediction or prediction strength is computed.}
\examples{
f <- pca_fit(iris[,1:4],ncomp=2)
b <- pca_boot_design(pca_boot_plan(f,"iid",TRUE),nboot=5,seed=1)
pca_boot_cluster(b,"kmeans",k=3,seed=2)$jaccard_summary
pca_boot_cluster(b,"hclust",k=3,linkage="average")$agreement
if(requireNamespace("dbscan",quietly=TRUE))
  pca_boot_cluster(b,"dbscan",eps=.5,minPts=4)$ledger
}
