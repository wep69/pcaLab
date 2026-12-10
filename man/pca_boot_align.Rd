\name{pca_boot_align}
\alias{pca_boot_align}
\title{Align design-bootstrap draws and summarize axis and subspace stability}
\usage{
pca_boot_align(boot, gap_tol = 0.05, min_similarity = 0.7, control = NULL)
}
\arguments{
\item{boot}{Raw pca_design_bootstrap from pca_boot_design.}
\item{gap_tol}{Relative adjacent eigengap diagnostic.}
\item{min_similarity}{Minimum matched-axis similarity.}
\item{control}{Optional execution settings from \code{pca_boot_control}.}
}
\value{Aligned draws, alignment ledger and diagnostic summaries; raw draws preserved.}
\description{Align design-bootstrap draws and summarize axis and subspace stability.}
\details{Sequential execution is the default. Use an explicit execution control for local PSOCK workers, batch sizing, and approximate task-result storage limits. See \code{pca_boot_control}. Retains attempted indices and distinguishes failed refits, failed
alignment and flagged axes. Fractions report their denominators explicitly.
No intervals, p-values or rotated-axis eigenvalues are produced.}
\examples{
f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
pca_boot_align(pca_boot_design(pca_boot_plan(f,"iid",TRUE),5,seed=1))$axis_summary
f <- pca_fit(iris[,1:4],scale=FALSE,ncomp=2)
pca_boot_align(pca_boot_design(pca_boot_plan(f,"iid",TRUE),5,seed=2))$subspace_summary
d <- pca_data(iris[,1:4],metadata=data.frame(observation_id=rownames(iris),trt=iris$Species))
f <- pca_experiment(d,pca_design(d,"trt"),level="means",ncomp=1)
pca_boot_align(pca_boot_design(pca_boot_plan(f,"stratified",TRUE),5,seed=3))$ledger
}
