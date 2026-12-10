\name{pca_validate_data}
\alias{pca_validate_data}
\title{Validate a PCA data contract}
\usage{pca_validate_data(object)}
\arguments{\item{object}{A \code{pca_data} object.}}
\description{Checks schema, identifiers, metadata alignment, policies, and audit consistency at the public boundary.}
\value{The unchanged object, invisibly; invalid or stale contracts error.}
\examples{
pca_validate_data(pca_data(iris[, 1:4]))

X <- matrix(1:8, 4)
pca_validate_data(pca_data(X, observation_id = letters[1:4]))

X[1, 1] <- NA_real_
pca_validate_data(pca_data(X, missing = "keep"))

# Reject a duplicated observation key rather than silently merging rows.
x <- matrix(1:8, nrow = 4)
d <- pca_data(x, observation_id = letters[1:4])
d$metadata$observation_id[2] <- d$metadata$observation_id[1]
stopifnot(inherits(try(pca_validate_data(d), silent = TRUE), "try-error"))
}
