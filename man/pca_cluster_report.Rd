\name{pca_cluster_report}
\alias{pca_cluster_report}
\alias{print.pca_cluster_report}
\title{Generate a descriptive clustering report}
\usage{
pca_cluster_report(x, clustering = NULL, method = "kmeans", k_range = 2:8,
  dims = NULL, k_eval_only = FALSE, ...)

\method{print}{pca_cluster_report}(x, ...)
}
\arguments{
\item{x}{For the print method, an object returned by \code{pca_cluster_report()}. For the fitting function: A pca_fit or numeric matrix.}
\item{clustering}{Optional fitted pca_cluster or legacy complete label vector.}
\item{method}{Clustering method.}
\item{k_range}{Candidate k values.}
\item{dims}{Selected PC indices.}
\item{k_eval_only}{Legacy logical flag adding an evaluation note.}
\item{...}{Engine options and common B, space, seed and max_dist_bytes.}
}
\description{Generate a descriptive clustering report.}
\value{A pca_cluster_report with evaluation and descriptive validation.}
\details{Without a supplied fit, fixed-k methods report the selected candidate. Supplied fitted objects and density methods do not run a k search. A legacy label vector is accepted for complete default-geometry partitions only. No bootstrap stability is claimed.}
\examples{
pca_cluster_report(iris[,1:4], k_range=2:3, B=0, seed=7)
pca_cluster_report(iris[,1:4], method="hclust", k_range=2:4, B=0,
  distance="manhattan",linkage="complete")
if (requireNamespace("dbscan",quietly=TRUE))
  pca_cluster_report(iris[,1:4],method="dbscan",eps=.4,minPts=4)
}
