# Parallel analysis for PCA

Parallel analysis for PCA

## Usage

``` r
pca_parallel(
  x,
  nperm = 499L,
  quantile = 0.95,
  null = c("permutation", "normal"),
  seed = NULL
)
```

## Arguments

- x:

  A `pca_fit` object or numeric data.

- nperm:

  Number of random reference datasets.

- quantile:

  Reference quantile, usually 0.95.

- null:

  `"permutation"` preserves marginal distributions; `"normal"` simulates
  independent Gaussian variables.

- seed:

  Optional random seed.

## Value

List with observed eigenvalues, null envelopes, and selected
dimensionality.

## Note

Individual experimental fits are rejected until design-aware inference
or resampling is implemented.

## Examples

``` r
# Horn parallel analysis with independent Gaussian reference variables
pa <- pca_parallel(iris[, 1:4], nperm = 49, null = "normal", seed = 1)
pa$k
# Column-wise permutation parallel analysis
pa <- pca_parallel(iris[, 1:4], nperm = 49, null = "permutation", seed = 1)
pa$k

# Sensitivity to the reference quantile, on a synthetic dataset.
s <- pca_simulate(n = 80, p = 6, rank = 2, seed = 7)
pca_parallel(s$data, nperm = 49, quantile = 0.90, seed = 7)$k
```
