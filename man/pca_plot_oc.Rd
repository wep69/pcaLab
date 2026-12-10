\name{pca_plot_oc}
\alias{pca_plot_oc}
\title{Plot Ovalles-Collins selection and bootstrap sensitivity}
\usage{
pca_plot_oc(object, type = c("threshold", "margin", "selection",
  "persistence", "trajectory", "frequency", "eligibility", "count"),
  ..., style = pca_plot_style())
}
\arguments{
\item{object}{Input accepted by \code{pca_oc_plot_data()}.}
\item{type}{Graphical view.}
\item{...}{Arguments to \code{pca_oc_plot_data()}.}
\item{style}{Local editorial style.}
}
\description{Build scientific plots of deterministic and bootstrap Ovalles-Collins summaries.}
\details{Threshold plots show original points and threshold lines; shading denotes threshold uncertainty, not contribution uncertainty. Margin plots show conditional percentile intervals when eligible. Frequency and support heatmaps distinguish missing cells from zero values. Open symbols denote insufficient support. Trajectories show the evaluated grid only.}
\value{A ggplot object.}
\examples{
if(requireNamespace("ggplot2",quietly=TRUE)) {
  f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=2)
  pca_plot_oc(f,"threshold",cutoff=.6)
  pca_plot_oc(f,"trajectory")
  pca_plot_oc(f,"persistence")
}

# Conditional selection frequency, not a p-value or posterior probability.
if (requireNamespace("ggplot2", quietly = TRUE)) {
  f <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 2)
  a <- pca_boot_align(pca_boot_design(pca_boot_plan(f, "iid", confirm = TRUE),
                                    nboot = 12, seed = 42))
  o <- pca_boot_oc(a, cutoffs = c(.50, .60, .70), min_valid = 2, min_fraction = 0)
  pca_plot_oc(o, "frequency")
}
}
