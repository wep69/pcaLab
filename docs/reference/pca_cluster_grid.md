# Evaluate named clustering candidates

Evaluate named clustering candidates.

## Usage

``` r
pca_cluster_grid(x, candidates, dims = NULL, space = c("scores",
  "preprocessed"), seed = NULL, max_dist_bytes = 512 * 1024^2)
```

## Arguments

- x:

  A pca_fit or numeric matrix/data frame.

- candidates:

  Uniquely named list of argument lists for pca_cluster. Supply method
  and k, or density parameters; common options belong to the grid.

- dims:

  Selected PC indices.

- space:

  Scores or preprocessed variables.

- seed:

  Optional local RNG seed.

- max_dist_bytes:

  Approximate distance workspace budget per candidate.

## Value

List with evaluation table, fitted candidates, warnings, errors,
pairwise agreement and row identities.

## Details

Each candidate is fitted once. Failures are retained. Density silhouette
and Dunn are conditional on grouped rows; coverage must be considered.
Rand and ARI are computed on jointly grouped rows, with common coverage
and comparability flags. No universal ranking across methods or
inference is claimed.

## Examples

``` r
pca_cluster_grid(iris[,1:4], list(a=list(method="kmeans",k=2),
  b=list(method="hclust",k=3)), seed=7)$evaluation
pca_cluster_grid(iris[,1:4], list(a=list(method="hclust",k=2),
  b=list(method="hclust",k=3,linkage="average")))$agreement
if (requireNamespace("dbscan", quietly=TRUE))
  pca_cluster_grid(iris[,1:4], list(a=list(method="dbscan",eps=.3),
    b=list(method="dbscan",eps=.6)))$evaluation
```
