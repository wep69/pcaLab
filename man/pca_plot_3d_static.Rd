\name{pca_plot_3d_static}
\alias{pca_plot_3d_static}
\title{Orthogonal static projections of three-dimensional plots}
\usage{
pca_plot_3d_static(object, type = "scores", ..., style = pca_plot_style(),
  labels = FALSE, draw = FALSE)
}
\arguments{
\item{object}{Input for \code{pca_3d_data()} or prepared 3D plot data.}
\item{type}{Graphical family; ignored for prepared data.}
\item{...}{Arguments for data preparation; omit with prepared data.}
\item{style}{Local editorial style.}
\item{labels}{Show point labels.}
\item{draw}{Draw the three panels on the current device.}
}
\description{Project the same 3D points and segments onto the three coordinate planes with equal axis units. No refitting.}
\value{Named list of three ggplot objects, invisibly when draw=TRUE.}
\examples{
if(requireNamespace("ggplot2",quietly=TRUE)) {
  f <- pca_fit(iris[,1:4],scale=TRUE,ncomp=3)
  pca_plot_3d_static(f,group=iris$Species)
  pca_plot_3d_static(f,"biplot",vector_scale=3)
  pca_plot_3d_static(f,"loadings",metric="correlation_loading")
}

# Same geometry, static alternatives for print without WebGL.
if (requireNamespace("ggplot2", quietly = TRUE)) {
  ex <- pca_example_agronomy(seed = 12)
  md <- transform(ex$metadata, observation_id = rownames(ex$data))
  d <- pca_data(ex$data, metadata = md)
  g <- pca_design(d, "treatment", block = "block", design = "RCBD")
  m <- pca_experiment(d, g, level = "means", ncomp = 3, scale = TRUE)
  pca_plot_3d_static(m, "experimental", view = "combined", links = TRUE)
}
}
