\name{pca_object_audit}
\alias{pca_object_audit}
\title{Inspect compatibility of a stored PCA fit}
\usage{
pca_object_audit(fit)
}
\arguments{
\item{fit}{A pca_fit object (including legacy S3 fits).}
}
\description{Inspect compatibility of a stored PCA fit.}
\details{Structural checks do not establish numerical validity or safe loading of untrusted serialized objects. Automatic migration is limited to classical and incremental fits with the known layout; other methods require review.}
\value{A list of structural issues, backend callbacks and migration status.}
\examples{
pca_object_audit(pca_fit(iris[, 1:4], ncomp = 2))
f <- pca_fit(iris[, 1:4]); f$schema_version <- NULL; f$version <- "0.1.0"
pca_object_audit(f)
pca_object_audit(pca_fit(iris[, 1:4], method = "incremental", ncomp = 2))
}
