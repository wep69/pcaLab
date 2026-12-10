\name{pca_project_replicates}
\alias{pca_project_replicates}
\title{Project original observations into a fitted mean-profile PCA}
\usage{
pca_project_replicates(fit, ncomp = fit$ncomp)
}
\arguments{
\item{fit}{Experimental PCA at means, weighted_means or adjusted_means level.}
\item{ncomp}{Number of retained components to project.}
}
\description{Project original observations into a fitted mean-profile PCA.}
\details{The preprocessing and axes are frozen. Raw repetitions are not
adjusted residuals. For nonlinear transformations the average of projected
scores need not equal the projection of the original-scale mean. No inference.}
\value{A list with supplementary scores, active profiles, source membership,
weighted projected score centroids (unadjusted fits only), and geometry metadata.}
\examples{
d <- pca_data(iris[, 1:4], metadata = data.frame(
observation_id = rownames(iris), trt = iris$Species))
g <- pca_design(d, "trt")
head(pca_project_replicates(pca_experiment(d, g, level = "means"))$observations)
w <- stats::setNames(seq_len(nrow(iris)), rownames(iris))
pca_project_replicates(pca_experiment(d, g, level = "weighted_means",
weights = w), ncomp = 1)$score_centroids
pca_project_replicates(pca_experiment(d, g, level = "means",
transform = "log1p"))$score_centroids
}
