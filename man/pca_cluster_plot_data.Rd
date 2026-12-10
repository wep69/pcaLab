\name{pca_cluster_plot_data}
\alias{pca_cluster_plot_data}
\title{Prepare keyed clustering graphics without refitting}
\usage{
pca_cluster_plot_data(object, type = c("scores", "dendrogram", "distance",
  "silhouette", "membership", "ambiguity", "outlier", "consensus", "support",
  "jaccard", "agreement", "stability", "noise", "evaluation"),
  dims = c(1L, 2L), region = c("none", "hull", "ellipse"), mass = .95,
  order = c("input", "cluster", "tree"), metric = "silhouette",
  max_cells = 250000L, max_dist_bytes = 512 * 1024^2)
}
\arguments{
\item{object}{A fitted pca_cluster, a consensus/stability result, or a candidate evaluation/grid/comparison result, depending on type.}
\item{type}{View to prepare. Scores, distance, silhouette, membership, ambiguity and outlier use fitted cluster objects; consensus, support, Jaccard, agreement, stability and noise use bootstrap consensus results. Dendrogram accepts either with a stored tree. Evaluation uses a candidate table.}
\item{dims}{Two distinct positions in the actual clustered matrix, not indices in the original full PCA.}
\item{region}{None, convex hull or descriptive covariance ellipse for grouped rows only.}
\item{mass}{Nominal Gaussian content of an ellipse, not a confidence level.}
\item{order}{Ordering for square heatmaps; cluster requires reference labels, tree requires a stored tree.}
\item{metric}{Numeric candidate metric for evaluation; ari, vi or coverage for agreement (default ari when omitted).}
\item{max_cells}{Maximum number of heatmap cells.}
\item{max_dist_bytes}{Approximate distance workspace budget.}
}
\description{Prepare explicit, keyed coordinates and diagnostics from existing results without performing new PCA or clustering.}
\details{Noise has label zero and is excluded from centers, hulls and ellipses. The score plot is a two-column view of the fitted geometry, not necessarily its entire dimensionality. Centers are arithmetic centers of displayed grouped rows, not engine medoids or mixture parameters. Stored silhouette widths are not recalculated. Unsupported consensus entries remain NA. No assignment is made to supplementary observations. A reference-free consensus has no reference Jaccard or cluster ordering.}
\value{A list containing type, data, notes and view-specific coordinates, labels or audit fields.}
\examples{
z <- iris[seq(1, 150, by = 5), 1:4]
cl <- pca_cluster_hierarchical(z, k = 3)
pca_cluster_plot_data(cl, region = "hull")
pca_cluster_plot_data(cl, type = "dendrogram")
p <- cbind(c(1,1,2), c(2,1,1), c(1,NA,2))
pca_cluster_plot_data(pca_cluster_consensus(p), type = "consensus")
}
