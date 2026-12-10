\name{pca_data}
\alias{pca_data}
\alias{print.pca_data}
\title{Construct a validated PCA data contract}
\usage{
pca_data(data, observation_id = NULL, metadata = NULL,
  variable_metadata = NULL, missing = c("keep", "fail"),
  constant = c("flag", "fail"))
\method{print}{pca_data}(x, ...)
}
\arguments{
\item{data}{Numeric matrix or data frame, at least two rows and one column.}
\item{observation_id}{Optional unique row identifiers; defaults to row names or generated identifiers.}
\item{metadata}{Optional data frame with key \code{observation_id}.}
\item{variable_metadata}{Optional data frame with key \code{variable_id} matching the response column names.}
\item{missing}{Policy \code{"keep"} or \code{"fail"}; no rows are removed.}
\item{constant}{Policy \code{"flag"} or \code{"fail"} for constant variables or variables with fewer than two observed values. Entirely missing variables are always rejected.}
\item{x}{A \code{pca_data} object.}
\item{...}{Unused.}
}
\description{Stores a numeric response matrix and keyed observation and variable metadata. Metadata are matched by identifier, not by row position. This contract does not yet define experimental units or exchangeability.}
\value{A versioned S3 \code{pca_data} object with matrix \code{data}, aligned \code{metadata}, \code{variable_metadata}, policies and diagnostic \code{audit}. The print method returns it invisibly.}
\examples{
d <- pca_data(iris[, 1:4])
pca_validate_data(d)
f <- pca_fit(d, scale = TRUE, ncomp = 2)

X <- matrix(1:12, 4, dimnames = list(letters[1:4], c("N", "P", "K")))
m <- data.frame(observation_id = rev(letters[1:4]), block = c(2, 2, 1, 1))
pca_data(X, metadata = m)$metadata

X[1, 1] <- NA_real_
pca_data(X, missing = "keep")$audit
}
