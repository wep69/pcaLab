\name{pca_variable_rank}
\alias{pca_variable_rank}
\title{Rank variables on selected classical PCA axes}
\usage{
pca_variable_rank(fit, components = seq_len(fit$ncomp),
  criterion = c("contribution", "communality", "mean_contribution",
    "persistence", "consensus"), tolerance = 1e-8)
}
\arguments{
\item{fit}{Centered classical PCA fit.}
\item{components}{Strictly increasing positive retained component indices.}
\item{criterion}{Ranking criterion. Persistence and consensus require correlation PCA.}
\item{tolerance}{Geometry and boundary diagnostic tolerance.}
}
\description{Rank variables without refitting PCA or deleting variables.}
\details{Contribution uses eigenvalue-weighted subspace contribution; mean contribution gives equal weight to axes. Communality is the selected-axis sum of squared correlations. Persistence is the continuous Ovalles-Collins interval fraction for selection on any chosen axis. Consensus ranks the mean of the contribution and persistence ranks with equal weights. For correlation PCA, weighted contribution and communality are proportional; communality is reported separately rather than counted twice. Ties use average ranks; display order is the original variable order. Constant variables have undefined communality. No inferential interpretation is warranted.}
\value{List containing ranking table, criterion, components, geometry and tie policy. Rank 1 is best.}
\examples{
f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=3)
pca_variable_rank(f, 1:2)$ranking
pca_variable_rank(f, c(1,3), "persistence")$ranking
f2 <- pca_fit(iris[,1:4], scale=FALSE, ncomp=3)
pca_variable_rank(f2, 1:2, "communality")$ranking
}
\seealso{\code{\link{pca_variable_metrics}}, \code{\link{pca_oc_sensitivity}}}
