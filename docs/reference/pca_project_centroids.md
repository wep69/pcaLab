# Project treatment centroids into an individual-observation PCA

Project treatment centroids into an individual-observation PCA.

## Usage

``` r
pca_project_centroids(fit, weights = NULL,
  unit_policy = c("error", "equal_units", "equal_rows"), ncomp = fit$ncomp)
```

## Arguments

- fit:

  Experimental PCA at individual level.

- weights:

  Optional within-cell weights; see pca_aggregate.

- unit_policy:

  Handling of repeated rows within unit and cell; see pca_aggregate.

- ncomp:

  Number of retained components to project.

## Details

Means are formed on the original response scale. Score centroids are
computed separately with the same effective weights. They coincide with
projected means only for affine preprocessing (up to rounding).

## Value

Active observation scores, supplementary profile scores and weighted
score centroids, membership and geometry metadata.

## Examples

``` r
d <- pca_data(iris[, 1:4], metadata = data.frame(
observation_id = rownames(iris), trt = iris$Species))
g <- pca_design(d, "trt")
pca_project_centroids(pca_experiment(d, g, ncomp = 2))$profiles
w <- stats::setNames(seq_len(nrow(iris)), rownames(iris))
pca_project_centroids(pca_experiment(d, g, ncomp = 2), weights = w)$profiles
pca_project_centroids(pca_experiment(d, g, transform = "sqrt"),
ncomp = 1)$score_centroids
```
