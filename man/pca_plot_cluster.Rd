\name{pca_plot_cluster}
\alias{pca_plot_cluster}
\title{Scientific figures for clustering and bootstrap consensus}
\usage{
pca_plot_cluster(object, type = "scores", ..., style = pca_plot_style(),
  labels = FALSE, centers = TRUE)
}
\arguments{
\item{object}{Stored result compatible with the selected view.}
\item{type}{View as in pca_cluster_plot_data.}
\item{...}{Arguments to pca_cluster_plot_data.}
\item{style}{Local editorial style.}
\item{labels}{Show row labels in scores, tree or heatmap views.}
\item{centers}{Show arithmetic centers of grouped rows in the score view.}
}
\description{Build ggplot2 clustering diagnostics from stored estimates.}
\details{Noise is grey with a separate symbol. Regions are descriptive. Missing consensus entries are grey, not zero. Candidate metrics are shown separately, without universal rankings. No inference or refitting.}
\value{A ggplot object.}
\examples{
if (requireNamespace("ggplot2", quietly = TRUE)) {
  cl <- pca_cluster_hierarchical(iris[seq(1,150,by=5),1:4], k=3)
  pca_plot_cluster(cl, region="ellipse")
  pca_plot_cluster(cl, "dendrogram")
  pca_plot_cluster(pca_cluster_consensus(cbind(c(1,1,2),c(1,2,2))), "support")
}
}
