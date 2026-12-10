# Generate observation labels for PCA score plots

Creates labels for observations based on cluster assignments.

Creates labels for observations based on cluster assignments, either
from observation names, cluster means, group titles, or a custom
external list.

## Usage

``` r
pca_cluster_labels(
  x,
  clustering,
  type = c("observation", "mean", "group", "external"),
  labels = NULL,
  dims = NULL
)
```

## Arguments

- x:

  A `pca_fit` object or numeric matrix.

- clustering:

  Integer cluster membership vector.

- type:

  Label type: `"observation"`, `"mean"`, `"group"`, or `"external"`.

- labels:

  Character vector of custom labels (only used when
  `type = "external"`).

- dims:

  Integer vector of score/component indices used.

## Value

A character vector of labels.

A character vector of labels with one entry per observation.

## Examples

``` r
set.seed(7)
cl <- pca_cluster(iris[, 1:4], method = "kmeans", k = 3)
pca_cluster_labels(iris[, 1:4], cl$cluster, type = "group")
pca_cluster_labels(iris[, 1:4], cl$cluster, type = "mean")

# External labels aligned to observations.
pca_cluster_labels(iris[, 1:4], cl$cluster, type = "external",
                   labels = as.character(iris$Species))
```
