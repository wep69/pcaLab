\name{pca_boot_control}
\alias{pca_boot_control}
\title{Configure batched bootstrap execution}
\usage{
pca_boot_control(workers = 1L, batch_size = 32L,
  max_result_bytes = Inf, keep_projections = TRUE)
}
\arguments{
\item{workers}{Positive integer number of local R processes; one is sequential.}
\item{batch_size}{Maximum number of attempts transferred per batch.}
\item{max_result_bytes}{Approximate cumulative task-result budget in bytes (Inf disables).}
\item{keep_projections}{Retain rotated scores and loadings for each aligned subspace.}
}
\value{A pca_boot_control object for design refits, alignment and clustering.}
\description{Configure batched bootstrap execution without changing the statistical estimator.}
\details{PSOCK uses an installed copy of the same package version and local library paths. Attempt seeds are assigned before dispatch. There is no automatic retry or fallback on infrastructure errors. The budget is a sum of object.size estimates, not a peak-memory limit; workers duplicate shared input. The compact alignment option retains axes, rotations, covariance and subspace diagnostics, but drops redundant rotated score/loading matrices. Worker thread environment hints may not control all BLAS implementations. Results are intended to agree within numeric tolerance under the same R version, packages, RNG kind and numerical libraries; cross-platform bitwise equality is not promised. Box-Muller normal RNG is not supported in these workflows. Workers must be named explicitly after the dots in clustering calls.}
\examples{
pca_boot_control()
pca_boot_control(workers=2, batch_size=20)
pca_boot_control(keep_projections=FALSE, max_result_bytes=128*1024^2)

# Apply a sequential memory-saving specification to a small refit job.
f <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 2)
ctl <- pca_boot_control(workers = 1, batch_size = 2)
pca_boot_design(pca_boot_plan(f, "iid", confirm = TRUE),
                nboot = 5, seed = 42, control = ctl)$ledger
}
