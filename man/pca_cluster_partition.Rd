\name{pca_cluster_partition}
\alias{pca_cluster_partition}
\title{Partition clustering of active PCA rows}
\usage{
pca_cluster_partition(x, k = 3L, method = c("kmeans", "pam", "clara"),
    dims = NULL, metric = c("euclidean", "manhattan"),
    space = c("scores", "preprocessed"), nstart = 25L, seed = NULL,
    silhouette = TRUE, max_dist_bytes = 512 * 1024^2, ...)
}
\arguments{
\item{x}{A pca_fit or numeric matrix/data frame.}
\item{k}{Requested number of groups, less than the row count.}
\item{method}{K-means, PAM or CLARA.}
\item{dims}{Distinct positive component indices.}
\item{metric}{Euclidean or Manhattan; k-means requires Euclidean.}
\item{space}{Scores or stored preprocessed classical PCA variables.}
\item{nstart}{Number of random starts for k-means.}
\item{seed}{Optional local seed, restoring the caller's RNG state.}
\item{silhouette}{Whether to compute exact silhouettes when feasible.}
\item{max_dist_bytes}{Approximate four-vector distance workspace budget.}
\item{...}{Named engine options: k-means algorithm, iter.max, trace;
PAM medoids, do.swap, trace.lev, variant, pamonce;
CLARA samples, sampsize, trace, pamLike, correct.d.}
}
\description{Fit a hard partition to the supplied matrix or the active rows of a PCA fit.}
\details{No additional scaling. CLARA uses R's RNG and defaults to five samples, with pamLike and correct.d enabled. K-means defaults to 100 iterations. The engine result and active row metadata are retained. The budget is not a total memory bound. Exact silhouette may be omitted for large inputs, with status recorded. Euclidean WSS and CH are not reported for Manhattan geometry. Engine warnings remain visible. Supplementary rows are not assigned. Results are descriptive.}
\value{A pca_cluster object with keyed membership, geometry, engine and diagnostics.}
\examples{
pca_cluster_partition(iris[, 1:4], k = 3, seed = 7)
if (requireNamespace("cluster", quietly = TRUE))
  pca_cluster_partition(iris[, 1:4], 3, "pam", metric = "manhattan")
if (requireNamespace("cluster", quietly = TRUE))
  pca_cluster_partition(iris[, 1:4], 3, "clara", seed = 7, samples = 8)

# Cluster treatment means rather than plots; keep the two targets separate.
ex <- pca_example_agronomy(seed = 12)
md <- transform(ex$metadata, observation_id = rownames(ex$data))
d <- pca_data(ex$data, metadata = md)
g <- pca_design(d, "treatment", block = "block", design = "RCBD")
m <- pca_experiment(d, g, level = "means", ncomp = 2)
pca_cluster_partition(m, k = 2, seed = 42)
}
\seealso{\code{\link{pca_cluster_density}}, \code{\link{pca_cluster_hierarchical}}}
