\name{pca_validate_design}
\alias{pca_validate_design}
\title{Validate an experimental design contract}
\usage{pca_validate_design(object, data = NULL)}
\arguments{
\item{object}{A \code{pca_design} object.}
\item{data}{Optional keyed metadata or \code{pca_data} object to check for matching keys and metadata values. Extra metadata columns are allowed.}
}
\description{Rebuilds the contract to detect stale or noncanonical fields and optionally checks metadata by observation identifier.}
\value{The unchanged object invisibly; errors on invalid or incompatible inputs.}
\examples{
m <- data.frame(observation_id = letters[1:4], trt = rep(1:2, 2))
d <- pca_design(m, "trt")
pca_validate_design(d)
pca_validate_design(d, m[4:1, ])
x <- pca_data(matrix(1:8, 4), observation_id = letters[1:4], metadata = m)
pca_validate_design(d, x)

# Negative control: a metadata table omitting one known observation.
m <- data.frame(observation_id = letters[1:4], trt = rep(1:2, 2))
d <- pca_design(m, "trt")
stopifnot(inherits(try(pca_validate_design(d, m[-1, ]),
                      silent = TRUE), "try-error"))
}
