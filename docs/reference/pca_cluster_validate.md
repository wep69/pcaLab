# Validate a fitted clustering

Validate a fitted clustering.

## Usage

``` r
pca_cluster_validate(clustering, max_dist_bytes = 512 * 1024^2)
```

## Arguments

- clustering:

  A fitted pca_cluster object.

- max_dist_bytes:

  Approximate distance workspace budget in bytes.

## Value

List containing metrics, per-row silhouette, observation identifiers and
grouped mask.

## Details

Dunn uses minimum intergroup distance divided by maximum intragroup
diameter. Davies-Bouldin uses mean Euclidean centroid distances. WSS, CH
and Davies-Bouldin are omitted for density methods and non-Euclidean
distances. Noise label zero is excluded from silhouette and Dunn.
Undefined metrics are NA. BIC and ICL use the maximization convention
for Gaussian mixtures. Fuzzy indices describe membership degrees, not
probabilities.

## Examples

``` r
pca_cluster_validate(pca_cluster(iris[,1:4], k=3))$metrics
pca_cluster_validate(pca_cluster_hierarchical(iris[,1:4], k=3,
  linkage="average", distance="manhattan"))$metrics
if (requireNamespace("dbscan", quietly=TRUE))
  pca_cluster_validate(pca_cluster_density(iris[,1:4], eps=.4))$metrics
```
