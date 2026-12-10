# 06. Clustering and validation

Specify the space, distance, algorithm and validation target.

## 01  Choose a partitioning target

Cluster the original processed variables or retained scores; the latter omit residual directions. Cluster treatment means or plots depending on the scientific question. Ward.D2 requires Euclidean geometry; k-means minimizes within-group squared Euclidean distances.

```r
library(pcaLab)
f <- pca_fit(iris[,1:4], scale=TRUE, ncomp=2)
h <- pca_cluster_hierarchical(f, k=3)
k <- pca_cluster_partition(f, k=3, seed=7)
pca_cluster_validate(h)$metrics
```

## 02  Alternative geometries

PAM/CLARA: medoid-based alternatives. DBSCAN/HDBSCAN: density structure and noise. Gaussian mixtures: model-based probabilities; fuzzy c-means: memberships, not posterior probabilities. Check optional backends.

```r
if (requireNamespace("dbscan", quietly=TRUE)) {
  d <- pca_cluster_density(f, eps=.4, minPts=5)
  pca_cluster_validate(d)$metrics
}
```

## 03  Validate with multiple criteria

Silhouette assesses cohesion/separation; CH and WSS require compatible geometry; Gap uses a reference distribution. BIC compares fitted mixture models. Density metrics conditioned on grouped rows must be paired with coverage. No universal best k.

```r
g <- pca_cluster_grid(f, list(
  a=list(method="kmeans", k=2),
  b=list(method="hclust", k=3)), seed=7)
g$evaluation
g$agreement
```

## 04  Report stability separately

ARI is label-invariant; high agreement does not establish biological validity. Fixed-score stability and complete PCA refits quantify different uncertainty. Show pair support with consensus; noise and missing pairs are not ordinary clusters.

```r
p <- cbind(c(1,1,2), c(2,2,1), c(1,NA,2))
a <- pca_cluster_consensus(p)
a$consensus_matrix
a$grouped_counts
```

**Read next:** v11, v27–v31, v33. Source: pcaLab 0.8.0.9021 Rd help and vignettes. Native R validation pending.
