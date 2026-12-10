\name{pca_variable_consensus}
\alias{pca_variable_consensus}
\title{Compare descriptive variable rankings across experimental PCA levels}
\usage{
pca_variable_consensus(fits, components = NULL, cutoff = 0.50,
  tolerance = 1e-8)
}
\arguments{
\item{fits}{Uniquely named nonempty list of classical correlation PCA fits. Multiple fits must be experimental and share identical source data and design contracts and ordered variable identities.}
\item{components}{Common positive retained indices; NULL uses all indices through the minimum retained count. Select positive axes explicitly when needed.}
\item{cutoff}{Ovalles-Collins cutoff from 0.50 to 0.70.}
\item{tolerance}{Geometry and boundary tolerance.}
}
\description{Combine within-fit consensus ranks and summarize selection on any chosen axis in each fit.}
\details{Fits have equal weights. Within each fit, contribution and persistence have equal weights. Communality is reported but not counted twice because it is proportional to weighted contribution in correlation PCA. The criteria are not independent evidence. No component matching is done: comparisons concern variable summaries in the chosen subspaces. Different transforms and experimental levels may yield different scientific targets and are recorded in detail. Selection fractions count fitted analyses, not independent replications or bootstrap probabilities. No refitting, hypothesis test or automatic removal is performed.}
\value{List with ranking, per-fit detail, rank and logical selection matrices, and settings.}
\examples{
f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=3)
pca_variable_consensus(list(raw=f), 1:2)$ranking
d <- pca_data(iris[,1:4], metadata=data.frame(
  observation_id=rownames(iris), trt=iris$Species))
g <- pca_design(d, "trt")
i <- pca_experiment(d, g, ncomp=2)
m <- pca_experiment(d, g, level="means", ncomp=2)
pca_variable_consensus(list(individual=i, means=m), 1:2)$ranking
pca_variable_consensus(list(individual=i, means=m), 1, cutoff=.70)$detail
}
\seealso{\code{\link{pca_variable_rank}}, \code{\link{pca_compare_levels}}}
