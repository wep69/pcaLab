\name{pca_compare_levels}
\alias{pca_compare_levels}
\title{Compare experimental PCA levels on common source observations}
\usage{
pca_compare_levels(fits, ncomp = NULL, tol = sqrt(.Machine$double.eps))
}
\arguments{
\item{fits}{Named list of at least two classical experimental PCA fits.}
\item{ncomp}{Common number of retained components (default: minimum retained).}
\item{tol}{Relative singular-value tolerance for score rank checks.}
}
\description{Compare experimental PCA levels on common source observations.}
\details{Fits must share identical original data and design contracts.
All original observations are projected into each frozen geometry, then
scores are centered for comparison. Different preprocessing is allowed:
comparison concerns induced score subspaces on these rows, not raw loading
directions. The overlap is sign- and rotation-invariant within the selected
spaces; a near-tied truncation boundary is flagged as potentially unstable. Fit-specific
explained variance has different denominators and is not a performance ranking.
This is descriptive, not a hypothesis test or out-of-sample validation.}
\value{Fit summaries, pairwise principal angles in degrees, mean squared
canonical cosine (subspace overlap), and absolute score-correlation matrices.}
\examples{
d <- pca_data(iris[, 1:4], metadata = data.frame(
observation_id = rownames(iris), trt = iris$Species))
g <- pca_design(d, "trt")
i <- pca_experiment(d, g, ncomp = 2)
m <- pca_experiment(d, g, level = "means", ncomp = 2)
pca_compare_levels(list(individual = i, means = m))$pairs
w <- stats::setNames(seq_len(nrow(iris)), rownames(iris))
b <- pca_experiment(d, g, level = "weighted_means", weights = w, ncomp = 2)
pca_compare_levels(list(means = m, weighted = b), ncomp = 1)$angles
pca_compare_levels(list(raw = i, transformed = pca_experiment(d, g,
transform = "log1p", ncomp = 2)))$score_correlations
}
