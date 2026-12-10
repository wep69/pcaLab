\name{pca_aggregate}
\alias{pca_aggregate}
\title{Aggregate experimental observations into treatment profiles}
\usage{
pca_aggregate(data, design, weights = NULL,
  unit_policy = c("error", "equal_units", "equal_rows"))
}
\arguments{
\item{data}{Validated pca_data contract with complete responses.}
\item{design}{Compatible pca_design contract.}
\item{weights}{NULL, one numeric metadata column name, or a positive finite numeric vector named by all observation IDs.}
\item{unit_policy}{Policy for multiple rows per unit/cell: error (default), equal_units, or equal_rows.}
}
\description{Construct descriptive arithmetic or weighted profiles for observed combinations of all treatment factors and declared time.}
\details{Weights are normalized within cells, or within units followed by equal unit weighting under equal_units. No cells are imputed and no observations are discarded. The means are computed on the original response scale. Group IDs follow first appearance and are local to the aggregation. No adjustment for blocks, inference, or claim of independence is made.}
\value{An S3 pca_aggregation list with aggregate pca_data contract, cell metadata, membership and effective weights, original data and design, and aggregation settings.}
\examples{
d <- pca_data(iris[, 1:4], metadata = data.frame(
  observation_id = rownames(iris), trt = iris$Species))
pca_aggregate(d, pca_design(d, "trt"))$data$data

m <- data.frame(observation_id = letters[1:6], trt = rep(LETTERS[1:3], each=2),
                w = c(1, 3, 2, 1, 4, 1))
d <- pca_data(cbind(y=1:6, z=c(2,5,3,9,8,4)), observation_id=m$observation_id,
              metadata=m)
pca_aggregate(d, pca_design(d,"trt"), weights="w")$membership

m$unit <- c("u1", "u1", "u2", "u3", "u4", "u5")
d <- pca_data(d$data, metadata=m)
pca_aggregate(d, pca_design(d,"trt",unit="unit"), unit_policy="equal_units")$groups
}
