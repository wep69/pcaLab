# pcaLab 0.8.0.9022 | 09E.3
# Clustering and validation
# Illustrative code; not executed in R in this environment.

# 01  Choose a partitioning target
library(pcaLab)
f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=2)
h <- pca_cluster_hierarchical(f, k=3)
k <- pca_cluster_partition(f, k=3, seed=7)
pca_cluster_validate(h)$metrics

# 02  Alternative geometries
if (requireNamespace("dbscan", quietly=TRUE)) {
  d <- pca_cluster_density(f, eps=.4, minPts=5)
  pca_cluster_validate(d)$metrics
}

# 03  Validate with multiple criteria
g <- pca_cluster_grid(f, list(
  a=list(method="kmeans", k=2),
  b=list(method="hclust", k=3)), seed=7)
g$evaluation
g$agreement

# 04  Report stability separately
p <- cbind(c(1,1,2), c(2,2,1), c(1,NA,2))
a <- pca_cluster_consensus(p)
a$consensus_matrix
a$grouped_counts
