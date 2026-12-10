\name{pca_project_centroids}
\alias{pca_project_centroids}
\title{Project treatment centroids into an individual-observation PCA}
\usage{
pca_project_centroids(fit, weights = NULL,
  unit_policy = c("error", "equal_units", "equal_rows"), ncomp = fit$ncomp)
}
\arguments{
\item{fit}{Experimental PCA at individual level.}
\item{weights}{Optional within-cell weights; see pca_aggregate.}
\item{unit_policy}{Handling of repeated rows within unit and cell; see pca_aggregate.}
\item{ncomp}{Number of retained components to project.}
}
\description{Project treatment centroids into an individual-observation PCA.}
\details{Means are formed on the original response scale. Score centroids
are computed separately with the same effective weights. They coincide
with projected means only for affine preprocessing (up to rounding).}
\value{Active observation scores, supplementary profile scores and weighted
score centroids, membership and geometry metadata.}
\examples{
d <- pca_data(iris[, 1:4], metadata = data.frame(
observation_id = rownames(iris), trt = iris$Species))
g <- pca_design(d, "trt")
pca_project_centroids(pca_experiment(d, g, ncomp = 2))$profiles
w <- stats::setNames(seq_len(nrow(iris)), rownames(iris))
pca_project_centroids(pca_experiment(d, g, ncomp = 2), weights = w)$profiles
pca_project_centroids(pca_experiment(d, g, transform = "sqrt"),
ncomp = 1)$score_centroids
}
