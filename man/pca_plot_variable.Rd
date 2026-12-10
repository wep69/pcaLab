\name{pca_plot_variable}
\alias{pca_plot_variable}
\title{Scientific variable contribution and uncertainty graphics}
\usage{
pca_plot_variable(object, type = c("dot", "heatmap", "pareto", "rank",
  "redundancy", "consensus", "eligibility"), ..., style = pca_plot_style())
}
\arguments{
\item{object}{Input accepted by \code{pca_variable_plot_data()}.}
\item{type}{Graphical view.}
\item{...}{Arguments passed to \code{pca_variable_plot_data()}.}
\item{style}{Local editorial style.}
}
\description{Construct ggplot figures for PCA variable metrics and conditional bootstrap intervals.}
\details{Dot plots show original estimates with eligible percentile intervals, and open symbols for insufficient bootstrap draws. Missing estimates are not zero. Heatmaps and Pareto show original estimates only. The cumulative Pareto line has no bootstrap interval. See \code{pca_variable_plot_data()} for numerical data.}
\value{A ggplot object.}
\examples{
if (requireNamespace("ggplot2", quietly=TRUE)) {
  f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=2)
  pca_plot_variable(f,"dot")
  pca_plot_variable(f,"pareto",components=1)
  pca_plot_variable(f,"heatmap",metric="correlation_loading")
}

# Original contributions plus conditional bootstrap intervals.
if (requireNamespace("ggplot2", quietly = TRUE)) {
  f <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 2)
  a <- pca_boot_align(pca_boot_design(pca_boot_plan(f, "iid", confirm = TRUE),
                                    nboot = 12, seed = 42))
  b <- pca_boot_variable_metrics(a, min_valid = 2, min_fraction = 0)
  pca_plot_variable(b, "dot", metric = "contribution_pct")
}
}
