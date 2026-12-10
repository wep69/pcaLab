\name{pca_boot_plan}
\alias{pca_boot_plan}
\title{Define an explicit case-bootstrap plan for classical PCA}
\usage{
pca_boot_plan(fit, scheme, confirm = FALSE)
}
\arguments{
\item{fit}{Centered classical PCA or pca_experiment fit.}
\item{scheme}{Explicit sampling scheme: iid, stratified, unit, block, whole_plot.}
\item{confirm}{TRUE only after reviewing exchangeability of sampling units.}
}
\value{A pca_boot_plan with source fit, sampling groups, strata and assumptions.}
\description{Define an explicit case-bootstrap plan for classical PCA.}
\details{iid samples rows without design dependence; stratified samples single-row
units within treatment cells; unit samples entire units within between-treatment
and block strata; block samples entire blocks without stratification; whole_plot
samples entire whole plots within block and whole-plot treatment strata.
At least two sampling units per stratum are required. Fixed block strata with
one unit per treatment cannot use unit sampling. Block sampling targets a
population of exchangeable blocks, not conditional inference for fixed blocks.
Arbitrary crossed random effects and unsupported nesting are rejected.}
\examples{

f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=2)
pca_boot_plan(f, "iid", confirm=TRUE)$audit
d <- pca_data(iris[,1:4], metadata=data.frame(observation_id=rownames(iris),trt=iris$Species))
f <- pca_experiment(d,pca_design(d,"trt"),level="means",ncomp=1)
pca_boot_plan(f,"stratified",confirm=TRUE)$audit
m <- expand.grid(trt=LETTERS[1:3],block=1:4); m$observation_id <- paste0("p",1:12)
d <- pca_data(cbind(y=1:12,z=sin(1:12)),observation_id=m$observation_id,metadata=m)
f <- pca_experiment(d,pca_design(d,"trt","block","RCBD"),ncomp=1)
pca_boot_plan(f,"block",confirm=TRUE)$audit

# Negative control: a sampling design must be explicitly confirmed.
f <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 2)
rejected <- try(pca_boot_plan(f, "iid", confirm = FALSE), silent = TRUE)
stopifnot(inherits(rejected, "try-error"))
}
