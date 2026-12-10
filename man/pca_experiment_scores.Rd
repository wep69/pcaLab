\name{pca_experiment_scores}
\alias{pca_experiment_scores}
\title{Retrieve PCA scores linked to experimental metadata}
\usage{
pca_experiment_scores(fit)
}
\arguments{
\item{fit}{Fit created by pca_experiment.}
}
\description{Returns a data frame with metadata and scores in fitted row order. Individual fits include .pca_unit_id; mean and adjusted-mean fits include cell IDs and observation/unit counts, not individual unit IDs. Conflicting metadata names are rejected rather than overwritten.}
\value{A keyed data frame.}
\examples{
m <- data.frame(observation_id = rownames(iris), trt = iris$Species)
d <- pca_data(iris[, 1:4], metadata = m)
f <- pca_experiment(d, pca_design(d, "trt"), ncomp = 2)
head(pca_experiment_scores(f))

m <- expand.grid(trt = c("A", "B"), block = 1:3)
m$observation_id <- letters[1:6]
d <- pca_data(cbind(y = 1:6, z = c(1, 4, 3, 2, 6, 5)),
              observation_id = m$observation_id, metadata = m)
f <- pca_experiment(d, pca_design(m[6:1, ], "trt", "block", "RCBD"))
pca_experiment_scores(f)

m$plot <- rep(1:2, each = 3); m$trt <- rep(c("A", "B"), each = 3)
m$day <- rep(1:3, 2)
d <- pca_data(d$data, metadata = m)
f <- pca_experiment(d, pca_design(d, "trt", unit = "plot", time = "day",
                                 design = "repeated"))
table(pca_experiment_scores(f)$.pca_unit_id)

# Scores of observed treatment profiles, not individual replicates.
m <- data.frame(observation_id = rownames(iris), trt = iris$Species)
d <- pca_data(iris[, 1:4], metadata = m)
pca_experiment_scores(pca_experiment(d, pca_design(d, "trt"), level = "means"))
}
