# Cluster observations based on PCA scores

Performs clustering on PCA scores (or any numeric matrix) using a
specified method and optional pre-determined k.

Performs clustering on PCA scores (or any numeric matrix) using a
specified method and optional pre-determined k.

## Usage

``` r
pca_cluster(
  x,
  method = c("kmeans", "pam", "hclust", "mclust", "dbscan", "clara", "hdbscan", "fuzzy"),
  k = NULL,
  dims = NULL,
  nstart = 25,
  ...
)

# S3 method for class 'pca_cluster'
print(x, ...)
```

## Arguments

- x:

  For the print method, an object returned by `pca_cluster()`. For the
  fitting function: A `pca_fit` object or numeric matrix.

- method:

  Clustering method: `"kmeans"`, `"pam"`, `"hclust"`, `"mclust"`,
  `"dbscan"`, `"clara"`, `"hdbscan"`, or `"fuzzy"`.

- k:

  Number of clusters. If `NULL`, a default of 3 is used for partition
  methods. For density methods leave k NULL.

- dims:

  Integer vector of score/component indices to use.

- nstart:

  Number of random starts for k-means.

- ...:

  Additional arguments passed to the method.

## Value

A `pca_cluster` object.

A `pca_cluster` object containing the partition, scores used, and
reference to the PCA fit.

## Details

For method="hclust", named options are forwarded to
[`pca_cluster_hierarchical`](https://wep69.github.io/pcaLab/reference/pca_cluster_hierarchical.md).
Default Ward.D2 uses Euclidean distances. A height cut requires k=NULL.
The result includes the tree and fitted row IDs. For k-means, PAM and
CLARA, see
[`pca_cluster_partition`](https://wep69.github.io/pcaLab/reference/pca_cluster_partition.md).
For DBSCAN and HDBSCAN, see
[`pca_cluster_density`](https://wep69.github.io/pcaLab/reference/pca_cluster_density.md);
label zero is noise. For Gaussian mixtures and fuzzy c-means see
[`pca_cluster_probabilistic`](https://wep69.github.io/pcaLab/reference/pca_cluster_probabilistic.md)
and
[`pca_cluster_fuzzy`](https://wep69.github.io/pcaLab/reference/pca_cluster_fuzzy.md).
Soft clustering stability is deferred.

## Examples

``` r
cl <- pca_cluster(iris[, 1:4], method = "kmeans", k = 3)
cl
table(cl$cluster, iris$Species)
cl <- pca_cluster(iris[, 1:4], method = "hclust", k = 3,
                  linkage = "average", distance = "manhattan")
pca_cluster(matrix(c(0, 1, 5, 7), ncol = 1), method = "hclust", linkage = "single", height = 2)
```
