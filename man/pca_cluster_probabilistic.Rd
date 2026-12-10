\name{pca_cluster_probabilistic}
\alias{pca_cluster_probabilistic}
\title{Gaussian mixture clustering of active PCA rows}
\usage{
pca_cluster_probabilistic(x, k = 3L, dims = NULL,
    space = c("scores", "preprocessed"), seed = NULL, silhouette = TRUE,
    max_dist_bytes = 512 * 1024^2, ...)
}
\arguments{
\item{x}{A pca_fit or real numeric matrix/data frame.}
\item{k}{Fixed number of Gaussian mixture components, at least one.}
\item{dims}{Selected PC indices.}
\item{space}{Scores or stored preprocessed classical PCA variables.}
\item{seed}{Optional local RNG seed.}
\item{silhouette}{Compute descriptive hard-partition silhouette.}
\item{max_dist_bytes}{Approximate distance workspace budget.}
\item{...}{Named Mclust options: modelNames, prior, control, initialization,
warn, verbose. Noise initialization and cached BIC fits are not supported.}
}
\description{Gaussian mixture clustering of active PCA rows.}
\value{A pca_cluster with conditional posterior membership, model_k,
hard cluster count k, entropy, ambiguity, BIC and engine details.}
\details{BIC selects covariance structure at fixed k. Posterior membership
is conditional on the fitted model, not sampling uncertainty or a
calibrated prediction guarantee. Engine warnings are not suppressed.
No additional scaling is performed. WSS, CH and silhouettes refer only
to the maximum-membership partition in Euclidean geometry.}
\examples{

if (requireNamespace("mclust", quietly = TRUE)) {
pca_cluster_probabilistic(iris[, 1:4], 3, modelNames = "EEE")
f <- pca_fit(iris[, 1:4], ncomp = 2)
pca_cluster_probabilistic(f, 2, dims = 1:2, modelNames = "EII")
pca_cluster_probabilistic(iris[, 1:4], 1, modelNames = "EEE")
}
}
