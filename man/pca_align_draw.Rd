\name{pca_align_draw}
\alias{pca_align_draw}
\title{Align one classical PCA bootstrap draw without rotating individual eigenaxes}
\usage{
pca_align_draw(fit, draw, gap_tol = 0.05, min_similarity = 0.7)
}
\arguments{
\item{fit}{Reference centered classical PCA fit.}
\item{draw}{One valid compact draw from pca_boot_design.}
\item{gap_tol}{Relative eigengap at or below which axes are flagged.}
\item{min_similarity}{Minimum absolute matched eigenvector inner product.}
}
\value{Matched axes, eligibility flags and separate nested spectral subspaces.}
\description{Align one classical PCA bootstrap draw without rotating individual eigenaxes.}
\details{Global assignment maximizes the sum of absolute inner products.
Signs and permutations act on loadings, scores and correlations together.
Eigenvalues and PVE are permuted only. Small adjacent gaps (including the
first omitted eigenvalue) flag axes; flagged values remain diagnostic only.
Nested subspaces use original spectral order, not matched order. Procrustes
rotations are separate and return a full score covariance, not eigenvalues.
Thresholds are descriptive diagnostics, not calibrated statistical tests.}
\examples{
f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
b <- pca_boot_design(pca_boot_plan(f,"iid",TRUE),5,seed=1)
pca_align_draw(f,b$draws[[which(b$ledger$status=="valid")[1]]])$axis
f <- pca_fit(iris[,1:4],scale=FALSE,ncomp=2)
b <- pca_boot_design(pca_boot_plan(f,"iid",TRUE),5,seed=2)
pca_align_draw(f,b$draws[[which(b$ledger$status=="valid")[1]]],gap_tol=.1)$subspaces
f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=1)
b <- pca_boot_design(pca_boot_plan(f,"iid",TRUE),5,seed=3)
pca_align_draw(f,b$draws[[which(b$ledger$status=="valid")[1]]],min_similarity=.9)$axis
}
