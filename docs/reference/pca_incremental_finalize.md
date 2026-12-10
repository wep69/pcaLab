# Finalize an incremental PCA state

Finalize an incremental PCA state

## Usage

``` r
pca_incremental_finalize(state, ncomp = NULL)
```

## Arguments

- state:

  Incremental state.

- ncomp:

  Number of components.

## Value

A `pca_fit` object containing eigenvectors/eigenvalues; scores are not
available without replaying observations.

## Examples

``` r
set.seed(7)
st <- pca_incremental_init(3, center = TRUE)
st <- pca_incremental_update(st, matrix(rnorm(60), 20, 3))
fit <- pca_incremental_finalize(st, ncomp = 2)
fit$loadings

# Standardized streaming covariance, retaining one direction.
set.seed(7)
x <- matrix(rnorm(90), 30, 3)
a <- pca_incremental_update(pca_incremental_init(3, scale = TRUE), x)
pca_incremental_finalize(a, ncomp = 1)$eigenvalues
# Retain the complete three-dimensional covariance geometry.
pca_incremental_finalize(a, ncomp = 3)$eigenvalues
```
