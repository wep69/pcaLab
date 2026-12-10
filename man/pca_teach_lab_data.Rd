\name{pca_teach_lab_data}
\alias{pca_teach_lab_data}
\title{Compute the advanced PCA teaching laboratory}
\usage{
pca_teach_lab_data(scenario = c("balanced", "mixed_units", "outlier"),
  standardize = TRUE, angle = 45, rank = 2L, cutoff = 0.50, k = 3L,
  level = c("individual", "means"), nboot = 0L, seed = 123L)
}
\arguments{
\item{scenario}{Constructed balanced block data, unit conversion, or injected extreme yield observation.}
\item{standardize}{Logical; use correlation rather than covariance PCA.}
\item{angle}{Projection angle in degrees in the first two processed traits.}
\item{rank}{Reconstruction rank from 1 to 4.}
\item{cutoff}{Ovalles-Collins cutoff from 0.50 to 0.70.}
\item{k}{Number of Ward groups from 2 to 4, using PC1 and PC2.}
\item{level}{Individual plots or treatment means for the active analysis and bootstrap.}
\item{nboot}{Zero or 10 to 200 bootstrap attempts.}
\item{seed}{Integer bootstrap seed.}
}
\value{A list of data, design, individual and mean fits, active fit, planar projection, algebra, reconstruction, scaling comparison, clustering, optional OC and bootstrap results, and settings.}
\description{Constructed agronomy examples for teaching PCA geometry, preprocessing, rank, experimental profiles, clustering and variable selection.}
\details{No empirical claims or automatic exclusions. Whole-block bootstrap illustrates an assumed exchangeable-block population; small attempt counts do not establish calibrated inference. OC requires standardized PCA. Scaling comparison uses individual plot data, even when the active geometry is means.}
\examples{
a <- pca_teach_lab_data(angle=90, rank=1)
a$projection$variance
b <- pca_teach_lab_data("mixed_units", standardize=FALSE, rank=2)
b$scaling
c <- pca_teach_lab_data("outlier", cutoff=.65, k=4)
c$reconstruction$rows
}
