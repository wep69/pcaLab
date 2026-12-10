\name{pca_boot_design}
\alias{pca_boot_design}
\title{Refit PCA under a design-preserving case bootstrap}
\usage{
pca_boot_design(plan, nboot = 999L, seed = NULL, keep_fits = FALSE,
  control = NULL)
}
\arguments{
\item{plan}{A validated pca_boot_plan.}
\item{nboot}{Number of attempted samples (no replacement of failed attempts).}
\item{seed}{Optional nonnegative integer seed.}
\item{keep_fits}{Keep complete successful fits in addition to compact geometry.}
\item{control}{Optional execution settings from \code{pca_boot_control}.}
}
\value{List of unaligned draws, per-attempt status, sampling maps and settings.}
\description{Refit PCA under a design-preserving case bootstrap.}
\details{Sequential execution is the default. Use an explicit execution control for local PSOCK workers, batch sizing, and approximate task-result storage limits. See \code{pca_boot_control}. Refits original-scale aggregation, model means, preprocessing and PCA.
Failed or warning-producing draws are retained in the ledger, not retried.
Eigenvalues, loadings, correlations and scores are in raw draw-specific order.
No confidence intervals or component matching are calculated here. Full fits
can be large; use small nboot during exploratory checks. The bootstrap is
conditional on the specified empirical sampling scheme, not a randomization test.}
\examples{

f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
pca_boot_design(pca_boot_plan(f,"iid",TRUE),nboot=5,seed=1)$ledger
d <- pca_data(iris[,1:4],metadata=data.frame(observation_id=rownames(iris),trt=iris$Species))
f <- pca_experiment(d,pca_design(d,"trt"),level="means",ncomp=1)
pca_boot_design(pca_boot_plan(f,"stratified",TRUE),nboot=5,seed=2)$n_valid
m <- expand.grid(trt=LETTERS[1:3],block=1:4); m$observation_id <- paste0("p",1:12)
d <- pca_data(cbind(y=1:12,z=sin(1:12)),observation_id=m$observation_id,metadata=m)
f <- pca_experiment(d,pca_design(d,"trt","block","RCBD"),ncomp=1)
pca_boot_design(pca_boot_plan(f,"block",TRUE),nboot=5,seed=3)$ledger
}
