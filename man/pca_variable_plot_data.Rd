\name{pca_variable_plot_data}
\alias{pca_variable_plot_data}
\title{Prepare variable contribution graphics without refitting}
\usage{
pca_variable_plot_data(object, type = c("dot", "heatmap", "pareto", "rank",
  "redundancy", "consensus", "eligibility"), metric = NULL,
  scope = c("axis", "subspace"), components = NULL,
  criterion = "contribution", threshold = .90, max_cells = 250000L)
}
\arguments{
\item{object}{Centered classical PCA fit, output of \code{pca_boot_variable_metrics()}, or named list of fits for consensus.}
\item{type}{Dot, heatmap, Pareto, rank, redundancy, consensus or bootstrap eligibility view.}
\item{metric}{Axis: eigenvector, covariance_loading, correlation_loading, cos2 or contribution_pct. Subspace: captured_variance, communality, subspace_contribution_pct or mean_axis_contribution_pct. NULL selects percent contribution.}
\item{scope}{Individual axes or leading spectral subspaces.}
\item{components}{Strictly increasing available indices. NULL selects all. For rank and redundancy these are the selected axes; subspace graphics use prefixes 1:k.}
\item{criterion}{Ranking criterion for rank and redundancy.}
\item{threshold}{Minimum absolute correlation for redundancy grouping.}
\item{max_cells}{Maximum displayed rows or matrix cells.}
}
\description{Prepare keyed data for static figures of variable metrics, uncertainty and descriptive selection.}
\details{For bootstrap summaries the point is the original estimate; limits are conditional pointwise percentile intervals. Insufficient eligible draws suppress intervals but not the reference estimates. Heatmaps and Pareto display original estimates only. The eligibility view uses the fraction of all attempts, not a probability of significance. Rank, redundancy and consensus are descriptive and use original fits. No axes are matched across fits.}
\value{A list containing keyed data, metric, scope, notes and view-specific diagnostics.}
\examples{
f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=2)
pca_variable_plot_data(f, "pareto", components=1)
pca_variable_plot_data(f, "heatmap", metric="cos2")
pca_variable_plot_data(f, "redundancy", threshold=.8)

# Conditional interval and eligibility views, using a small demonstration B.
f <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 2)
a <- pca_boot_align(pca_boot_design(pca_boot_plan(f, "iid", confirm = TRUE),
                                  nboot = 12, seed = 42))
b <- pca_boot_variable_metrics(a, min_valid = 2, min_fraction = 0)
pca_variable_plot_data(b, "dot", metric = "contribution_pct")
pca_variable_plot_data(b, "eligibility")
}
