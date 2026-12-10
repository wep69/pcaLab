\name{pca_experiment}
\alias{pca_experiment}
\title{Fit PCA of individual observations or treatment means}
\usage{
pca_experiment(data, design, level = "individual", method = "classical",
  center = TRUE, scale = TRUE, ncomp = NULL,
  transform = c("none", "log1p", "sqrt"), weights = NULL,
  unit_policy = c("error", "equal_units", "equal_rows"),
  formula = NULL, random = character(),
  marginal_weights = c("equal", "proportional"), at = list())
}
\arguments{
\item{data}{Validated pca_data contract with complete, nonconstant variables.}
\item{design}{Compatible pca_design contract.}
\item{level}{"individual", "means", "weighted_means" or "adjusted_means".}
\item{method}{Only "classical" is currently implemented.}
\item{center}{Must be TRUE.}
\item{scale}{Scaling method accepted by pca_preprocess; defaults to unit variance.}
\item{ncomp}{Optional positive integer not exceeding the structural rank limit.}
\item{transform}{Element-wise transformation accepted by pca_fit, applied after aggregation.}
\item{weights}{Within-cell weights for weighted_means; see \code{pca_aggregate}.}
\item{formula, random, marginal_weights, at}{Model settings for adjusted_means; see \code{pca_adjusted_means}.}
\item{unit_policy}{Handling of multiple rows in a unit and cell; see \code{pca_aggregate}.}
}
\description{Centered classical PCA of individual observations or observed treatment/time cell profiles, with equal weight for each fitted row. Adjusted means require an explicit model; does not test factor effects. Row-wise inference and resampling are disabled.}
\details{Mean profiles are calculated on the original scale before transformations. All treatment factors and any declared time define cells. No absent cells are imputed. The original data, design, and membership are kept in \code{fit$extra$aggregation}. Weighting observations within cells is not weighted PCA across cells. Adjusted means are stored separately in \code{fit$extra$adjustment}; all fitted profiles receive equal PCA weight.}
\value{A pca_fit object.}
\examples{
m <- data.frame(observation_id = rownames(iris), trt = iris$Species)
d <- pca_data(iris[, 1:4], metadata = m)
f <- pca_experiment(d, pca_design(d, "trt"), ncomp = 2)
head(pca_experiment_scores(f))

m <- expand.grid(trt = c("A", "B", "C"), block = 1:3)
m$observation_id <- paste0("plot", seq_len(nrow(m)))
X <- cbind(yield = seq_len(nrow(m)), height = c(3, 5, 4, 6, 2, 8, 7, 9, 1))
d <- pca_data(X, observation_id = m$observation_id, metadata = m)
pca_experiment(d, pca_design(m[9:1, ], "trt", "block", "RCBD"))

m <- data.frame(observation_id = letters[1:6], trt = rep(c("A", "B"), each = 3),
                plot = rep(1:2, each = 3), day = rep(1:3, 2))
d <- pca_data(cbind(y = 1:6, z = c(2, 4, 3, 6, 5, 8)),
              observation_id = m$observation_id, metadata = m)
f <- pca_experiment(d, pca_design(d, "trt", unit = "plot", time = "day",
                                 design = "repeated"))
f$extra$experiment$n_units

# Arithmetic treatment means; compare to individual geometry separately.
m <- data.frame(observation_id = rownames(iris), trt = iris$Species)
d <- pca_data(iris[, 1:4], metadata = m)
pca_experiment(d, pca_design(d, "trt"), level = "means")

# Explicit within-cell weights.
w <- stats::setNames(seq_len(nrow(iris)), rownames(iris))
pca_experiment(d, pca_design(d, "trt"), level = "weighted_means", weights = w)

if (requireNamespace("emmeans", quietly = TRUE)) {
  pca_experiment(d, pca_design(d, "trt"), level = "adjusted_means",
                 formula = ~ trt)
}
}
