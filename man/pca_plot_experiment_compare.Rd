\name{pca_plot_experiment_compare}
\alias{pca_plot_experiment_compare}
\title{Compare experimental PCA panels}
\usage{
pca_plot_experiment_compare(fits, ..., style = pca_plot_style(),
  draw = FALSE, ncol = 2L)
}
\arguments{
\item{fits}{Uniquely named list of fits sharing identical source contracts.}
\item{...}{Arguments to pca_plot_experiment, common to all panels.}
\item{style}{Local editorial style.}
\item{draw}{Draw panels on current device.}
\item{ncol}{Number of panel columns.}
}
\description{Compare experimental PCA panels using frozen experimental PCA geometry.}
\details{Each panel retains its own axis signs, scale and variance denominator. Panels are not superimposed or aligned. Use pca_compare_levels for numerical comparisons.}
\value{Named list of ggplot panels (invisible if drawn).}
\examples{
d <- pca_data(iris[, 1:4], metadata = data.frame(
  observation_id = rownames(iris), trt = iris$Species))
g <- pca_design(d, "trt")
i <- pca_experiment(d, g, ncomp = 2)
m <- pca_experiment(d, g, level = "means", ncomp = 2)
if (requireNamespace("ggplot2", quietly = TRUE)) {
  pca_plot_experiment_compare(list(individual = i, means = m))
  pca_plot_experiment_compare(list(individual = i, means = m), view = "combined")
  pca_plot_experiment_compare(list(individual = i, means = m), dims = c(2, 1),
    style = pca_plot_style(palette = "grayscale"))
}
}
