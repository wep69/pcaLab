\name{pca_cluster_fuzzy}
\alias{pca_cluster_fuzzy}
\title{Fuzzy c-means clustering of active PCA rows}
\usage{
pca_cluster_fuzzy(x, k = 3L, dims = NULL,
    space = c("scores", "preprocessed"), m = 2, nstart = 10L,
    iter.max = 300L, reltol = 1e-8, seed = NULL, silhouette = TRUE,
    max_dist_bytes = 512 * 1024^2)
}
\arguments{
\item{x}{A pca_fit or real numeric matrix/data frame.}
\item{k}{Number of fuzzy groups, at least two and less than row count.}
\item{dims}{Selected PC indices.}
\item{space}{Scores or stored preprocessed classical PCA variables.}
\item{m}{Fuzzifier greater than one.}
\item{nstart}{Number of random initializations.}
\item{iter.max}{Maximum iterations per initialization.}
\item{reltol}{Positive engine stopping tolerance.}
\item{seed}{Optional local RNG seed.}
\item{silhouette}{Compute hard-partition silhouette when defined.}
\item{max_dist_bytes}{Approximate distance workspace budget.}
}
\description{Fuzzy c-means clustering of active PCA rows.}
\value{A pca_cluster with fuzzy membership, centers, objective, per-start
diagnostics, partition coefficient, modified coefficient and Xie-Beni index.}
\details{Uses e1071 batch c-means with equal row weights and Euclidean
distances. Only finite starts below the iteration cap are eligible;
the lowest recomputed objective is retained. This is not a global optimum
or independent convergence certificate. Fuzzy degrees are not probabilities.
Xie-Beni is undefined for coincident centers. No extra scaling.}
\examples{

if (requireNamespace("e1071", quietly = TRUE)) {
pca_cluster_fuzzy(iris[, 1:4], 3, seed = 7)
f <- pca_fit(iris[, 1:4], ncomp = 2)
pca_cluster_fuzzy(f, 2, m = 1.5, seed = 8)
pca_cluster_fuzzy(iris[, 1:4], 3, m = 2.5, seed = 9)
}
}
