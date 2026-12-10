# Density clustering of active PCA rows

Detect density-based groups in the active input geometry using optional
package dbscan.

## Usage

``` r
pca_cluster_density(x, method = c("dbscan", "hdbscan"), eps = NULL,
    minPts = 5L, dims = NULL, space = c("scores", "preprocessed"),
    borderPoints = TRUE, silhouette = TRUE, max_dist_bytes = 512 * 1024^2)
```

## Arguments

- x:

  A pca_fit or numeric matrix/data frame.

- method:

  DBSCAN or HDBSCAN.

- eps:

  Positive finite radius, required only for DBSCAN.

- minPts:

  Minimum points parameter, including the point itself.

- dims:

  Distinct positive component indices.

- space:

  Scores or stored preprocessed classical PCA variables.

- borderPoints:

  Include DBSCAN border points; FALSE requests DBSCAN\*. Omit for
  HDBSCAN.

- silhouette:

  Compute exact silhouette for non-noise rows when feasible.

- max_dist_bytes:

  Approximate distance workspace budget; not a total memory bound.

## Details

Euclidean distances only. The detected k excludes label zero (noise).
Noise has NA silhouette; conditional silhouette must be interpreted
together with coverage. All-noise and one-group results are valid but
silhouettes are undefined. HDBSCAN membership strength is not a
calibrated posterior probability. No extra scaling or supplementary
assignment. A conservative memory guard is applied to HDBSCAN. Results
are descriptive.

## Value

A pca_cluster object with engine, keyed membership, number of groups,
noise count, coverage and diagnostic status.

## See also

[`pca_cluster_partition`](https://wep69.github.io/pcaLab/reference/pca_cluster_partition.md),
[`pca_cluster_hierarchical`](https://wep69.github.io/pcaLab/reference/pca_cluster_hierarchical.md)

## Examples

``` r
if (requireNamespace("dbscan", quietly = TRUE)) {
  z <- rbind(cbind(0:4/20, 0), cbind(3 + 0:4/20, 3), c(10, 10))
  pca_cluster_density(z, eps = 0.3, minPts = 3)
  pca_cluster_density(z, eps = 0.001, minPts = 3)
  pca_cluster_density(z, method = "hdbscan", minPts = 3)
}
```
