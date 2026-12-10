\name{pca_within_between}
\alias{pca_within_between}
\title{Common-scale within- and between-unit PCA}
\usage{pca_within_between(data, design, scale = TRUE, ncomp = 2L)}
\arguments{
\item{data}{Numeric matrix or pca_data contract.}
\item{design}{Keyed pca_design with explicit experimental unit.}
\item{scale}{Global scaling before decomposition.}
\item{ncomp}{Maximum components per matrix.}
}
\description{Separate within-unit deviations and between-unit profiles on a single scale, retaining all observations.}
\details{The total centered matrix equals the sum of the two matrices, whose Frobenius sums of squares are additive. Between-unit means are repeated per observation: units with more observations receive more weight. This is not equal-unit PCA. No resampling or independence claim is made. Zero-rank parts have NULL fits.}
\value{A pca_within_between list containing within, between, unit_means, unit_id, metadata, pca, ss, percent, closure and preprocessing.}
\examples{
m <- data.frame(observation_id = letters[1:6], trt = rep(1:2, each=3),
                plot = rep(1:2, each=3), day = rep(1:3, 2))
d <- pca_data(cbind(y=1:6,z=c(4,2,7,5,8,9)),
              observation_id=m$observation_id, metadata=m)
g <- pca_design(d,"trt",unit="plot",time="day",design="repeated")
pca_within_between(d,g)$ss
# Unequal numbers of occasions
m <- m[-1, ]; d <- pca_data(cbind(y=2:6,z=c(2,7,5,8,9)),
              observation_id=m$observation_id, metadata=m)
g <- pca_design(d,"trt",unit="plot",time="day",design="repeated")
pca_within_between(d,g,scale=FALSE)$percent
# No between-unit variation
m <- data.frame(observation_id=letters[1:4], trt=rep("A",4),
                plot=rep(1:2,each=2),day=rep(1:2,2))
d <- pca_data(cbind(y=c(1,3,1,3),z=c(2,4,2,4)),
              observation_id=m$observation_id,metadata=m)
g <- pca_design(d,"trt",unit="plot",time="day",design="repeated")
pca_within_between(d,g)$pca$between
}
