# Initialize an incremental PCA state

Initialize an incremental PCA state

## Usage

``` r
pca_incremental_init(p, center = TRUE, scale = FALSE)
```

## Arguments

- p:

  Number of variables.

- center:

  Center data in the final model.

- scale:

  Scale data to unit variance in the final model.

## Value

An object of class pca_incremental_state with zero observations, running
means and cross-product accumulators, centering and scaling flags, and
initially unset variable names.

## Examples

``` r
# Streaming PCA over three chunks
set.seed(9)
X <- matrix(rnorm(600), 150, 4)
st <- pca_incremental_init(4, center = TRUE, scale = TRUE)
st <- pca_incremental_update(st, X[1:50, ])
st <- pca_incremental_update(st, X[51:100, ])
st <- pca_incremental_update(st, X[101:150, ])
fit <- pca_incremental_finalize(st, ncomp = 2)
fit$eigenvalues

# Initialize a covariance-scale stream.
a <- pca_incremental_init(3, scale = FALSE)
a <- pca_incremental_update(a, X[, 1:3])
pca_incremental_finalize(a, ncomp = 2)$eigenvalues
# Initialize a stream for a two-variable instrument.
b <- pca_incremental_init(2, center = TRUE, scale = TRUE)
b <- pca_incremental_update(b, X[, 1:2])
pca_incremental_finalize(b, ncomp = 2)$loadings
```
