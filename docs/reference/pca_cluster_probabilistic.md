# Gaussian mixture clustering of active PCA rows

Gaussian mixture clustering of active PCA rows.

## Usage

``` r
pca_cluster_probabilistic(x, k = 3L, dims = NULL,
    space = c("scores", "preprocessed"), seed = NULL, silhouette = TRUE,
    max_dist_bytes = 512 * 1024^2, ...)
```

## Arguments

- x:

  A pca_fit or real numeric matrix/data frame.

- k:

  Fixed number of Gaussian mixture components, at least one.

- dims:

  Selected PC indices.

- space:

  Scores or stored preprocessed classical PCA variables.

- seed:

  Optional local RNG seed.

- silhouette:

  Compute descriptive hard-partition silhouette.

- max_dist_bytes:

  Approximate distance workspace budget.

- ...:

  Named Mclust options: modelNames, prior, control, initialization,
  warn, verbose. Noise initialization and cached BIC fits are not
  supported.

## Value

A pca_cluster with conditional posterior membership, model_k, hard
cluster count k, entropy, ambiguity, BIC and engine details.

## Details

BIC selects covariance structure at fixed k. Posterior membership is
conditional on the fitted model, not sampling uncertainty or a
calibrated prediction guarantee. Engine warnings are not suppressed. No
additional scaling is performed. WSS, CH and silhouettes refer only to
the maximum-membership partition in Euclidean geometry.

## Examples

``` r

if (requireNamespace("mclust", quietly = TRUE)) {
pca_cluster_probabilistic(iris[, 1:4], 3, modelNames = "EEE")
f <- pca_fit(iris[, 1:4], ncomp = 2)
pca_cluster_probabilistic(f, 2, dims = 1:2, modelNames = "EII")
pca_cluster_probabilistic(iris[, 1:4], 1, modelNames = "EEE")
}
```
