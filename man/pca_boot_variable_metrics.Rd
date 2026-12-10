\name{pca_boot_variable_metrics}
\alias{pca_boot_variable_metrics}
\title{Bootstrap uncertainty of classical PCA variable metrics}
\usage{
pca_boot_variable_metrics(aligned, components = seq_len(aligned$raw$plan$fit$ncomp),
  conf = 0.95, min_valid = 100L, min_fraction = 0.8)
}
\arguments{
\item{aligned}{Output of \code{pca_boot_align}.}
\item{components}{Strictly increasing positive retained indices.}
\item{conf}{Nominal percentile interval level, strictly between zero and one.}
\item{min_valid}{Minimum eligible draws for reporting intervals, at least two.}
\item{min_fraction}{Minimum eligible fraction of all attempted draws.}
}
\value{A list with long \code{axis} and \code{subspace} tables, attempt ledger and settings. Tables contain reference estimates, means, medians, standard deviations, percentile limits, counts and sufficiency flags.}
\description{Summarize conditional uncertainty for centered classical PCA variable geometry.}
\details{Axis summaries use individually eligible matched eigenaxes. For every requested index j, joint metrics use the original leading spectral prefix 1:j, conditioned on a separated boundary, not the matched-axis prefix. The two scopes may use different denominators. Subspace summaries do not imply individual eigenaxis identification. Contributions are percentages; cos2 and communality are proportions. Quantiles use type 7. Intervals are pointwise and conditional on eligibility, and they are approximations, not calibrated confidence limits. A calibration study with 1000 replications per scenario measured conditional coverage from 0.932 to 0.985 against a nominal 0.95; in the separated-axis scenario the nominal 95\% interval covered 0.932 (95\% CI 0.916--0.948), while a near-tied pair over-covered at 0.985 with only 91.2\% of replicates emitting an interval. Report the emission rate and the joint coverage together with the conditional coverage. Insufficient draws suppress limits; descriptive summaries and attempt counts remain.}
\examples{
f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=2)
a <- pca_boot_align(pca_boot_design(pca_boot_plan(f,"iid",TRUE),10,seed=1))
pca_boot_variable_metrics(a,min_valid=2,min_fraction=0)$axis
f <- pca_fit(iris[,1:4], scale=FALSE, ncomp=3)
a <- pca_boot_align(pca_boot_design(pca_boot_plan(f,"iid",TRUE),10,seed=2))
pca_boot_variable_metrics(a,c(1,3),min_valid=2,min_fraction=0)$subspace
d <- pca_data(iris[,1:4],metadata=data.frame(observation_id=rownames(iris),trt=iris$Species))
f <- pca_experiment(d,pca_design(d,"trt"),level="means",ncomp=1)
a <- pca_boot_align(pca_boot_design(pca_boot_plan(f,"stratified",TRUE),10,seed=3))
pca_boot_variable_metrics(a,conf=.90,min_valid=2,min_fraction=0)$axis
}
