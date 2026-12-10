\name{pca_variable_metrics}
\alias{pca_variable_metrics}
\title{Exact variable metrics for centered classical PCA}
\usage{
pca_variable_metrics(fit, components = seq_len(fit$ncomp), tolerance = 1e-8)
}
\arguments{
\item{fit}{Centered, unweighted classical pca_fit, including experimental fits.}
\item{components}{Strictly increasing retained component indices.}
\item{tolerance}{Relative numerical tolerance for geometry checks (positive, at most 1e-4).}
}
\value{A list with axis and variable tables, component diagnostics and geometry metadata.}
\description{Recompute and verify exact variable geometry from a stored classical PCA fit without refitting or altering the object.}
\details{For a centered processed matrix, eigenvector coefficients are unit-length. Covariance loadings are the eigenvectors times the square root of the eigenvalue. Correlation loadings divide these by the processed variable standard deviation; for unit-variance PCA this divisor is one. Axis contributions are 100 times squared eigenvector coefficients. Cos2 is squared correlation. Cumulative cos2 follows the selected axes only. Subspace contributions weight squared eigenvectors by eigenvalues and sum to 100 across variables; mean axis contributions give equal weight to the selected axes. Captured variance is expressed in processed units squared. Constant variables have undefined correlations and communalities. Numerically null axes are rejected; select positive retained axes explicitly. Axis interpretation may be unstable when eigenvalues are close. Results are descriptive, not tests or confidence intervals. Nonclassical and uncentered geometries are rejected. Legacy contribution fields remain proportions, not percentages.}
\examples{
f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=3)
pca_variable_metrics(f, c(1,2))$axis
f <- pca_fit(iris[,1:4], scale=FALSE, ncomp=3)
pca_variable_metrics(f, c(1,3))$variable
f <- pca_fit(cbind(a=1:5,b=c(2,1,4,2,5),c=rep(3,5)), ncomp=2)
pca_variable_metrics(f, 1)$variable
}
