# Compare PCA methods on common metrics

Compare PCA methods on common metrics

## Usage

``` r
pca_compare(
  fits,
  methods = c("classical", "robust", "sparse", "kernel"),
  ncomp = 2L,
  center = TRUE,
  scale = TRUE
)
```

## Arguments

- fits:

  Named list of `pca_fit` objects, or raw data plus `methods`.

- methods:

  Methods to fit when `fits` is raw data.

- ncomp:

  Number of retained components for new fits.

- center:

  Center variables for new fits.

- scale:

  Scale variables for new fits.

## Value

Method comparison table plus pairwise subspace-angle summaries.

## Examples

``` r
# Compare classical and weighted PCA on common metrics
pca_compare(iris[, 1:4], methods = c("classical", "weighted"))

# Compare previously fitted models at different retained ranks.
a <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 2)
b <- pca_fit(iris[, 1:4], scale = TRUE, ncomp = 3)
pca_compare(list(rank2 = a, rank3 = b))
# Compare classical and randomized engines at a common rank.
set.seed(7)
pca_compare(iris[, 1:4], methods = c("classical", "randomized"), ncomp = 2)
```
